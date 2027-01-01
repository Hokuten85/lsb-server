#!/usr/bin/env python3
"""Build the optional legacy Limbus list data from archived inputs, offline.

Run with --repo <LSB root> --module <legacy_limbus> --out <staging directory>.
Only data/ contains module additions. timing-preview/ changes shared ready times
and must stay outside the active module unless independently approved.
Use the project's tools/requirements.txt. No SQL is executed.
"""

from __future__ import annotations

import argparse
import csv
import hashlib
import json
import re
from collections import defaultdict
from pathlib import Path

import yaml
from jsonschema import Draft202012Validator


PIN = "b1f50aa4aef1ed51a43d362a86528c9e5b57381e"
PROFILES_SHA = "f6bc3b3487e18d1af1392bf9a351fb2e5b7ef6fca7d8eeac0cf8b00302f96f41"
ARCHIVES = {
    "014_mob_spell_lists": "6a99cbf8884b316ada54203fe8f80a26f68bbbc9db5cf58f8bd1d1f7334d0f33",
    "015_mob_skill_lists": "46fc30bf9d7661b42884bd60888b806ed8910017e7775789e6b0c8c5b12133cf",
    "016_mob_skills": "89b1f714982bab2a22803333f88e0ce065e7e606f9c3b1668d904e454cdd3b05",
}
SPELL_LISTS = "mob_spell_lists"
SKILL_LISTS = "mob_skill_lists"
SKILLS = "mob_skills"
TABLES = (SKILLS, SKILL_LISTS, SPELL_LISTS)


def require(condition, message):
    if not condition:
        raise ValueError(message)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def read(path):
    return path.read_text(encoding="utf-8").encode("utf-8")


class StrictLoader(getattr(yaml, "CSafeLoader", yaml.SafeLoader)):
    def construct_mapping(self, node, deep=False):
        result = super().construct_mapping(node, deep)
        require(len(result) == len(node.value), f"Duplicate YAML key near line {node.start_mark.line + 1}")
        return result


class IndentedDumper(yaml.SafeDumper):
    def increase_indent(self, flow=False, indentless=False):
        return super().increase_indent(flow, False)


def render(doc):
    return yaml.dump(doc, Dumper=IndentedDumper, sort_keys=False, width=120).encode("utf-8")


def json_bytes(obj):
    return (json.dumps(obj, sort_keys=True, indent=2) + "\n").encode("utf-8")


def inverted(rows):
    names = {}
    for name, row in rows.items():
        value = row["id"]
        require(type(value) is int and 0 < value <= 65535, f"Out-of-range ID for {name}")
        require(value not in names, f"Duplicate ID {value} for {name} and {names.get(value)}")
        names[value] = name
    return names


def parse_archive(module, name):
    # These hashes bind the reviewed statement shapes, including SQL used only
    # for cleanup and rollback. Unexpected edits require a new parser review.
    raw = read(module / "sql" / "activate" / (name + ".sql.legacy"))
    require(sha(raw) == ARCHIVES[name], f"Unreviewed archive contents: {name}")
    lines = [s.split("--", 1)[0].strip() for s in raw.decode().splitlines()]
    text = " ".join(s for s in lines if s).replace(chr(96), "")
    require(text.endswith(";"), f"Truncated archive: {name}")
    return [s.strip() for s in text.split(";")[:-1]]


