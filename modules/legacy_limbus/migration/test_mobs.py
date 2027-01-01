import unittest

from mobs import look, merge_patch, species_overlay, sql_rows


class MobConversionTests(unittest.TestCase):
    def test_sql_values_preserve_mysql_escaped_text_and_empty_cell(self):
        source = "INSERT INTO `fixture` VALUES (7,'Crab, King','Boulder''s Rock',NULL);\n"
        self.assertEqual(sql_rows(source, "fixture", 4), [["7", "Crab, King", "Boulder's Rock", "NULL"]])

    def test_sql_rows_refuse_unknown_insert_and_malformed_values(self):
        for source in ["INSERT INTO `other` VALUES (1);", "INSERT INTO `fixture` VALUES (1,);", "INSERT INTO `fixture` VALUES (1"]:
            with self.assertRaises(ValueError):
                sql_rows(source, "fixture", 1)

    def test_look_handles_native_kinds_and_rejects_unmapped_bytes(self):
        self.assertEqual(look("0x0000ce0000000000000000000000000000000000"), {"type": "standard", "model": 206})
        self.assertEqual(look("0x0500450100000000000000000000000000000000"), {"type": "misc", "model": 325})
        self.assertEqual(look("0x0100030402000000000000000000000000000000"), {"type": "equipped", "race": 4, "face": 3, "head": 2})
        with self.assertRaises(ValueError):
            look("0x0000ce0001000000000000000000000000000000")

    def test_recursive_patch_explicitly_removes_old_spawn_properties(self):
        before = {"path": [[1, 2, 3]], "attributes": {"stats": {"mp": 100, "hp": 12}}}
        current = {"at": [1, 2, 3, 0], "attributes": {"stats": {"hp": 40}}}
        self.assertEqual(merge_patch(before, current),
                         {"path": None, "at": [1, 2, 3, 0], "attributes": {"stats": {"mp": None, "hp": 40}}})

    def test_resolves_historical_species_name_before_native_numeric_collision(self):
        native = {"ecosystems": {
            "bird": {"families": {"harpeia": {"species": {"harpeia": {"id": 184}}}}},
            "beastmen": {"families": {"goblin": {"species": {"moblin": {"id": 127}}}}},
        }}
        historical = {184: ["184", "Moblin", "77", "Goblin", "6", "Beastmen", "40", "92", "140", *(["1"] * 11), "5.0", "1", "0"]}
        enums = {"element": {5: "thunder"}, "stat_rank": {1: "a"}, "detects": {1: "sight"}}
        names, attributes, overlay, _ = species_overlay(native, {}, historical, {184}, enums, [])
        self.assertEqual(names, {184: "moblin"})
        self.assertEqual(attributes[184]["element"], "thunder")
        self.assertEqual(overlay, {"ecosystems": {}})


if __name__ == "__main__":
    unittest.main()
