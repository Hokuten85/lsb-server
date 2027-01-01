# Evidence: docs/retail-evidence/README.md#checking-references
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
        self.link = 'docs/retail-evidence/example.md#entry-test'
        self.write('docs/retail-evidence/example.md', '## Entry test\n\nUses a test fixture.\n')
        self.write(self.path, '-- Evidence: ' + self.link)

    def write(self, path, text):
        target = self.root / path
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(text, encoding='utf-8')

    def check(self, *paths):
        return evidence.check(self.root, paths)

    def test_resolves_reference_and_rejects_stale_heading(self):
        self.assertEqual([], self.check(self.path))
        self.write('docs/retail-evidence/example.md', '## Other\n')
        self.assertTrue(self.check(self.path))

    def test_rejects_missing_invalid_and_partial_references(self):
        for text in ['return {}', '-- Evidence: elsewhere', '-- Evidence: ' + self.link + '-absent',
                     '-- Evidence: ' + self.link + '\n-- Evidence: docs/retail-evidence/missing.md',
                     '-- Evidence: docs/retail-evidence/../example.md']:
            with self.subTest(text=text):
                self.write(self.path, text)
                self.assertTrue(self.check(self.path))

    def test_sidecar_is_exact_and_cannot_replace_a_source_reference(self):
        self.write('data/item.yaml', 'items: {}')
        self.write('data/items.yaml', 'items: {}')
        self.assertTrue(self.check('data/item.yaml'))
        self.write('docs/retail-evidence/data.md',
                   '- `data/item.yaml` [Note](example.md#entry-test)\n- `scripts/example.lua` [Note](example.md)\n')
        self.assertEqual([], self.check('data/item.yaml'))
        self.assertTrue(self.check('data/items.yaml'))
        self.write(self.path, 'return {}')
        self.assertTrue(self.check(self.path))

    def test_accepts_native_comments_and_checks_every_link(self):
        path = 'src/map/example.cpp'
        self.write(path, '    // Evidence: ' + self.link)
        self.assertEqual([], self.check(path))
        self.write(path, '    // Evidence: ' + self.link + '\n// Evidence: broken')
        self.assertTrue(self.check(path))


class HistoricalIndex(unittest.TestCase):
    def test_migration_links_and_exact_paths(self):
        root = Path(__file__).resolve().parents[1]
        rows = (root / evidence.NOTES / 'data.md').read_text(encoding='utf-8').splitlines()
        notes = {}
        paths = set()
        for line in rows:
            if not line.startswith('- `'):
                continue
            row = evidence.SIDECAR_ROW.fullmatch(line)
            self.assertIsNotNone(row, line)
            self.assertNotIn(row[1], paths)
            paths.add(row[1])
            link = evidence.SIDECAR_LINK.fullmatch(row[2])
            self.assertIsNotNone(link, line)
            self.assertIsNone(evidence._link_error(root, link[1], notes), line)

        upstream = '85756b9e3291691d7b1a3de1692ab84cd81bbb7b'
        names = evidence._git(root, 'diff', '--name-only', '-z', upstream, evidence.BASE)
        self.assertEqual([], sorted(set(names.decode().split('\0')) - {''} - paths))


if __name__ == '__main__':
    unittest.main()
