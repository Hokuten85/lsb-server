import tempfile
import unittest
from pathlib import Path

import retail_evidence as evidence


class References(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.path = 'scripts/example.lua'
        self.write('docs/retail-evidence/example.md', '## Entry test\n\nUses a test fixture.\n')
        self.write(self.path, 'return {}\n')

    def write(self, path, text):
        target = self.root / path
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(text, encoding='utf-8')

    def check(self, *paths):
        return evidence.check(self.root, paths or [self.path])

    def index(self, *links):
        self.write('docs/retail-evidence/data.md', ''.join(
            f'- `{self.path}` [Note]({link})\n' for link in links))

    def test_source_and_data_use_the_same_exact_path_index(self):
        for name in ('scripts/example.lua', 'data/item.yaml', 'src/test/item.cpp', 'tools/example.py',
                     'settings/default/main.lua', 'sql/example.sql', 'modules/init.txt'):
            with self.subTest(name=name):
                self.path = name
                self.write(name, 'unchanged source\n')
                self.index('example.md#entry-test')
                self.assertEqual([], self.check())
                self.write(name + '.extra', 'another file')
                self.assertTrue(self.check(name + '.extra'))

    def test_source_text_does_not_supply_a_missing_index(self):
        self.assertTrue(self.check())
        self.write(self.path, '-- Evidence: docs/retail-evidence/example.md#entry-test\nreturn {}\n')
        self.assertTrue(self.check())

    def test_distinct_notes_can_share_a_path_but_all_must_resolve(self):
        self.write('docs/retail-evidence/other.md', '## Another\n')
        self.index('example.md#entry-test', 'other.md#another')
        self.assertEqual([], self.check())
        self.write('docs/retail-evidence/other.md', '## Changed\n')
        self.assertTrue(self.check())

    def test_rejects_invalid_duplicate_and_partial_references(self):
        for link in ('elsewhere', 'example.md#missing', 'missing.md', '../example.md',
                     'https://example.com/abc.md', 'example.md#entry-test'):
            with self.subTest(link=link):
                self.index('example.md#entry-test', link)
                self.assertTrue(self.check())
        self.write('docs/retail-evidence/data.md', f'- `{self.path}` [Broken]\n')
        self.assertTrue(self.check())

    def test_fenced_example_does_not_count_as_evidence(self):
        self.write('docs/retail-evidence/data.md', f'~~~\n- `{self.path}` [Note](example.md)\n~~~\n')
        self.assertTrue(self.check())
        self.index('example.md#entry-test')
        self.write('docs/retail-evidence/example.md', '~~~\n## Entry test\n~~~\n')
        self.assertTrue(self.check())

    def test_deleted_path_does_not_mask_an_existing_path(self):
        self.assertEqual([], self.check('scripts/removed.lua'))
        self.assertTrue(self.check('scripts/removed.lua', self.path))
        self.assertTrue(self.check('../unsafe.lua'))


class HistoricalIndex(unittest.TestCase):
    def test_migration_links_and_exact_paths(self):
        root = Path(__file__).resolve().parents[1]
        rows = (root / evidence.NOTES / 'data.md').read_text(encoding='utf-8').splitlines()
        notes = {}
        paths = set()
        links = set()
        for line in rows:
            if not line.startswith('- `'):
                continue
            row = evidence.SIDECAR_ROW.fullmatch(line)
            self.assertIsNotNone(row, line)
            paths.add(row[1])
            link = evidence.SIDECAR_LINK.fullmatch(row[2])
            self.assertIsNotNone(link, line)
            self.assertNotIn((row[1], link[1]), links)
            links.add((row[1], link[1]))
            self.assertIsNone(evidence._link_error(root, link[1], notes), line)

        upstream = '85756b9e3291691d7b1a3de1692ab84cd81bbb7b'
        snapshot = 'f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b'
        names = evidence._git(root, 'diff', '--name-only', '-z', upstream, snapshot)
        self.assertEqual([], sorted(set(names.decode().split('\0')) - {''} - paths))

    def test_each_record_has_a_reference_for_its_declaration_and_test(self):
        root = Path(__file__).resolve().parents[1]
        text = (root / evidence.NOTES / 'data.md').read_text(encoding='utf-8')
        for note in sorted((root / evidence.NOTES).glob('dat-*.md')):
            kind = note.stem.split('-')[1] + 's'
            for path in [f'data/{kind}.yaml', f'src/test/tests/data/{kind}_dataset_tests.cpp']:
                with self.subTest(note=note.name, path=path):
                    self.assertTrue(any(line.startswith(f'- `{path}` ') and line.endswith(f'({note.name})')
                                        for line in text.splitlines()))


if __name__ == '__main__':
    unittest.main()