def compile_spells(statements, profiles, tokens):
    originals = {int(i): {s: (lo, hi) for s, lo, hi in rows} for i, rows in profiles.items()}
    lists = {}
    labels = {}
    edited = set()
    clones = {}
    for line in statements:
        if line == "DELETE FROM mob_spell_lists WHERE spell_list_id BETWEEN 4920 AND 4939":
            continue
        match = re.fullmatch(
            r"INSERT INTO mob_spell_lists SELECT '([\w-]+)',(\d+),spell_id,min_level,max_level "
            r"FROM mob_spell_lists WHERE spell_list_id=(\d+)", line
        )
        if match:
            label, dest, src = match.groups()
            dest, src = int(dest), int(src)
            require(dest not in lists and src in originals, "Invalid spell profile clone")
            labels[dest] = label
            clones[dest] = src
            lists[dest] = originals[src].copy()
            continue
        match = re.fullmatch(
            r"UPDATE mob_spell_lists SET max_level=255 WHERE spell_list_id=(\d+) AND spell_id IN \(([\d,]+)\)",
            line,
        )
        if match:
            dest = int(match[1])
            for spell in map(int, match[2].split(",")):
                require(spell in lists[dest], f"Missing inherited spell {spell} in {dest}")
                lists[dest][spell] = (lists[dest][spell][0], 255)
            continue
        match = re.fullmatch(
            r"INSERT INTO mob_spell_lists VALUES \('([\w-]+)',(\d+),(\d+),0,255\)"
            r"( ON DUPLICATE KEY UPDATE min_level=0,max_level=255)?", line
        )
        require(match, "Unrecognized spell statement")
        label, dest, spell, upsert = match.groups()
        dest, spell = int(dest), int(spell)
        require(labels.setdefault(dest, label) == label, "Mismatched spell profile labels")
        current = lists.setdefault(dest, {})
        require((dest, spell) not in edited and (upsert or spell not in current), "Duplicate spell insert")
        edited.add((dest, spell))
        current[spell] = (0, 255)

    require(set(lists) == set(range(4920, 4940)) and len(clones) == 19, "Incomplete spell profiles")
    # The other shared profiles vanished from the global table in the move to
    # inline spells. Keep their original IDs for existing Lua consumers.
    for src in (30, 32, 103, 126):
        lists[src] = originals[src]
        labels[src] = f"legacy_limbus_spell_list_{src}"
    output = {}
    for dest in sorted(lists):
        spells = {}
        for spell, (low, high) in sorted(lists[dest].items()):
            require(spell in tokens and 0 <= low <= high <= 255, f"Invalid spell row {dest}/{spell}")
            spells[tokens[spell]] = {"min_level": low, "max_level": high}
        key = labels[dest].lower().replace("-", "_")
        require(key not in output and spells, "Duplicate or empty spell profile")
        output[key] = {"id": dest, "spells": spells if any(lists[dest][s] != (0, 255) for s in lists[dest]) else list(spells)}
    return output, clones


def compile_skills(statements, core, locks):
    ids = inverted(core)
    skills, timing, animation = {}, {}, {}
    reserved = set()
    for line in statements:
        if line.startswith(("DELETE FROM mob_skills ", "CREATE TABLE IF NOT EXISTS ")):
            continue
        if line.startswith("INSERT IGNORE INTO legacy_limbus_backup_mob_skill_timing "):
            reserved = set(map(int, line.rsplit("(", 1)[1][:-1].split(",")))
            continue
        match = re.fullmatch(r"UPDATE mob_skills SET mob_prepare_time=(\d+) WHERE mob_skill_id IN \(([\d, ]+)\)", line)
        if match:
            for i in map(int, match[2].split(",")):
                require(i in ids and i not in timing, f"Missing or repeated timing target {i}")
                timing[i] = int(match[1])
            continue
        match = re.fullmatch(r"INSERT INTO mob_skills VALUES \(([^()]*)\)", line)
        require(match, "Unrecognized skill statement")
        fields = next(csv.reader([match[1]], quotechar="'"))
        i, anim = map(int, fields[:2])
        script = fields[2]
        require(fields[3:6] == ["0", "0.0", "7.0"] and fields[10:] == ["0"] * 5, "Unexpected skill shape")
        require(i not in ids and i in (564, 1893), f"Skill ID conflict: {i}")
        key = "legacy_limbus_condemnation_564" if i == 564 else script
        row = {"id": i, "animation": anim, "ready_time": int(fields[7]), "range": 7}
        if key != script:
            row["name"] = script
        row["target"] = [{"4": "enemy", "1": "self"}[fields[8]]]
        if fields[9] != "0":
            row["flags"] = [{"2": "astral_flow"}[fields[9]]]
        skills[key] = row
        animation[str(i)] = {"animation": anim, "archived_ms": int(fields[6]), "native_ms": locks.get(anim)}
    require(len(skills) == 2 and len(timing) == 26 and reserved == set(timing), "Skill coverage drift")
    # Apply to a private copy, never to the default dataset or generated module.
    preview = {ids[i]: dict(core[ids[i]], ready_time=timing[i]) for i in sorted(timing)}
    return skills, preview, animation


