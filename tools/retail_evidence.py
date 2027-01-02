"""Check the documentation index for changed retail feature paths."""

import argparse
import os
import re
import subprocess
import sys
from collections import defaultdict
from pathlib import Path


BASE = '179f0024075f398ccf9803b5bc87e3d7abf6aa55'
SCOPE = (
    'scripts/', 'src/', 'settings/', 'sql/', 'data/', 'modules/',
    'tools/tests/assault/', 'tools/retail_evidence.py', 'tools/test_retail_evidence.py',
)
NOTES = 'docs/retail-evidence/'
NOTE_LINK = re.compile(r'([A-Za-z0-9][A-Za-z0-9_.-]*\.md)(?:#([a-z0-9][a-z0-9_-]*))?')
SIDECAR_ROW = re.compile(r'^- `([^`]+)`(?: (.*))?$')
SIDECAR_LINK = re.compile(r'\[[^\[\]]+\]\(([^()]+)\)')
FENCE = re.compile(r'^ {0,3}(`{3,}|~{3,})(.*)$')
HEADING = re.compile(r'^ {0,3}#{1,6}[ \t]+(.+?)\s*$')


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


def _prose(text):
    fence = ''
    for number, line in enumerate(text.splitlines(), 1):
        delimiter = FENCE.match(line)
        if fence:
            if delimiter and delimiter[1].startswith(fence) and not delimiter[2].strip():
                fence = ''
            continue
        if delimiter:
            fence = delimiter[1]
            continue
        yield number, line


def _headings(text):
    anchors = set()
    for _, line in _prose(text):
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
            if path.resolve(strict=True) != path:
                return f'evidence note leaves {NOTES}: {name}'
            notes[name] = _headings(path.read_text(encoding='utf-8-sig'))
        except (OSError, RuntimeError, UnicodeError):
            return f'cannot read evidence note {NOTES}{name}'
    if anchor and anchor not in notes[name]:
        return f'evidence heading #{anchor} is missing from {NOTES}{name}'
    return None


def _index(root):
    path = root / NOTES / 'data.md'
    if path.resolve(strict=True) != path:
        raise ValueError('invalid index path')
    links = defaultdict(list)
    for number, line in _prose(path.read_text(encoding='utf-8-sig')):
        row = SIDECAR_ROW.fullmatch(line)
        if row:
            link = SIDECAR_LINK.fullmatch(row[2] or '')
            links[row[1]].append((number, link[1] if link else ''))
    return links


def check(root, paths):
    """Check every note for each changed path. Several records can share one dataset."""
    root = Path(root).resolve()
    errors = []
    notes = {}
    index = None
    for name in sorted(set(paths)):
        path = root / name
        if path.suffix.lower() == '.md':
            continue
        try:
            if not path.resolve().is_relative_to(root) or path.is_symlink():
                errors.append(f'{name}: invalid source path')
                continue
            if not path.exists():
                continue
            if index is None:
                index = _index(root)
        except (OSError, RuntimeError, UnicodeError, ValueError):
            errors.append(f'{name}: cannot resolve path or read {NOTES}data.md')
            continue

        links = index.get(name)
        if not links:
            errors.append(f'{name}: missing entry in {NOTES}data.md')
            continue

        seen = set()
        for number, link in links:
            error = 'duplicate path and note' if link in seen else _link_error(root, link, notes)
            if error:
                errors.append(f'{NOTES}data.md:{number}: {name}: {error}')
            seen.add(link)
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
