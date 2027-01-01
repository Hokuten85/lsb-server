"""Check historical source identity, independent loot rolls, NPCs and slot ownership."""
import re
import unittest

import drops
import mobs
import npc
from replay import MODULE, ROOT, apply, load, verify_slots, npc_patch


class ArchiveTests(unittest.TestCase):
    def test_independent_base_rolls_match_the_pre_conversion_table(self):
        raw = mobs.git_blob(ROOT, "38d04f84e3ff069101fd334b9650770c73fe7696", "sql/mob_droplist.sql").decode()
        rates = dict(re.findall(r"SET (@\w+) = (\d+);", raw))
        for key, rolls in drops.INHERITED.items():
            rows = re.findall(rf"VALUES \({key},0,0,1000,1875,(@\w+)\);", raw)
            self.assertEqual([int(rates[name]) for name in rows], rolls)
        self.assertEqual(sum(map(len, drops.INHERITED.values())), 35)

    def test_repeated_rolls_and_invalid_members(self):
        loot = drops.build(ROOT, MODULE)
        self.assertEqual(loot[0], {})
        self.assertEqual(loot[2861], {"drops": [{"chance": "always", "item": "ancient_beastcoin"}]})
        self.assertEqual([r["chance"] for r in loot[4990]["drops"]], ["very_common"] * 2)
        raw = (MODULE / "sql/activate/025_mob_droplist.sql.legacy").read_text(encoding="utf-8")
        for bad in [raw.replace(",1875,", ",1876,", 1), raw + "\n" + raw, ""]:
            with self.assertRaises(ValueError):
                drops.archived_rates(bad)

    def test_group_rewards_and_placements(self):
        loot = drops.build(ROOT, MODULE)
        raw = (MODULE / "sql/activate/030_mob_groups.sql.legacy").read_text(encoding="utf-8")
        groups = mobs.sql_rows(raw, "legacy_limbus_stage_mob_groups", 11)
        zones = {zone: load(MODULE / "data/zones" / zone / "mobs.yaml") for zone in mobs.ZONES.values()}
        coins = set()
        for row in groups:
            zone = mobs.ZONES[int(row[2])]
            name = f"Legacy_Limbus_{row[1]}_{row[0]}"
            self.assertEqual(zones[zone]["templates"][name].get("loot", {}), loot[int(row[6])])
            if row[6] == "2861":
                coins.add((zone, name))
        self.assertEqual(len(coins), 17)
        self.assertEqual(sum((key, spawn["template"]) in coins for key, data in zones.items()
                             for spawn in data["spawns"].values() if spawn), 39)
        self.assertEqual(zones["temenos"]["templates"]["Legacy_Limbus_10500_200"]["species"], "moblin")

    def test_npc_roundtrip_and_exclusion(self):
        npc_zones, report = npc.build(ROOT, MODULE)
        self.assertEqual(report["rows_verified"], 193)
        self.assertEqual(sum(entry["doors"] for entry in report["zones"].values()), 72)
        for zone, count in [("temenos", 45), ("apollyon", 13)]:
            path = MODULE / "data/zones" / zone
            checked_in = load(path / "npcs.yaml")
            delta = load(path / "mobs.yaml")
            entities = npc_zones[zone]["npcs"]
            self.assertEqual(verify_slots(zone, delta, entities), checked_in)
            suppressed = {i for i, row in checked_in["npcs"].items() if row is None}
            self.assertEqual(len(suppressed), count)
            base = load(ROOT / "data/zones" / zone / "npcs.yaml")["npcs"]
            merged = apply(base, checked_in["npcs"])
            for i, row in (base | entities).items():
                if i not in suppressed:
                    self.assertEqual(merged[i], row)
            slot = min(suppressed)
            self.assertNotIn(slot, merged)
            base[slot]["at"][0] += 1
            with self.assertRaisesRegex(ValueError, "door moved"):
                npc_patch(zone, base, entities)
            delta["spawns"].pop(next(iter(entities)))
            with self.assertRaises(ValueError):
                verify_slots(zone, delta, entities)

    def test_deleted_position_is_different_from_a_zero_position(self):
        base = {"region": "current", "level": [1, 2]}
        self.assertEqual(apply(base, {"region": None}), {"level": [1, 2]})
        self.assertIn("at", apply(base, {"at": [0, 0, 0, 0]}))


if __name__ == "__main__":
    unittest.main()