def compile_lists(statements, profiles, core, tokens):
    ids = inverted(core)
    labels = {}
    additions = defaultdict(list)
    for line in statements:
        if line.startswith("DELETE FROM mob_skill_lists "):
            continue
        match = re.fullmatch(r"INSERT INTO mob_skill_lists VALUES \('([\w-]+)',(\d+),(\d+)\)", line)
        require(match, "Unrecognized skill list statement")
        label, i, skill = match.groups()
        i, skill = int(i), int(skill)
        require(labels.setdefault(i, label) == label, "Skill list label drift")
        additions[i].append(skill)
    profiles = {int(i): list(members) for i, members in profiles.items()}
    require(profiles.get(334) == [605, 606, 607, 608, 609, 1066], "Unexpected legacy Orc skill list 334")
    require(set(additions) == {34, 65010, 65011, 65012, 65013, 65015, 65017}, "List coverage drift")
    for i, members in additions.items():
        if i == 34:
            profiles[i] = [v for v in profiles[i] if v not in members] + members
        else:
            require(i not in profiles, "Unexpected shared list update")
            profiles[i] = members

    # Map tables allocate inline skill lists above the highest named uint16 ID.
    # Placing 65017 in the table would leave only 517 dynamic slots.
    isolated = (25, 34, 188, 65010, 65011, 65012, 65013, 65015, 65017)
    remap = {n: 2126 + index for index, n in enumerate(isolated)}
    result = {}
    for i, members in sorted(profiles.items(), key=lambda x: remap.get(x[0], x[0])):
        skills = [tokens[n] for n in members]
        require(len(set(skills)) == len(skills), f"Duplicate member in skill list {i}")
        if i in ids and i not in remap:
            require(core[ids[i]].get("skills", []) == skills, f"Shared skill list {i} has changed")
            continue
        if i in (25, 34, 188):
            key = "legacy_limbus_" + ids[i]
        elif i in labels:
            key = labels[i].replace("-", "_").lower()
        else:
            key = f"legacy_limbus_skill_list_{i}"
        require(key not in result, f"Repeated module list token {key}")
        result[key] = {"id": remap.get(i, i), "skills": skills}
    return result, remap


def check_collisions(repo, module, table, core, additions):
    # Codegen sees every top-level module even if none are enabled at runtime.
    names = set(core)
    reserved = set(inverted(core))
    for path in sorted((repo / "modules").glob(f"*/data/{table}.yaml")):
        if path.parents[1].name == module.name:
            continue
        rows = yaml.load(read(path), Loader=StrictLoader)[table]
        for key, row in rows.items():
            names.add(key)
            if isinstance(row, dict) and "id" in row:
                reserved.add(row["id"])
    normalize = lambda key: key.replace("_", "").lower()
    symbols = {normalize(k) for k in names}
    for key, row in additions.items():
        require(normalize(key) not in symbols, f"Conflicting {table} token {key}")
        require(row["id"] not in reserved, f"Conflicting {table} ID {row['id']}")
        symbols.add(normalize(key))
        reserved.add(row["id"])


def validate(schema, table, rows, new_skills):
    # The checked-in schema predates the module enum. Extend just this enum
    # in memory with names verified against the new mob_skills table.
    extended = []
    if table == SKILL_LISTS:
        items = schema["properties"][table]["additionalProperties"]["properties"]["skills"]["anyOf"][0]["items"]
        require(items["title"] == "MobSkill", "Unexpected skill schema")
        extended = sorted(new_skills.keys() - set(items["enum"]))
        items["enum"].extend(extended)
    document = {table: rows}
    require(yaml.load(render(document), Loader=StrictLoader) == document, "YAML round trip failed")
    Draft202012Validator(schema).validate(document)
    return extended


