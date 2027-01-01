#!/usr/bin/env python3
"""Offline regression checks. Pass --repo <native LSB> --module <legacy_limbus>."""

from __future__ import annotations

import argparse
import csv
import json
import re
import unittest
from collections import defaultdict
from pathlib import Path
from unittest.mock import patch

import yaml

import lists


class ConverterTests(unittest.TestCase):
    module = Path(__file__).resolve().parents[1]
    repo = module.parents[1]

    @classmethod
    def setUpClass(cls):
        cls.docs, cls.mapping, cls.report = lists.build(cls.repo, cls.module)
        cls.tables = {k: cls.docs[k][k] for k in lists.TABLES}
        cls.core = {
            k: yaml.load(lists.read(cls.repo / "data" / (k + ".yaml")), Loader=lists.StrictLoader)[k]
            for k in (*lists.TABLES, "spells")
        }
        cls.archive = cls.module / "sql" / "activate"
        cls.profiles = json.loads(Path(lists.__file__).with_name("legacy_profiles.json").read_bytes())

    def test_repeatable_and_separate(self):
        docs, mapping, report = lists.build(self.repo, self.module)
        self.assertEqual(mapping, self.mapping)
        self.assertEqual(report, self.report)
        for name in docs:
            self.assertEqual(lists.render(self.docs[name]), lists.render(docs[name]))
        for table, new in self.tables.items():
            self.assertFalse(new.keys() & self.core[table].keys())
            self.assertFalse(lists.inverted(new).keys() & lists.inverted(self.core[table]).keys())
        self.assertEqual(set(lists.inverted(self.tables[lists.SKILLS])), {564, 1893})
        self.assertEqual(len(docs["timing-preview"][lists.SKILLS]), 26)
        self.assertEqual(self.tables[lists.SKILLS]["legacy_limbus_condemnation_564"]["name"], "condemnation")
        self.assertEqual(self.mapping[lists.SKILLS]["1148"], "condemnation")
        self.assertEqual(self.tables[lists.SKILLS]["spirit_surge"]["flags"], ["astral_flow"])

    def test_spell_members_and_bounds(self):
        text = lists.read(self.archive / "014_mob_spell_lists.sql.legacy").decode()
        original = self.profiles[lists.SPELL_LISTS]
        expected = defaultdict(dict)
        for dest in ("30", "32", "103", "126"):
            expected[int(dest)] = {a: (lo, hi) for a, lo, hi in original[dest]}
        for line in text.splitlines():
            if line.startswith("UPDATE"):
                dest, *spells = map(int, re.findall(r"\d+", line.split("WHERE")[1].split(";")[0]))
                for spell in spells:
                    expected[dest][spell] = (expected[dest][spell][0], 255)
            elif line.startswith("INSERT"):
                fields = list(map(int, re.findall(r"\d+", line.split("',", 1)[1].split(";")[0])))
                if " SELECT " in line:
                    dest, src = fields
                    expected[dest] = {a: (lo, hi) for a, lo, hi in original[str(src)]}
                else:
                    dest, spell, low, high = fields[:4]
                    expected[dest][spell] = (low, high)
        actual = {}
        for row in self.tables[lists.SPELL_LISTS].values():
            entries = row["spells"]
            if isinstance(entries, list):
                entries = {key: {"min_level": 0, "max_level": 255} for key in entries}
            actual[row["id"]] = {
                self.core["spells"][key]["id"]: (rng["min_level"], rng["max_level"]) for key, rng in entries.items()
            }
        self.assertEqual(expected, actual)
        self.assertEqual(len(actual), 24)
        self.assertEqual(sum(map(len, actual.values())), 677)

    def test_every_pool_and_archived_skill_in_order(self):
        tables = self.core[lists.SKILL_LISTS] | self.tables[lists.SKILL_LISTS]
        skills = self.core[lists.SKILLS] | self.tables[lists.SKILLS]
        profiles = {int(k): v.copy() for k, v in self.profiles[lists.SKILL_LISTS].items()}
        sql = lists.read(self.archive / "015_mob_skill_lists.sql.legacy").decode()
        for row in re.findall(r"^INSERT INTO .*?VALUES \('.*?',(\d+),(\d+)\)", sql, re.M):
            list_id, member = map(int, row)
            profiles.setdefault(list_id, []).append(member)
        for original, expected in profiles.items():
            token = self.mapping[lists.SKILL_LISTS][str(original)]
            actual = [skills[key]["id"] for key in tables[token]["skills"]]
            self.assertEqual(actual, expected, f"List {original}")
        pool_sql = lists.read(self.archive / "020_mob_pools.sql.legacy").decode()
        pools = re.findall(r"^INSERT INTO .*? VALUES \((.*)\);", pool_sql, re.M)
        self.assertEqual(len(pools), 179)
        for pool in pools:
            row = next(csv.reader([pool], quotechar="'", escapechar="\\"))
            for col, table in [(21, lists.SPELL_LISTS), (24, lists.SKILL_LISTS)]:
                if row[col] != "0":
                    key = self.mapping[table][row[col]]
                    self.assertIn(key, self.core[table] | self.tables[table])
        self.assertEqual(self.report["empty_lists_in_archive"], list(range(99, 107)))
        self.assertLess(max(lists.inverted(tables)), 65000)

    def test_legacy_orcs_use_historical_membership(self):
        tables = self.core[lists.SKILL_LISTS] | self.tables[lists.SKILL_LISTS]
        skills = self.core[lists.SKILLS] | self.tables[lists.SKILLS]
        shared = [605, 606, 607, 608, 609, 1066]
        for source, expected in [("334", shared), ("65015", shared + [766])]:
            key = self.mapping[lists.SKILL_LISTS][source]
            self.assertEqual([skills[k]["id"] for k in tables[key]["skills"]], expected)
        pool_sql = lists.read(self.archive / "020_mob_pools.sql.legacy").decode()
        pools = re.findall(r"^INSERT INTO .*? VALUES \((.*)\);", pool_sql, re.M)
        rows = [next(csv.reader([pool], quotechar="'", escapechar="\\")) for pool in pools]
        self.assertEqual({int(row[0]) for row in rows if row[24] == "334"},
                         {10559, 10560, 10561, 10568, 10569, 10571, 10590, 10674})
        self.assertEqual([int(row[0]) for row in rows if row[24] == "65015"], [10078])

    def test_reject_malformed_and_conflicting_inputs(self):
        with self.assertRaisesRegex(ValueError, "Duplicate YAML key"):
            yaml.load("a: 1\na: 2\n", Loader=lists.StrictLoader)
        with patch.object(lists, "read", return_value=b"DELETE FROM some_table;"):
            with self.assertRaisesRegex(ValueError, "Unreviewed"):
                lists.parse_archive(self.module, "016_mob_skills")
        for entry in [{"other": {"id": 1148}}, {"condemnation": {"id": 1893}}]:
            with self.assertRaisesRegex(ValueError, "Conflicting"):
                lists.check_collisions(self.repo, self.module, lists.SKILLS, self.core[lists.SKILLS], entry)
        with self.assertRaisesRegex(ValueError, "Duplicate ID"):
            lists.inverted({"one": {"id": 7}, "two": {"id": 7}})


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", type=Path, required=True)
    parser.add_argument("--module", type=Path, required=True)
    args = parser.parse_args()
    ConverterTests.repo, ConverterTests.module = args.repo, args.module
    unittest.main(argv=["test_lists"], verbosity=2)
