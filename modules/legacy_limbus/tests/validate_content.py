#!/usr/bin/env python3
"""Validate the legacy Limbus SQL graph and Lua battlefield declarations."""

from __future__ import annotations

import csv
import io
import re
import shutil
import subprocess
from collections import Counter
from pathlib import Path


ROOT = Path(__file__).resolve().parents[3]
ACTIVATE = ROOT / "modules/legacy_limbus/sql/activate"
DATASETS = {
    "species": (ACTIVATE / "010_mob_species_system.sql", 23, 9),
    "pools": (ACTIVATE / "020_mob_pools.sql", 28, 179),
    "groups": (ACTIVATE / "030_mob_groups.sql", 11, 211),
    "spawns": (ACTIVATE / "040_mob_spawn_points.sql", 13, 537),
    "npcs": (ACTIVATE / "050_npc_list.sql", 19, 193),
}


def fail(message: str) -> None:
    raise AssertionError(message)


def sql_rows(path: Path) -> list[list[str]]:
    rows: list[list[str]] = []
    for line in path.read_text(encoding="utf-8-sig").splitlines():
        if not line.startswith("INSERT"):
            continue
        values = line[line.index("(") + 1 : line.rindex(")")]
        rows.append(next(csv.reader(io.StringIO(values), quotechar="'", skipinitialspace=True)))
    return rows


def enum_names(path: Path) -> set[str]:
    return set(re.findall(r"^\s+([A-Z][A-Z0-9_]*)\s*=", path.read_text(encoding="utf-8"), re.M))


def main() -> None:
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
    species_ids = {row[0] for row in rows["species"]}
    group_keys = {(int(row[2]), int(row[0])) for row in rows["groups"]}
    if missing := sorted({row[1] for row in rows["groups"] if row[1] not in pool_ids}):
        fail(f"groups reference missing pools: {missing}")
    if missing := sorted({row[3] for row in rows["pools"] if int(row[3]) >= 10000 and row[3] not in species_ids}):
        fail(f"pools reference missing module species: {missing}")
    for row in rows["spawns"]:
        zone_id = (int(row[0]) >> 12) & 0xFF
        if (zone_id, int(row[4])) not in group_keys:
            fail(f"spawn {row[0]} references missing zone/group {zone_id}/{row[4]}")

    battlefield_files = sorted((ROOT / "scripts/battlefields/Apollyon").glob("*.lua"))
    battlefield_files += sorted((ROOT / "scripts/battlefields/Temenos").glob("*.lua"))
    if len(battlefield_files) != 14:
        fail(f"expected 14 battlefields, found {len(battlefield_files)}")

    id_files = [ROOT / "scripts/zones/Apollyon/IDs.lua", ROOT / "scripts/zones/Temenos/IDs.lua"]
    ids_text = "\n".join(path.read_text(encoding="utf-8-sig") for path in id_files)
    battlefield_text = "\n".join(path.read_text(encoding="utf-8-sig") for path in battlefield_files)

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
    if missing := sorted(used_items - enum_names(ROOT / "scripts/enum/item.lua")):
        fail(f"battlefields reference missing item constants: {missing}")
    used_key_items = set(re.findall(r"xi\.ki\.([A-Z][A-Z0-9_]*)", battlefield_text))
    if missing := sorted(used_key_items - enum_names(ROOT / "scripts/enum/key_item.lua")):
        fail(f"battlefields reference missing key-item constants: {missing}")

    visible_sql = sorted(path.relative_to(ROOT).as_posix() for path in (ROOT / "modules/legacy_limbus").rglob("*.sql"))
    expected_sql = sorted(path.relative_to(ROOT).as_posix() for path, _, _ in DATASETS.values())
    expected_sql.append("modules/legacy_limbus/sql/activate/090_swap_profile.sql")
    if visible_sql != sorted(expected_sql):
        fail(f"unexpected dbtool-visible SQL files: {visible_sql}")

    lua_files = battlefield_files + id_files
    lua_files += sorted((ROOT / "scripts/zones/Apollyon/mobs").glob("*.lua"))
    lua_files += sorted((ROOT / "scripts/zones/Temenos/mobs").glob("*.lua"))
    lua_files += [ROOT / "scripts/globals/limbus.lua"]
    if luac := shutil.which("luac"):
        for path in lua_files:
            subprocess.run([luac, "-p", str(path)], cwd=ROOT, check=True)
    if lua := shutil.which("lua"):
        for smoke_test in (
            "module_activation_smoke.lua.test",
            "battlefield_constructor_smoke.lua.test",
            "entry_event_packet_smoke.lua.test",
            "lifecycle_packet_smoke.lua.test",
            "central_temenos_4th_floor_packet_smoke.lua.test",
            "se_apollyon_item_crate_packet_smoke.lua.test",
            "temenos_western_item_crate_packet_smoke.lua.test",
            "intermediate_item_crate_material_packet_smoke.lua.test",
            "proto_ultima_packet_smoke.lua.test",
            "final_crate_packet_smoke.lua.test",
        ):
            subprocess.run(
                [lua, str(ROOT / "modules/legacy_limbus/tests" / smoke_test)],
                cwd=ROOT,
                check=True,
            )

    print(
        "validated legacy Limbus: "
        f"{len(battlefield_files)} battlefields, {len(entity_ids)} entities, "
        f"{len(mob_names)} battlefield mob names, {len(visible_sql)} dbtool SQL files"
    )


if __name__ == "__main__":
    main()
