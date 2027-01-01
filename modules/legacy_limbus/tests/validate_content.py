#!/usr/bin/env python3
"""Check inactive legacy Limbus archives against the current native data. No SQL is executed."""

from __future__ import annotations

import csv
import io
import json
import re
import shutil
import subprocess
from collections import Counter
from pathlib import Path

import yaml


ROOT = Path(__file__).resolve().parents[3]
ACTIVATE = ROOT / "modules/legacy_limbus/sql/activate"
MOB_SKILL_LIST = ACTIVATE / "015_mob_skill_lists.sql.legacy"
MOB_SKILLS = ACTIVATE / "016_mob_skills.sql.legacy"
MOB_SPELL_LIST = ACTIVATE / "014_mob_spell_lists.sql.legacy"
DROP_LIST = ACTIVATE / "025_mob_droplist.sql.legacy"
SWAP_PROFILE = ACTIVATE / "090_swap_profile.sql.legacy"
ROLLBACK_PROFILE = ROOT / "modules/legacy_limbus/sql/rollback/090_restore_profile.sql.rollback"
DATASETS = {
    "species": (ACTIVATE / "010_mob_species_system.sql.legacy", 23, 9),
    "pools": (ACTIVATE / "020_mob_pools.sql.legacy", 28, 179),
    "groups": (ACTIVATE / "030_mob_groups.sql.legacy", 11, 217),
    "spawns": (ACTIVATE / "040_mob_spawn_points.sql.legacy", 13, 537),
    "npcs": (ACTIVATE / "050_npc_list.sql.legacy", 19, 193),
}


def fail(message: str) -> None:
    raise AssertionError(message)


def sql_rows(path: Path) -> list[list[str]]:
    rows: list[list[str]] = []
    for line in path.read_text(encoding="utf-8-sig").splitlines():
        if not line.startswith("INSERT") or " VALUES " not in line:
            continue
        match = re.search(r"\bVALUES\s*\((.*?)\)(?:\s+ON\s+DUPLICATE\s+KEY\s+UPDATE|\s*;)", line, re.I)
        if not match:
            fail(f"unable to parse SQL values row: {line}")
        values = match.group(1)
        rows.append(next(csv.reader(io.StringIO(values), quotechar="'", skipinitialspace=True)))
    return rows


def check_module_selection(lines: list[str], modules: Path) -> None:
    """Reject active files inside the legacy module and directories containing it."""
    profile = (modules / "legacy_limbus").resolve()
    if "# legacy_limbus/" not in lines:
        fail("missing the disabled legacy_limbus marker in modules/init.txt")
    for source in lines:
        line = source.strip()
        if not line or line.startswith("#"):
            continue
        selected = (modules / line.replace("\\", "/")).resolve()
        if selected.is_relative_to(profile) or profile.is_relative_to(selected):
            fail("legacy_limbus is selected in modules/init.txt")


def check_bootstrap(source: str) -> None:
    # Do not let commented examples satisfy the disabled-state check.
    active = re.sub(r"--[^\n]*", "", source)
    for field in ("enabled", "serverGameplayReady"):
        values = re.findall(rf"\b{field}\s*=\s*(.*?)(?:,|}}|$)", active, re.S)
        if [v.strip() for v in values] != ["false"]:
            fail(f"legacy bootstrap must declare only {field} = false")


def check_disabled_profile() -> None:
    modules = ROOT / "modules"
    check_module_selection((modules / "init.txt").read_text(encoding="utf-8-sig").splitlines(), modules)
    profile = modules / "legacy_limbus"
    check_bootstrap((profile / "lua/bootstrap.lua").read_text(encoding="utf-8-sig"))
    expected = {path for path, _, _ in DATASETS.values()}
    expected.update((MOB_SKILL_LIST, MOB_SKILLS, MOB_SPELL_LIST, DROP_LIST, SWAP_PROFILE))
    files = {path for path in profile.rglob("*") if path.is_file()}
    check_archives(files, expected)
    bindings = (ROOT / "src/map/lua/luautils.cpp").read_text(encoding="utf-8-sig")
    if not re.search(r'lua\.set_function\(\s*"GetFirstIDOrZero",[^;]+;[^}]+return 0;', bindings):
        fail("quiet load-time GetFirstIDOrZero binding is missing")


def check_archives(files: set[Path], expected: set[Path]) -> None:
    if any(path.suffix.lower() == ".sql" for path in files):
        fail("disabled module must contain zero loader-visible SQL files")
    if {path for path in files if path.name.endswith(".sql.legacy")} != expected:
        fail("expected exactly the ten archived SQL inputs")


def keyed_records(path: str, section: str) -> dict[int, tuple[str, dict]]:
    result = {}
    for name, record in read_yaml(ROOT / path)[section].items():
        key = record["id"]
        if type(key) is not int or key in result:
            fail(f"{path}: missing or duplicate numeric identity")
        result[key] = (name, record)
    return result


def check_shared_script(source: str) -> None:
    active = re.sub(r"--[^\n]*", "", source).strip()
    if not re.match(
        r"if not xi or not xi\.legacyLimbus or xi\.legacyLimbus\.enabled ~= true then\s+"
        r"return \{\}\s+end\b", active,
    ):
        fail("a shared mob script can register legacy behavior before checking its guard")


