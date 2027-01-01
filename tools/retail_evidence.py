# Evidence: docs/retail-evidence/README.md#checking-references
"""Check local evidence references for changes to the retail feature sources."""

import argparse
import os
import re
import subprocess
import sys
from collections import defaultdict
from pathlib import Path


BASE = 'f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b'
SCOPE = (
    'scripts/', 'src/', 'settings/', 'sql/', 'data/', 'modules/',
    'tools/tests/assault/', 'tools/retail_evidence.py', 'tools/test_retail_evidence.py',
)
NOTES = 'docs/retail-evidence/'
NOTE_LINK = re.compile(r'([A-Za-z0-9][A-Za-z0-9_.-]*\.md)(?:#([a-z0-9][a-z0-9_-]*))?')
MARKER = re.compile(r'^\s*(--|//|#)\s*Evidence:[ \t]*(.*)$')
SIDECAR_ROW = re.compile(r'^- `([^`]+)`(?: (.*))?$')
SIDECAR_LINK = re.compile(r'\[[^\[\]]+\]\(([^()]+)\)')
FENCE = re.compile(r'^ {0,3}(`{3,}|~{3,})(.*)$')
HEADING = re.compile(r'^ {0,3}#{1,6}[ \t]+(.+?)\s*$')
SOURCE_COMMENTS = {
    '.lua': '--', '.sql': '--', '.c': '//', '.cc': '//', '.cpp': '//', '.cxx': '//',
    '.h': '//', '.hh': '//', '.hpp': '//', '.hxx': '//', '.inl': '//',
    '.py': '#', '.cmake': '#', '.sh': '#', '.ps1': '#',
}
DATA_SUFFIXES = {'.yaml', '.yml', '.json', '.jsonc', '.ini', '.cfg', '.conf', '.toml', '.csv', '.tsv', '.xml'}


def _git(root, *args):
    return subprocess.run(
        ['git', '--no-optional-locks', *args], cwd=root, check=True, capture_output=True,
    ).stdout


def changed_paths(root, base):
    """Return the in-scope paths changed in commits, the index or the worktree."""
    commit = _git(root, 'rev-parse', '--verify', '--end-of-options', f'{base}^{{commit}}').decode('ascii').strip()
    if not re.fullmatch(r'[0-9a-f]{40}|[0-9a-f]{64}', commit):
        raise ValueError('Git did not resolve the base to a commit ID')

    diff_options = ('--name-only', '-z', '--no-renames')
    outputs = (
        _git(root, 'diff', '--cached', *diff_options, commit, '--', *SCOPE),
        _git(root, 'diff', *diff_options, '--', *SCOPE),
        _git(root, 'ls-files', '--others', '--exclude-standard', '-z', '--', *SCOPE),
    )
    paths = {os.fsdecode(path) for output in outputs for path in output.split(b'\0') if path}
    return sorted(path for path in paths if Path(path).suffix.lower() != '.md')


def _headings(text):
    anchors = set()
    fence = ''
    for line in text.splitlines():
        delimiter = FENCE.match(line)
        if fence:
            if delimiter and delimiter[1].startswith(fence) and not delimiter[2].strip():
                fence = ''
            continue
        if delimiter:
            fence = delimiter[1]
            continue
        heading = HEADING.match(line)
        if heading:
            title = re.sub(r'[ \t]+#+$', '', heading[1]).lower()
            slug = re.sub(r'[^a-z0-9_\- \t]', '', title)
            anchors.add(re.sub(r'[ \t]+', '-', slug.strip()))
    return anchors


def _link_error(root, link, notes):
    match = NOTE_LINK.fullmatch(link)
    if not match:
        return f'invalid evidence link {link!r}'
    name, anchor = match.groups()
    if name not in notes:
        path = root / NOTES / name
        try:
            if not path.resolve().is_relative_to(root / NOTES):
                return f'evidence note leaves {NOTES}: {name}'
            notes[name] = _headings(path.read_text(encoding='utf-8-sig'))
        except (OSError, RuntimeError, UnicodeError):
            return f'cannot read evidence note {NOTES}{name}'
    if anchor and anchor not in notes[name]:
        return f'evidence heading #{anchor} is missing from {NOTES}{name}'
    return None


def check(root, paths):
    """Return diagnostic strings for the given paths in the current worktree."""
    root = Path(root).resolve()
    errors = []
    notes = {}
    sidecar = None
    for name in sorted(set(paths)):
        path = root / name
        if path.suffix.lower() == '.md':
            continue
        try:
            if not path.resolve().is_relative_to(root):
                errors.append(f'{name}: path leaves the repository')
                continue
            if not path.exists() and not path.is_symlink():
                continue  # Removed paths have no current source to annotate.
            text = path.read_text(encoding='utf-8-sig')
        except (OSError, RuntimeError, UnicodeError):
            errors.append(f'{name}: cannot read changed file as UTF-8')
            continue

        source_comment = SOURCE_COMMENTS.get(path.suffix.lower())
        if path.name == 'CMakeLists.txt':
            source_comment = '#'
        if name.lower().endswith('.sql.legacy'):
            source_comment = '--'

        links = []
        for number, line in enumerate(text.splitlines(), 1):
            mark = MARKER.match(line)
            if mark:
                if source_comment and mark[1] != source_comment:
                    errors.append(f'{name}:{number}: use {source_comment} for evidence comments')
                    continue
                target = mark[2].strip()
                if not target.startswith(NOTES):
                    errors.append(f'{name}:{number}: evidence link must start with {NOTES}')
                    continue
                links.append((f'{name}:{number}', target[len(NOTES):]))

        if path.suffix.lower() in DATA_SUFFIXES:
            if sidecar is None:
                sidecar = defaultdict(list)
                sidecar_path = root / NOTES / 'data.md'
                try:
                    if not sidecar_path.resolve().is_relative_to(root / NOTES):
                        raise ValueError('data sidecar leaves the evidence directory')
                    sidecar_text = sidecar_path.read_text(encoding='utf-8-sig')
                except FileNotFoundError:
                    sidecar_text = ''
                except (OSError, RuntimeError, UnicodeError, ValueError):
                    errors.append(f'{NOTES}data.md: cannot read data sidecar')
                    sidecar_text = ''
                for number, line in enumerate(sidecar_text.splitlines(), 1):
                    row = SIDECAR_ROW.fullmatch(line)
                    if row:
                        link = SIDECAR_LINK.fullmatch(row[2] or '')
                        sidecar[row[1]].append((f'{NOTES}data.md:{number}', link[1] if link else ''))
            links.extend(sidecar.get(name, ()))

        if not links:
            errors.append(f'{name}: missing evidence reference')
        for location, link in links:
            error = _link_error(root, link, notes)
            if error:
                errors.append(f'{location}: {error}')
    return errors


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--base', default=BASE, help='override the pinned baseline with a local commit')
    args = parser.parse_args(argv)

    root = Path.cwd()
    try:
        git_root = _git(root, 'rev-parse', '--show-toplevel').rstrip(b'\r\n')
        if Path(os.fsdecode(git_root)).resolve() != root:
            raise ValueError('run the checker from the repository root')
        paths = changed_paths(root, args.base)
    except subprocess.CalledProcessError as error:
        detail = error.stderr.decode(errors='replace').strip()
        print(f'Unable to read the Git baseline or changes: {detail}', file=sys.stderr)
        return 2
    except (OSError, ValueError) as error:
        print(str(error), file=sys.stderr)
        return 2

    errors = check(root, paths)
    if errors:
        print('\n'.join(errors), file=sys.stderr)
        return 1
    print('Retail evidence references passed.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