def build(repo: Path, module: Path) -> tuple[dict, dict, dict]:
    """Return optional native dataset documents, historical ID mapping and review report."""
    data = repo / "data"
    profile_bytes = read(Path(__file__).with_name("legacy_profiles.json"))
    require(sha(profile_bytes) == PROFILES_SHA, "Changed archived profile input")
    historical = json.loads(profile_bytes)
    require(historical["source"] == PIN, "Unexpected archive revision")
    sources = {}
    core = {}
    for table in (*TABLES, "spells", "animation_locks"):
        raw = read(data / (table + ".yaml"))
        sources[table] = sha(raw)
        core[table] = yaml.load(raw, Loader=StrictLoader)[table]

    spells, lists, skills = [parse_archive(module, name) for name in ARCHIVES]
    added = {}
    added[SKILLS], timing, locks = compile_skills(skills, core[SKILLS], core["animation_locks"]["mob_skill"])
    spell_ids = inverted(core["spells"])
    added[SPELL_LISTS], clones = compile_spells(spells, historical[SPELL_LISTS], spell_ids)
    skill_ids = inverted(core[SKILLS] | added[SKILLS])
    added[SKILL_LISTS], remap = compile_lists(lists, historical[SKILL_LISTS], core[SKILL_LISTS], skill_ids)

    mapping, extended, hashes = {}, {}, {}
    for table in TABLES:
        check_collisions(repo, module, table, core[table], added[table])
        merged = core[table] | added[table]
        final_ids = inverted(merged)
        mapping[table] = {str(i): name for i, name in final_ids.items()}
        if table == SKILL_LISTS:
            for old, new in remap.items():
                mapping[table][str(old)] = final_ids[new]
                del mapping[table][str(new)]
        raw = read(data / "schemas" / (table + ".schema.json"))
        hashes[table] = sha(raw)
        extended[table] = validate(json.loads(raw), table, added[table], added[SKILLS])
        if table == SKILLS:
            validate(json.loads(raw), table, timing, added[SKILLS])

    report = {
        "source_revision": PIN, "archive_sha256": ARCHIVES, "profiles_sha256": PROFILES_SHA,
        "core_sha256": sources, "schemas_sha256": hashes,
        "in_memory_schema_enum_additions": extended,
        "counts": {k: len(added[k]) for k in TABLES},
        "spell_members": sum(len(r["spells"]) for r in added[SPELL_LISTS].values()),
        "skill_members": sum(len(r["skills"]) for r in added[SKILL_LISTS].values()),
        "spell_clones": {str(i): n for i, n in clones.items()},
        "skill_list_native_ids": {str(i): n for i, n in remap.items()},
        "empty_lists_in_archive": sorted(int(k) for k, v in historical[SKILL_LISTS].items() if not v),
        "animation_lock_comparison": locks,
        "timing_overrides": {k: {"base": core[SKILLS][k].get("ready_time", 1500), "preview": v["ready_time"]} for k, v in timing.items()},
        "review": [
            "Generate native enums and schemas with the module present before validating the full projection.",
            "List 34 uses a private Carbuncle copy. Private 25 and 188 keep the original skill order.",
            "Skill list 334 preserves WarlordRojgnojOrc membership before later SQL reused the ID for Fly_NM.",
            "Elemental list IDs 99 through 106 have no active member rows in the archived SQL.",
            "Original spell list 2 is DEFAULT_NO_BUFF. Preserve that exact starting membership for the named BLM clone.",
            "Archive skill 1893 uses flag 2, which both pins call astral_flow. No reinterpretation was applied.",
            "Native animation locks are shared by animation ID and unchanged. Archived durations differ.",
            "Shared ready-time overrides are offline only. They affect all uses of each skill if enabled.",
        ],
    }
    datasets = {table: {table: added[table]} for table in TABLES}
    datasets["timing-preview"] = {SKILLS: timing}
    return datasets, mapping, report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for arg in ("repo", "module", "out"):
        parser.add_argument("--" + arg, type=Path, required=True)
    args = parser.parse_args()
    out = args.out.resolve()
    require(not out.is_relative_to(args.repo.resolve()) and not out.is_relative_to(args.module.resolve()),
            "Write to a staging directory outside the source and module trees")
    datasets, mapping, report = build(args.repo, args.module)
    files = {f"data/{k}.yaml": render(datasets[k]) for k in TABLES}
    files["timing-preview/mob_skills.yaml"] = render(datasets["timing-preview"])
    files["mapping.json"] = json_bytes(mapping)
    report["sha256"] = {name: sha(raw) for name, raw in files.items()}
    files["report.json"] = json_bytes(report)
    for name, raw in files.items():
        path = out / name
        require(path.resolve().is_relative_to(out), "Output escapes staging directory")
        require(not path.exists() or path.read_bytes() == raw, f"Refusing to overwrite changed output {name}")
    for name, raw in files.items():
        path = out / name
        path.parent.mkdir(parents=True, exist_ok=True)
        if not path.exists():
            with path.open("xb") as stream:
                stream.write(raw)
    print(json.dumps(report["counts"], sort_keys=True))


if __name__ == "__main__":
    main()