def check_native_zones(rows: dict[str, list[list[str]]]) -> None:
    """Pin the evidence that the legacy entity graph cannot be applied to current slots."""
    shared = {"Temenos_Aern": 30, "Yagudos_Elemental": 5}
    for zone_id, zone in ((37, "temenos"), (38, "apollyon")):
        root = ROOT / "data/zones" / zone
        doc = read_yaml(root / "mobs.yaml")
        current = {i: row.get("script") or row.get("template") for i, row in doc["spawns"].items()}
        npcs = read_yaml(root / "npcs.yaml")["npcs"]
        if set(current) & set(npcs):
            fail(f"{zone}: native mob and NPC slots overlap")
        legacy = {int(row[0]): row[2] for row in rows["spawns"] if int(row[0]) >> 12 & 0xFFF == zone_id}
        legacy_npcs = {int(row[0]) for row in rows["npcs"] if int(row[0]) >> 12 & 0xFFF == zone_id}
        if not legacy_npcs <= current.keys() or any(current.get(i) == name for i, name in legacy.items()):
            fail(f"{zone}: changed legacy slot overlap requires a new migration review")
        if "ancient_beastcoin" in (root / "mobs.yaml").read_text(encoding="utf-8"):
            fail(f"{zone}: review new native coin drops separately from retired list 2861")
        if zone_id == 37:
            counts = Counter(current.values())
            for name, expected in shared.items():
                if counts[name] != expected:
                    fail(f"recheck shared Temenos binding count for {name}")
                path = ROOT / "scripts/zones/Temenos/mobs" / (name + ".lua")
                check_shared_script(path.read_text(encoding="utf-8-sig"))

    # The retired base row for drop list 2861 was one guaranteed Ancient
    # Beastcoin. The archived group references survive, but a native reward
    # binding cannot be inferred from re-used entity IDs.
    groups = {(int(r[2]), int(r[0])) for r in rows["groups"] if r[6] == "2861"}
    affected = Counter((int(r[0]) >> 12) & 0xFFF for r in rows["spawns"]
                       if ((int(r[0]) >> 12) & 0xFFF, int(r[4])) in groups)
    if len(groups) != 17 or affected != {37: 27, 38: 12}:
        fail("retired list 2861 must remain accounted for across 17 groups and 39 spawns")


def read_yaml(path: Path) -> dict:
    with path.open("rb") as stream:
        return yaml.load(stream, Loader=getattr(yaml, "CSafeLoader", yaml.SafeLoader))


def enum_names(path: Path, section: str, table: str) -> set[str]:
    """Read the source for a generated Lua enum, including explicit metadata values."""
    doc = read_yaml(path)
    metadata = doc["meta"]
    definitions = metadata.get("enum", [metadata])
    selected = [entry for entry in definitions if entry.get("lua", {}).get("table") == table]
    if len(selected) != 1:
        fail(f"{path}: expected one declaration of {table}")
    if table == "xi.item" and doc[section]["ancient_beastcoin"]["id"] != 1875:
        fail("retired reward item identity changed")
    symbols = set(doc[section])
    symbols.update(selected[0].get("values", {}))
    if selected[0].get("cpp", {}).get("none"):
        symbols.add("none")
    if not symbols or not all(isinstance(name, str) for name in symbols):
        fail(f"{path}: invalid symbol names for {table}")
    return {name.upper() for name in symbols}


