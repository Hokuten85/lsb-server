"""Regression checks for the static disabled-profile guardrails."""

import unittest
from pathlib import Path

if __package__:
    from . import validate_content as validator
else:
    import validate_content as validator


class DisabledProfileTests(unittest.TestCase):
    def test_rejects_active_module_or_nested_entry_even_with_comment_marker(self):
        modules = validator.ROOT / "modules"
        lines = ["# legacy_limbus/", "custom/lua/test_npcs_in_gm_home.lua"]
        validator.check_module_selection(lines, modules)
        for active in ("legacy_limbus/", "legacy_limbus", "legacy_limbus/lua/bootstrap.lua",
                       r"legacy_limbus\sql\activate", "./", "custom/../legacy_limbus"):
            with self.subTest(active=active), self.assertRaises(AssertionError):
                validator.check_module_selection(lines + [active], modules)

    def test_rejects_missing_or_active_bootstrap_fields(self):
        source = "xi.legacyLimbus = { enabled = false, serverGameplayReady = false, }"
        validator.check_bootstrap(source)
        for invalid in (source.replace("false", "true", 1),
                        source.replace("serverGameplayReady = false", "serverGameplayReady = true"),
                        source.replace("enabled = false,", ""), source + "\nxi.legacyLimbus.enabled = true"):
            with self.assertRaises(AssertionError):
                validator.check_bootstrap("-- enabled = false,\n" + invalid)

    def test_rejects_loadable_sql_or_incomplete_archive(self):
        archive = Path("one.sql.legacy")
        expected = {archive}
        validator.check_archives(expected | {Path("restore.sql.rollback")}, expected)
        for actual in (set(), {archive, Path("also.sql.legacy")}, {archive, Path("load.SQL")}):
            with self.assertRaises(AssertionError):
                validator.check_archives(actual, expected)

    def test_shared_script_must_guard_before_mixin_or_callbacks(self):
        safe = "if not xi or not xi.legacyLimbus or xi.legacyLimbus.enabled ~= true then\n    return {}\nend"
        validator.check_shared_script("-- comment\n" + safe)
        for prefix in ("mixins = {}\n", "entity.onMobSpawn = function() end\n", "-- "):
            with self.assertRaises(AssertionError):
                validator.check_shared_script(prefix + safe)


if __name__ == "__main__":
    unittest.main()