def main() -> None:
    check_disabled_profile()
    rows: dict[str, list[list[str]]] = {}
    for name, (path, width, count) in DATASETS.items():
        values = sql_rows(path)
        rows[name] = values
        if len(values) != count:
            fail(f"{name}: expected {count} rows, found {len(values)}")
        wrong_widths = Counter(len(row) for row in values if len(row) != width)
        if wrong_widths:
            fail(f"{name}: expected width {width}, found {dict(wrong_widths)}")

        keys = [(row[2], row[0]) for row in values] if name == "groups" else [row[0] for row in values]
        duplicates = [key for key, occurrences in Counter(keys).items() if occurrences > 1]
        if duplicates:
            fail(f"{name}: duplicate primary keys: {duplicates[:10]}")

    pool_ids = {row[0] for row in rows["pools"]}
    pools_by_id = {row[0]: row for row in rows["pools"]}
    species_ids = {row[0] for row in rows["species"]}
    group_keys = {(int(row[2]), int(row[0])) for row in rows["groups"]}
    drop_rows = sql_rows(DROP_LIST)
    mob_skill_rows = sql_rows(MOB_SKILL_LIST)

    idempotency_contracts = {
        MOB_SKILL_LIST: r"DELETE FROM `mob_skill_lists`.*?65010 AND 65099;",
        MOB_SKILLS: r"DELETE FROM `mob_skills` WHERE `mob_skill_id` IN \(564, 1893\);",
        DROP_LIST: r"DELETE FROM `mob_droplist` WHERE `dropId` BETWEEN 4990 AND 4999;",
    }
    for sql_file, contract in idempotency_contracts.items():
        if not re.search(contract, sql_file.read_text(encoding="utf-8-sig"), re.S):
            fail(f"{sql_file}: activation lost its module-owned idempotency cleanup")

    rollback_source = ROLLBACK_PROFILE.read_text(encoding="utf-8-sig")
    for contract in (
        r"DELETE FROM `mob_spell_lists` WHERE `spell_list_id` BETWEEN 4920 AND 4939;",
        r"DELETE FROM `mob_skill_lists`.*?65010 AND 65099;",
        r"DELETE FROM `mob_skills` WHERE `mob_skill_id` IN \(564, 1893\);",
        r"DELETE FROM `mob_droplist` WHERE `dropId` BETWEEN 4990 AND 4999;",
    ):
        if not re.search(contract, rollback_source, re.S):
            fail(f"rollback lost module-owned cleanup contract: {contract}")
    mob_spell_rows = sql_rows(MOB_SPELL_LIST)
    # dbtool imports these rows into a varchar(30), and the map only loads IDs below 5000.
    overlong_spell_list_names = sorted({row[0] for row in mob_spell_rows if len(row[0]) > 30})
    if overlong_spell_list_names:
        fail(f"mob spell-list names exceed the base schema width: {overlong_spell_list_names}")
    spell_sql = MOB_SPELL_LIST.read_text(encoding="utf-8-sig")
    referenced_module_spell_list_ids = {
        int(value)
        for value in re.findall(r"\b49[23][0-9]\b", spell_sql)
    }
    if referenced_module_spell_list_ids != set(range(4920, 4940)):
        fail(f"module spell-list ID reservation changed: {sorted(referenced_module_spell_list_ids)}")
    if max(referenced_module_spell_list_ids) >= 5000:
        fail("module spell-list IDs exceed the map runtime's exclusive 5000 limit")
    native_spells = keyed_records("data/mob_spell_lists.yaml", "mob_spell_lists")
    if collisions := sorted(referenced_module_spell_list_ids & native_spells.keys()):
        fail(f"legacy spell-list IDs collide with native lists: {collisions}")
    native_skills = keyed_records("data/mob_skills.yaml", "mob_skills")
    for skill_id, script, shape in (
        (550, "hypnosis", "cone"),
        (1269, "chemical_bomb", "sphere"),
        (1536, "target_analysis", "sphere"),
    ):
        name, skill = native_skills[skill_id]
        aoe = skill.get("aoe", {})
        if skill.get("name", name) != script or shape not in aoe or aoe.get("affects") != ["hostile"]:
            fail(f"native skill {skill_id} has a different script or targeting profile")
    expected_ghrah_spells = {
        "147", "152", "157", "162", "167", "172", "176", "181", "186", "191",
        "196", "201", "259", "274",
    }
    if {row[2] for row in mob_spell_rows if row[1] == "4920"} != expected_ghrah_spells:
        fail("Temenos Ghrah packet-derived spell profile changed")
    if any(row[3:] != ["0", "255"] for row in mob_spell_rows if row[1] == "4920"):
        fail("Temenos Ghrah packet-derived spells must remain available at its staged level")
    expected_light_additions = {"34", "53", "54", "55", "57"}
    if {row[2] for row in mob_spell_rows if row[1] == "4927"} != expected_light_additions:
        fail("legacy Light Elemental packet-derived spell additions changed")
    expected_elemental_remaps = {
        "12": "4921", "13": "4922", "14": "4923", "15": "4924",
        "16": "4925", "17": "4926", "19": "4927", "18": "4939",
        "2": "4928", "3": "4929", "4": "4930", "5": "4931",
        "6": "4932", "7": "4933", "11": "4934", "20": "4935",
        "28": "4936", "36": "4937", "42": "4938",
    }
    pool_sql = (ACTIVATE / "020_mob_pools.sql.legacy").read_text(encoding="utf-8-sig")
    for base_id, module_id in expected_elemental_remaps.items():
        if f"WHERE `spell_list_id`={base_id};" not in spell_sql:
            fail(f"module spell list {module_id} no longer clones base list {base_id}")
        if base_id != "18" and f"SET `spellList`={module_id} WHERE `spellList`={base_id};" not in pool_sql:
            fail(f"legacy pools no longer remap spell list {base_id} to module list {module_id}")
    if "SET `spellList`=4939 WHERE `spellList`=18;" in pool_sql:
        fail("Dark Elemental list must be selected by the three runtime pet profiles, not remapped globally")

    elemental_pet_profiles = {
        "Aerns_Elemental.lua": {(15, 4939), (14, 4927), (12, 4924), (8, 4926), (13, 4925), (10, 4921), (11, 4922)},
        "Kindreds_Elemental.lua": {(15, 4939), (9, 4923), (13, 4925)},
        "Yagudos_Elemental.lua": {(8, 4926), (10, 4921), (11, 4922)},
    }
    for filename, expected_profiles in elemental_pet_profiles.items():
        pet_text = (ROOT / "scripts/zones/Temenos/mobs" / filename).read_text(encoding="utf-8-sig")
        actual_profiles = {
            (int(model), int(spell_list))
            for model, spell_list in re.findall(r"model\s*=\s*(\d+),\s*spellList\s*=\s*(\d+)", pet_text)
        }
        if actual_profiles != expected_profiles:
            fail(f"{filename} runtime elemental profiles changed: {actual_profiles}")
    expected_packet_spell_overrides = {
        "4924": {"226"},
        "4928": {"147", "152", "157", "167", "172", "176", "186", "196", "214", "226", "231", "235", "236", "240", "245", "247", "249", "250", "252", "253", "254", "258", "259", "273", "274"},
        "4929": {"24", "34", "46", "108", "253"},
        "4930": {"29"},
        "4931": {"145", "150", "155", "170", "220"},
        "4932": {"421", "423"},
        "4933": {"321", "324", "327", "330", "333", "336", "339", "345", "348", "351"},
        "4934": {"152", "235", "237", "247", "259", "273"},
        "4935": {"5", "10", "24", "30", "34", "46"},
        "4936": {"172", "236", "237", "238"},
        "4937": {"237", "240", "253"},
        "4938": {"34", "221", "254", "258"},
    }
    actual_packet_spell_overrides = {
        list_id: {row[2] for row in mob_spell_rows if row[1] == list_id}
        for list_id in expected_packet_spell_overrides
    }
    if actual_packet_spell_overrides != expected_packet_spell_overrides:
        fail(f"packet-derived Limbus spell overrides changed: {actual_packet_spell_overrides}")
    if [row for row in mob_skill_rows if row[1] == "34"] != [
        ["Avatar-Carbuncle", "34", "908"],
        ["Avatar-Carbuncle", "34", "909"],
    ]:
        fail("legacy Carbuncle skill override must add Shining Ruby and Glittering Ruby")
    expected_packet_skill_lists = {
        "65010": {"590", "591", "592", "1081"},
        "65011": {"662", "664", "665", "667", "658"},
        "65012": {"771", "774", "777", "780", "770"},
        "65013": {"559", "560", "563", "1148", "1149", "564"},
        "65015": {"605", "606", "607", "608", "609", "1066", "766"},
        "65017": {"662", "664", "665", "666", "663"},
    }
    actual_packet_skill_lists = {
        list_id: {row[2] for row in mob_skill_rows if row[1] == list_id}
        for list_id in expected_packet_skill_lists
    }
    if actual_packet_skill_lists != expected_packet_skill_lists:
        fail(f"packet-derived legacy Limbus skill lists changed: {actual_packet_skill_lists}")
    restored_mob_skills = sql_rows(MOB_SKILLS)
    restored_skill_headers = {row[0]: row[:3] for row in restored_mob_skills}
    if restored_skill_headers != {
        "564": ["564", "311", "condemnation"],
        "1893": ["1893", "438", "spirit_surge"],
    }:
        fail(f"legacy mob-skill overrides changed: {restored_skill_headers}")
    timing_sql = MOB_SKILLS.read_text(encoding="utf-8")
    packet_prepare_times = {}
    for match in re.finditer(
        r"SET\s+`mob_prepare_time`\s*=\s*(\d+)\s+WHERE\s+`mob_skill_id`\s+IN\s*\(([^)]+)\)",
        timing_sql,
        re.IGNORECASE,
    ):
        for skill_id in re.findall(r"\d+", match.group(2)):
            packet_prepare_times[skill_id] = match.group(1)
    expected_packet_prepare_times = {
        **{skill_id: "2800" for skill_id in ("513", "514")},
        "611": "3000",
        "663": "3000",
        **{skill_id: "500" for skill_id in ("762", "764", "766")},
        **{
            skill_id: "1000"
            for skill_id in (
                "521", "524", "609", "1259", "1260", "1261", "1262", "1263",
                "1264", "1265", "1266", "1268", "1269", "1522", "1523",
            )
        },
        **{skill_id: "2000" for skill_id in ("1386", "1521", "1524")},
        "1540": "0",
    }
    if packet_prepare_times != expected_packet_prepare_times:
        fail(f"packet-derived Limbus prepare times changed: {packet_prepare_times}")
    backup_match = re.search(
        r"INSERT IGNORE INTO `legacy_limbus_backup_mob_skill_timing`.*?WHERE `mob_skill_id` IN \((.*?)\);",
        timing_sql,
        re.S,
    )
    if not backup_match:
        fail("legacy Limbus timing backup selection is missing")
    backed_up_skill_ids = set(re.findall(r"\d+", backup_match.group(1)))
    if missing := sorted(set(expected_packet_prepare_times) - backed_up_skill_ids):
        fail(f"module timing overrides are not rollback-safe: {missing}")
    for evidence_hash in (
        "ae54963e9045880577fd977412823e3218c3f6c00015f3045f389a2f12bd2d70",
        "29d44378e950ff2ef98a552561f815bb794e730f5cb8f3ca2498166454928ddb",
        "1f3a7198028f093299aa9e82925de7f0ac96f736a8add08ceaa049713bdcc457",
        "511ce4fb5b7c916d36e397c16191662e976ec4200fd6513d778e317f07bc66aa",
        "e6e9b73de6235ebeee5338d3842a0880b0e488f7aec0e92b32c2efad76f8d112",
        "235b76ace18849a73ade63683e77c86ed090c7d260717d2ef6089a46a9faff01",
    ):
        if evidence_hash not in timing_sql:
            fail(f"module timing override lost provenance hash: {evidence_hash}")
    if not re.search(
        r"UPDATE `mob_skills` AS `current`.*?legacy_limbus_backup_mob_skill_timing.*?"
        r"SET `current`\.`mob_prepare_time` = `backup`\.`mob_prepare_time`",
        rollback_source,
        re.S,
    ):
        fail("rollback no longer restores displaced mob-skill preparation times")
    expected_global_prepare_times = {
        "663": "1500",
        "606": "1000",
        "617": "3000",
        "618": "3000",
        "620": "3000",
        "651": "1000",
        "1378": "3000",
        "1444": "1000",
        "762": "1500",
        "764": "1500",
        "766": "1500",
    }
    dataset = (ROOT / "src/map/data/datasets/mob_skills/dataset.cpp").read_text(encoding="utf-8")
    default = re.search(r"kDefaultReadyTime\s*\{\s*(\d+)\s*\}", dataset)
    if not default or "source.ready_time.value_or(kDefaultReadyTime)" not in dataset:
        fail("cannot verify the native default ready time")
    actual_global_prepare_times = {
        skill_id: str(native_skills[int(skill_id)][1].get("ready_time", int(default.group(1))))
        for skill_id in expected_global_prepare_times
    }
    if actual_global_prepare_times != expected_global_prepare_times:
        fail(f"cross-zone packet-derived prepare times changed: {actual_global_prepare_times}")
    expected_pool_skill_lists = {
        "10501": "65010",
        "10003": "65011",
        "10507": "65012",
        "10512": "65013",
        "10550": "2089",
        "10078": "65015",
        "10614": "124",
        "10659": "65017",
    }
    actual_pool_skill_lists = {pool_id: pools_by_id[pool_id][24] for pool_id in expected_pool_skill_lists}
    if actual_pool_skill_lists != expected_pool_skill_lists:
        fail(f"packet-derived Limbus pool skill lists changed: {actual_pool_skill_lists}")
    if pools_by_id["10614"][5:7] != ["4", "1"]:
        fail("Temenos Ghrah must retain packet-observed Manafont through its BLM/WAR job profile")
    if pools_by_id["10614"][21] != "4920":
        fail("Temenos Ghrah must retain its packet-observed module spell list")
    if len(drop_rows) != 14 or any(len(row) != 6 for row in drop_rows):
        fail("module drop list must contain fourteen six-column rows")
    if {row[0] for row in drop_rows} != {"4990", "4991", "4992", "4993"}:
        fail("module drop-list IDs must remain in the reserved legacy_limbus range")
    central_third_drops = [row for row in drop_rows if row[0] == "4990"]
    if any(row[4] != "1875" or row[5] != "240" for row in central_third_drops):
        fail("Central Temenos 3F drop list must contain two optional Ancient Beastcoin rolls")
    central_fourth_avatar_drops = [row for row in drop_rows if row[0] == "4991"]
    if len(central_fourth_avatar_drops) != 3 or any(
        row[4] != "1875" or row[5] != "1000" for row in central_fourth_avatar_drops
    ):
        fail("Central Temenos 4F Mystic Avatars must have exactly three guaranteed Beastcoins")
    central_apollyon_drops = [row for row in drop_rows if row[0] == "4992"]
    if [row[5] for row in central_apollyon_drops] != ["1000", "1000", "1000", "100", "100", "100", "100"]:
        fail("Central Apollyon normal mobs must have three guaranteed plus four optional Beastcoin rolls")
    eastern_avatar_drops = [row for row in drop_rows if row[0] == "4993"]
    if [row[4:] for row in eastern_avatar_drops] != [["1875", "1000"], ["1875", "240"]]:
        fail("Eastern Temenos Mystic Avatars must have one guaranteed plus one provisional 24% Beastcoin roll")
    if any(row[6] in {"4990", "4991"} for row in rows["groups"] if int(row[2]) != 37):
        fail("module-owned Central Temenos drop lists leaked outside zone 37")
    if any(row[6] == "4992" for row in rows["groups"] if int(row[2]) != 38):
        fail("module-owned Central Apollyon drop list leaked outside zone 38")
    eastern_avatar_group_ids = {"231", "233", "235", "237", "239", "241", "243"}
    eastern_avatar_groups = [row for row in rows["groups"] if row[2] == "37" and row[0] in eastern_avatar_group_ids]
    if {row[0] for row in eastern_avatar_groups} != eastern_avatar_group_ids or any(
        row[6] != "4993" for row in eastern_avatar_groups
    ):
        fail("all seven Eastern Temenos Mystic Avatar groups must use module drop list 4993")
    if any(
        row[6] == "4993" and (row[2] != "37" or row[0] not in eastern_avatar_group_ids)
        for row in rows["groups"]
    ):
        fail("Eastern Temenos Mystic Avatar drop list 4993 leaked outside its seven groups")
    if any(row[6] == "2860" for row in eastern_avatar_groups):
        fail("Eastern Temenos Mystic Avatar groups still use the one-coin base drop list 2860")
    if missing := sorted({row[1] for row in rows["groups"] if row[1] not in pool_ids}):
        fail(f"groups reference missing pools: {missing}")
    if missing := sorted({row[3] for row in rows["pools"] if int(row[3]) >= 10000 and row[3] not in species_ids}):
        fail(f"pools reference missing module species: {missing}")
    for row in rows["spawns"]:
        zone_id = (int(row[0]) >> 12) & 0xFFF
        if (zone_id, int(row[4])) not in group_keys:
            fail(f"spawn {row[0]} references missing zone/group {zone_id}/{row[4]}")

    staged_mob_ids = {int(row[0]) for row in rows["spawns"]}
    staged_npc_ids = {int(row[0]) for row in rows["npcs"]}
    if collisions := sorted(staged_mob_ids & staged_npc_ids):
        fail(f"legacy mobs and NPCs collide in the shared entity-ID namespace: {collisions[:10]}")

    swap_sql = SWAP_PROFILE.read_text(encoding="utf-8-sig")
    cross_table_contracts = (
        r"INNER JOIN `legacy_limbus_stage_npc_list` AS legacy_rows\s+ON legacy_rows\.`npcid` = current_rows\.`mobid`;",
        r"INNER JOIN `legacy_limbus_stage_mob_spawn_points` AS legacy_rows\s+ON legacy_rows\.`mobid` = current_rows\.`npcid`;",
    )
    for contract in cross_table_contracts:
        # Each join must occur once in backup and once in active-row removal.
        if len(re.findall(contract, swap_sql)) != 2:
            fail(f"profile swap lost cross-table entity collision handling: {contract}")

    spawn_group = {int(row[0]): int(row[4]) for row in rows["spawns"]}
    expected_temenos_groups = {
        **{entity_id: 230 for entity_id in range(16928840, 16928844)},
        16928844: 231,
        **{entity_id: 232 for entity_id in range(16928849, 16928853)},
        16928853: 233,
        **{entity_id: 234 for entity_id in range(16928858, 16928862)},
        16928862: 235,
        **{entity_id: 236 for entity_id in range(16928867, 16928871)},
        16928871: 237,
        **{entity_id: 238 for entity_id in range(16928876, 16928880)},
        16928880: 239,
        **{entity_id: 240 for entity_id in range(16928885, 16928889)},
        16928889: 241,
        16928894: 243,
        **{entity_id: 327 + entity_id - 16928991 for entity_id in range(16928991, 16928997)},
        16929039: 259,
        16929040: 261,
        16929041: 263,
        16929042: 265,
        16929043: 267,
        16929044: 269,
    }
    if mismatched := {
        entity_id: (spawn_group.get(entity_id), group_id)
        for entity_id, group_id in expected_temenos_groups.items()
        if spawn_group.get(entity_id) != group_id
    }:
        fail(f"packet-validated Eastern/Central Temenos group mappings changed: {mismatched}")
    expected_aern_groups = {
        16929053: 313, 16929054: 314, 16929055: 308, 16929057: 319, 16929058: 317,
        16929060: 320, 16929061: 307, 16929062: 324, 16929063: 316, 16929064: 311,
        16929065: 310, 16929066: 321, 16929069: 308, 16929071: 319, 16929072: 311,
        16929073: 317, 16929075: 316, 16929076: 314, 16929077: 315, 16929078: 306,
        16929079: 321, 16929082: 320, 16929083: 312, 16929084: 313, 16929085: 324,
        16929086: 307, 16929087: 310,
    }
    if mismatched := {
        entity_id: (spawn_group.get(entity_id), group_id)
        for entity_id, group_id in expected_aern_groups.items()
        if spawn_group.get(entity_id) != group_id
    }:
        fail(f"packet-derived Central Basement Aern job mappings changed: {mismatched}")
    central_third_groups = [row for row in rows["groups"] if row[2] == "37" and row[6] == "4990"]
    if len(central_third_groups) != 17:
        fail(f"Central Temenos 3F expected 17 normal-mob groups on drop list 4990, found {len(central_third_groups)}")
    central_fourth_avatar_groups = [row for row in rows["groups"] if row[2] == "37" and row[6] == "4991"]
    if len(central_fourth_avatar_groups) != 6 or [row[0] for row in central_fourth_avatar_groups] != [
        "327", "328", "329", "330", "331", "332"
    ]:
        fail("Central Temenos 4F Mystic Avatars must use elemental groups 327-332/drop list 4991")
    central_apollyon_groups = [row for row in rows["groups"] if row[2] == "38" and row[6] == "4992"]
    if len(central_apollyon_groups) != 21:
        fail(f"Central Apollyon expected 21 normal-mob groups on drop list 4992, found {len(central_apollyon_groups)}")
    sw_elemental_groups = [row for row in rows["groups"] if row[2] == "38" and 215 <= int(row[0]) <= 222]
    if len(sw_elemental_groups) != 8 or any(row[6] != "2856" for row in sw_elemental_groups):
        fail("SW Apollyon elementals must use the optional one-coin drop list 2856")

    battlefield_files = sorted((ROOT / "scripts/battlefields/Apollyon").glob("*.lua"))
    battlefield_files += sorted((ROOT / "scripts/battlefields/Temenos").glob("*.lua"))
    if len(battlefield_files) != 14:
        fail(f"expected 14 battlefields, found {len(battlefield_files)}")

    id_files = [ROOT / "scripts/zones/Apollyon/IDs.lua", ROOT / "scripts/zones/Temenos/IDs.lua"]
    for id_file in id_files:
        id_source = id_file.read_text(encoding="utf-8-sig")
        if "local legacyLimbusGetFirstID = GetFirstIDOrZero" not in id_source or \
                "return legacyLimbusGetFirstID(name)" not in id_source:
            fail(f"{id_file}: module-owned ID lookups must fail closed while legacy Limbus is disabled")

    ids_text = "\n".join(path.read_text(encoding="utf-8-sig") for path in id_files)
    battlefield_text = "\n".join(path.read_text(encoding="utf-8-sig") for path in battlefield_files)
    for path in battlefield_files:
        source = path.read_text(encoding="utf-8-sig")
        guard = re.search(r"if not xi\.limbus\.isEnabled\(\) then\s+return xi\.limbus\.disabledContent\(", source)
        if not guard or guard.start() > source.find("Limbus:new("):
            fail(f"{path}: expected a disabled guard before constructing the battlefield")
    basement_text = (ROOT / "scripts/battlefields/Temenos/central_temenos_basement.lua").read_text(encoding="utf-8-sig")
    aern_mixin_text = (ROOT / "scripts/mixins/families/aern.lua").read_text(encoding="utf-8-sig")
    for required_fragment in (
        "mob:setLocalVar('AERN_RERAISE_MAX', 3)",
        "mob:setLocalVar('AERN_RERAISE_DELAY_MS', 10000)",
        "if quantity < 3 then",
        "loot:addItem(xi.item.ANCIENT_BEASTCOIN, xi.drop_rate.UNCOMMON)",
        "1bb0a21ac755f58bb4ab31bf76d313b8c37947af3793e1052915ad1d04a069f0",
        "3fc9f679ab162115b27b16efec4f262ee28c4b3c6ec89930543c08a0aa322392",
        "dbe0cbe057da5bf3536d72f5870ba4575e25a9f827bd38b9bbd5afbd72e80bb7",
    ):
        if required_fragment not in basement_text:
            fail(f"Central Basement P1 policy or provenance changed: {required_fragment}")
    if "AERN_RERAISE_CHANCE" in basement_text:
        fail("Central Basement must preserve the shared 40-percent continuation chance")
    basement_aern_group_ids = {
        str(group_id) for group_id in range(306, 325)
        if group_id not in {309, 318, 322, 323}
    }
    basement_aern_groups = [
        row for row in rows["groups"]
        if row[2] == "37" and row[0] in basement_aern_group_ids
    ]
    if {row[0] for row in basement_aern_groups} != basement_aern_group_ids or any(
        row[6] != "2861" for row in basement_aern_groups
    ):
        fail("every Central Basement Aern must retain base drop list 2861")
    check_native_zones(rows)
    lua_loot_source = (ROOT / "src/map/lua/lua_loot.cpp").read_text(encoding="utf-8-sig")
    mob_drop_source = (ROOT / "src/map/entities/mob_entity.cpp").read_text(encoding="utf-8-sig")
    if not re.search(
        r"CLuaLootContainer::addItem\([^)]*\).*?addItemToContainer\(item, RATE_PERCENTAGES\[rate\], va, false\);",
        lua_loot_source,
        re.S,
    ) or not re.search(
        r"if \(!item\.hasFixedRate\)\s*\{\s*itemDropRate = thDropRateFunction\(m_THLvl, itemDropRate\);",
        mob_drop_source,
        re.S,
    ):
        fail("ordinary loot:addItem no longer applies LSB Treasure Hunter exactly once")
    if not re.search(
        r"local reraiseDelay = mob:getLocalVar\('AERN_RERAISE_DELAY_MS'\).*?"
        r"if reraiseDelay <= 0 then\s+reraiseDelay = 12000\s+end.*?mob:timer\(reraiseDelay,",
        aern_mixin_text,
        re.S,
    ):
        fail("Aern delay override must preserve the 12-second default outside Central Basement")
    if not re.search(
        r"mobs\s*=\s*\{\s*'Temenos_Ghrah'\s*\}.*?mixins\s*=\s*\{\s*require\('scripts/mixins/job_special'\)\s*\}",
        basement_text,
        re.S,
    ):
        fail("Temenos Ghrah must receive the job-special mixin that drives packet-observed Manafont")

    entity_ids = {int(row[0]) for row in rows["spawns"] + rows["npcs"]}
    entity_names = (
        {row[1] for row in rows["spawns"]}
        | {row[2] for row in rows["spawns"]}
        | {row[1] for row in rows["npcs"]}
        | {row[2] for row in rows["npcs"]}
    )
    group_names = {row[3] for row in rows["groups"]}

    explicit_ids = {int(value) for value in re.findall(r"\b(169\d{5})\b", ids_text)}
    if missing := sorted(explicit_ids - entity_ids):
        fail(f"ID maps reference missing entities: {missing}")
    first_names = set(re.findall(r"GetFirstID\('([^']+)'\)", ids_text))
    if missing := sorted(first_names - entity_names):
        fail(f"GetFirstID references missing entities: {missing}")

    mob_names: set[str] = set()
    for block in re.findall(r"mobs\s*=\s*\{([^}]*)\}", battlefield_text, re.S):
        mob_names.update(re.findall(r"'([^']+)'", block))
    if missing := sorted(name for name in mob_names if name not in entity_names and name not in group_names):
        fail(f"battlefields reference missing mobs: {missing}")
    entry_names = set(re.findall(r"entryNpc\s*=\s*'([^']+)'", battlefield_text))
    for block in re.findall(r"entryNpcs\s*=\s*\{([^}]*)\}", battlefield_text, re.S):
        entry_names.update(re.findall(r"'([^']+)'", block))
    if missing := sorted(entry_names - entity_names):
        fail(f"battlefields reference missing entry NPCs: {missing}")

    if re.search(r"\{\s*item\s*=", battlefield_text):
        fail("legacy loot field 'item' found; current LSB requires 'itemId'")
    used_items = set(re.findall(r"xi\.item\.([A-Z][A-Z0-9_]*)", battlefield_text))
    if missing := sorted(used_items - enum_names(ROOT / "data/items.yaml", "items", "xi.item")):
        fail(f"battlefields reference missing item constants: {missing}")
    if re.search(r"xi\.ki\.", battlefield_text):
        fail("obsolete key-item table, expected xi.keyItem")
    used_key_items = set(re.findall(r"xi\.keyItem\.([A-Z][A-Z0-9_]*)", battlefield_text))
    if missing := sorted(used_key_items - enum_names(ROOT / "data/enums/key_item.yaml", "values", "xi.keyItem")):
        fail(f"battlefields reference missing key-item constants: {missing}")

    completion_title_expectations = {
        "scripts/battlefields/Apollyon/central_apollyon.lua": (
            "title = xi.title.APOLLYON_RAVAGER",
            "e289397c1abe3326da191879d0e3954e34b4495731899ba31909dc232a8e1716",
            "ef2a728e165fb4a0b2dd1ef8a868909306a01a8369f82ffee40ee3e7c93669c0",
        ),
        "scripts/battlefields/Temenos/central_temenos_4th_floor.lua": (
            "title = xi.title.TEMENOS_LIBERATOR",
            "16f7e4d6a97dafebc6be28362709a751daf64538516efc8aec9637f3b7fbe07d",
            "9fe4db85de4c19a6491776133cba253765ba3c8bfa0576b34a20a4399beb06ea",
        ),
    }
    completion_title_analysis = "34e19e5fb28559aed274246ab97953bb045cb001608b4c2962b86eb9c24c3e61"
    for relative_path, evidence in completion_title_expectations.items():
        source_text = (ROOT / relative_path).read_text(encoding="utf-8-sig")
        for required_fragment in (*evidence, completion_title_analysis):
            if required_fragment not in source_text:
                fail(f"{relative_path} lost its packet-backed completion title or provenance: {required_fragment}")

    used_titles = set(re.findall(r"xi\.title\.([A-Z][A-Z0-9_]*)", battlefield_text))
    if missing := sorted(used_titles - enum_names(ROOT / "data/enums/title.yaml", "values", "xi.title")):
        fail(f"battlefields reference missing title constants: {missing}")

    client_dir = ROOT / "modules/legacy_limbus/client"
    client_manifest = json.loads((client_dir / "manifest.json").read_text(encoding="utf-8"))
    routing = client_manifest["routing"]
    allocation = client_manifest["allocation"]
    if routing["profile"] != 400:
        fail("managed client manifest must remain aligned with the current-client XIDivert profile 400")
    if allocation["source_profile"] != 501 or allocation["selected_profile"] != routing["profile"]:
        fail("client manifest lost the Phoenix source-profile/current-client allocation boundary")
    retail_audit = allocation["retail_audit"]
    if retail_audit["source_profile_501"]["classification"] != "incompatible":
        fail("client manifest must mechanically reject Phoenix profile 501 on the audited retail tables")
    if retail_audit["selected_profile_400"]["classification"] != "empty":
        fail("client manifest profile 400 must retain its verified-empty allocation evidence")
    if routing["event"]["vtable_index"] != routing["profile"] + 57881:
        fail("managed client event route no longer follows the audited XIDivert formula")
    if routing["message"]["vtable_index"] != 57945 + routing["profile"]:
        fail("managed client message route no longer follows the audited XIDivert formula")
    bootstrap_text = (ROOT / "modules/legacy_limbus/lua/bootstrap.lua").read_text(encoding="utf-8")
    if not re.search(r"SAGHEERA_LEGACY_MENU\s*=.*?eventId\s*=\s*310,.*?zoneId\s*=\s*246,.*?textTable\s*=\s*400,.*?sourceProfile\s*=\s*501,", bootstrap_text, re.S):
        fail("server Sagheera route metadata no longer matches the managed client profile")
    if list(client_dir.rglob("*.DAT")):
        fail("Square Enix DAT binaries must not be committed inside the server module")

    lua_files = battlefield_files + id_files
    lua_files += sorted((ROOT / "scripts/zones/Apollyon/mobs").glob("*.lua"))
    lua_files += sorted((ROOT / "scripts/zones/Temenos/mobs").glob("*.lua"))
    lua_files += [ROOT / "scripts/globals/limbus.lua"]
    lua_files += [ROOT / "scripts/actions/mobskills/condemnation.lua"]
    lua_files += [ROOT / "scripts/actions/mobskills/spirit_surge.lua"]
    mob_script_text = "\n".join(path.read_text(encoding="utf-8-sig") for path in lua_files)
    if "xi.jsa." in mob_script_text:
        fail("legacy Limbus references undefined xi.jsa constants; use xi.mobSkill job-special IDs")
    if "zone == xi.zone.TEMENOS" not in (ROOT / "scripts/actions/mobskills/condemnation.lua").read_text(encoding="utf-8"):
        fail("packet-observed Temenos Condemnation must pass its mob-skill zone gate")
    used_mob_skills = set(re.findall(r"xi\.mobSkill\.([A-Z][A-Z0-9_]*)", mob_script_text))
    if missing := sorted(used_mob_skills - enum_names(ROOT / "data/mob_skills.yaml", "mob_skills", "xi.mobSkill")):
        fail(f"legacy Limbus references missing mob-skill constants: {missing}")
    if luac := shutil.which("luac"):
        for path in lua_files:
            subprocess.run([luac, "-p", str(path)], cwd=ROOT, check=True)
    if lua := shutil.which("lua"):
        for smoke_test in (
            "module_activation_smoke.lua.test",
            "sagheera_client_route_smoke.lua.test",
            "battlefield_constructor_smoke.lua.test",
            "entry_event_packet_smoke.lua.test",
            "lifecycle_packet_smoke.lua.test",
            "central_temenos_4th_floor_packet_smoke.lua.test",
            "se_apollyon_item_crate_packet_smoke.lua.test",
            "temenos_western_item_crate_packet_smoke.lua.test",
            "intermediate_item_crate_material_packet_smoke.lua.test",
            "proto_ultima_packet_smoke.lua.test",
            "spirit_surge_packet_smoke.lua.test",
            "condemnation_packet_smoke.lua.test",
            "elemental_pet_packet_smoke.lua.test",
            "final_crate_packet_smoke.lua.test",
            "central_temenos_basement_p1_smoke.lua.test",
        ):
            subprocess.run(
                [lua, str(ROOT / "modules/legacy_limbus/tests" / smoke_test)],
                cwd=ROOT,
                check=True,
            )

    print(
        "validated disabled legacy Limbus: "
        f"{len(battlefield_files)} battlefields, {len(entity_ids)} entities, "
        f"{len(mob_names)} battlefield mob names, 10 SQL archives, 0 loadable SQL files. "
        f"Lua syntax: {'passed' if luac else 'skipped'}. Lua mocks: {'passed' if lua else 'skipped'}. "
        "Retired drop list 2861 remains unbound (17 groups, 39 legacy spawns). No activation verified."
    )


if __name__ == "__main__":
    main()
