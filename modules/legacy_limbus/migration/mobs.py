"""Convert archived legacy Limbus mob data to deterministic native overlay YAML."""

import argparse
import csv
import hashlib
import json
from pathlib import Path
import re
import struct
import subprocess

import yaml


LEGACY_REFERENCE = "049c16702969b67b95bc062b262e77f0acd8e06c"
LEGACY_FAMILY_TABLE = "5539d8c8fb0bea7dfd84ef28a3e4b9df44599d71"
ZONES = {37: "temenos", 38: "apollyon"}
ELEMENTS = ("fire", "ice", "wind", "earth", "thunder", "water", "light", "dark")
STATUSES = ("paralyze", "bind", "silence", "slow", "poison", "light_sleep", "dark_sleep", "blind", "stun", "gravity")
STATS = ("str", "dex", "vit", "agi", "int", "mnd", "chr", "att", "def", "acc", "eva")
LOOK_TYPES = ("standard", "equipped", "door", "elevator", "ship", "misc", "automaton", "chocobo")
GEAR = ("head", "body", "hands", "legs", "feet", "main", "sub", "ranged")
TABLES = {
    "species": ("010_mob_species_system.sql.legacy", "mob_species_system", 23),
    "pools": ("020_mob_pools.sql.legacy", "mob_pools", 28),
    "groups": ("030_mob_groups.sql.legacy", "mob_groups", 11),
    "spawns": ("040_mob_spawn_points.sql.legacy", "mob_spawn_points", 13),
    "npcs": ("050_npc_list.sql.legacy", "npc_list", 19),
}
AVATARS = {10319: "shiva", 10320: "ramuh", 10321: "titan", 10322: "ifrit", 10323: "leviathan", 10324: "garuda", 10325: "fenrir"}
SPECIES_ANCHORS = {**AVATARS, 10358: "kindred", 10219: "sea_monk"}
SPECIES_RENAMES = {
    "avatar_carbuncle": "carbuncle", "slime_clot": "clot", "elemental_air": "air_elemental",
    "elemental_dark": "dark_elemental", "elemental_earth": "earth_elemental", "elemental_fire": "fire_elemental",
    "elemental_ice": "ice_elemental", "elemental_light": "light_elemental", "elemental_lightning": "thunder_elemental",
    "elemental_water": "water_elemental",
}
FAMILY_ANCHORS = {
    "bee": "yellow_bee", "doll_sightmagicaggro": "doll", "ghrah": "bird_ghrah",
    "greater_bird": "roc", "lizard": "hill_lizard", "wyvern_pet": "blue_wyvern",
    "sahagin": "blue_sahagin", "wyrm_cynoprosopi": "dark_wyrm",
}


class Dumper(yaml.SafeDumper):
    def ignore_aliases(self, data):
        return True

    def increase_indent(self, flow=False, indentless=False):
        return super().increase_indent(flow, False)


def sql_rows(text, table, width):
    statement = re.compile(rf"INSERT(?: IGNORE)? INTO `{re.escape(table)}` VALUES \((.*)\);(?:\s*--.*)?")
    results = []
    for number, raw in enumerate(text.splitlines(), 1):
        line = raw.strip()
        if not re.match(r"(?:INSERT|REPLACE)\b", line, re.IGNORECASE):
            continue
        match = statement.fullmatch(line)
        if match is None:
            raise ValueError(f"Unsupported INSERT in {table} at line {number}")
        try:
            row = next(csv.reader([match[1]], quotechar="'", escapechar="\\", strict=True, skipinitialspace=True))
        except csv.Error:
            raise ValueError(f"Invalid values in {table} at line {number}") from None
        if len(row) != width:
            raise ValueError(f"Unexpected columns in {table} at line {number}")
        results.append(row)
    if not results:
        raise ValueError(f"Archive table {table} contains no rows")
    return results


def index(rows, key):
    indexed = {}
    for row in rows:
        identifier = key(row)
        if identifier in indexed:
            raise ValueError(f"Duplicate source identity {identifier}")
        indexed[identifier] = row
    return indexed


def look(value):
    if not re.fullmatch(r"0x[0-9a-fA-F]{40}", value):
        raise ValueError("Mob model field is not a 20-byte SQL look")
    parts = struct.unpack("<10H", bytes.fromhex(value[2:]))
    kind, packed, *gear = parts
    if kind >= len(LOOK_TYPES):
        raise ValueError("Unsupported SQL look kind")
    fields = {"type": LOOK_TYPES[kind]}
    if kind in (1, 7):
        fields.update(race=packed >> 8, face=packed & 255)
        fields.update((name, model) for name, model in zip(GEAR, gear, strict=True) if model)
    elif not any(gear) and (kind in (0, 5, 6) or packed == 0):
        if kind in (0, 5, 6):
            fields["model"] = packed
    else:
        raise ValueError("SQL look has data outside its native representation")
    return fields


def merge_patch(previous, desired):
    """Construct a patch whose application replaces one complete record."""
    if not isinstance(desired, dict):
        return desired
    if not isinstance(previous, dict):
        previous = {}
    patch = {key: None for key in previous if key not in desired}
    for key, value in desired.items():
        if key not in previous or type(previous[key]) is not type(value) or previous[key] != value:
            patch[key] = merge_patch(previous.get(key), value)
    return patch


def git_blob(repo, revision, path):
    args = ["git", "--no-replace-objects", "--no-lazy-fetch", "-C", str(repo), "cat-file", "blob", f"{revision}:{path}"]
    result = subprocess.run(args, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, stdin=subprocess.DEVNULL, timeout=20)
    if result.returncode:
        raise ValueError(f"Missing pinned supplemental Git blob {revision}:{path}")
    return result.stdout


def digest(data):
    return hashlib.sha256(data).hexdigest()


def enums(repo, names):
    definitions = {}
    for name in names:
        values = yaml.safe_load((repo / "data/enums" / f"{name}.yaml").read_bytes())["values"]
        definitions[name] = {value: token for token, value in values.items() if isinstance(value, int)}
    return definitions


def enum(tables, family, value):
    try:
        return tables[family][int(value)]
    except KeyError:
        raise ValueError(f"Unknown {family} value {value}") from None


def flags(tables, family, value, warnings, identity):
    remaining = int(value)
    tokens = []
    for bit, name in sorted(tables[family].items()):
        if bit > 0 and bit & (bit - 1) == 0 and (remaining & bit):
            tokens.append(name)
            remaining &= ~bit
    if remaining:
        warnings.append(dict(reason="unsupported-historical-mask-bits", identity=identity, field=family, raw=int(value), unmapped=remaining))
    return tokens


def native_species(source):
    by_id = {}
    by_name = {}
    for ecosystem, item in source["ecosystems"].items():
        for family, group in item["families"].items():
            for name, species in group["species"].items():
                if name in by_name or species["id"] in by_id:
                    raise ValueError("Duplicate native species identity")
                by_id[species["id"]] = name
                by_name[name] = (ecosystem, family, species["id"])
    return by_id, by_name


def species_overlay(source, archive, historical, referenced, tables, warnings):
    by_id, by_name = native_species(source)
    overlay = {}
    bindings = []
    tokens = {}
    old_attributes = {}
    for identifier in sorted(referenced | archive.keys()):
        archived = identifier in archive
        row = archive[identifier] if archived else historical[identifier]
        historical_name = re.sub(r"[^a-z0-9]+", "_", row[1].lower()).strip("_")
        if historical_name == "biotechnological" and not archived:
            # The source uses one generic profile for Proto-Omega and Proto-Ultima.
            # Their separate native species and families are selected by pool below.
            anchor = "ultima"
        else:
            anchor = SPECIES_ANCHORS[identifier] if archived else SPECIES_RENAMES.get(historical_name, FAMILY_ANCHORS.get(historical_name, historical_name))
        if anchor not in by_name:
            raise ValueError(f"No name-based native species anchor for archived identity {identifier}")
        ecosystem, family, native_id = by_name[anchor]
        attributes = dict(speed=int(row[6]), element=enum(tables, "element", int(float(row[20]))),
                          stats={name: enum(tables, "stat_rank", value) for name, value in zip(STATS, row[9:20], strict=True)},
                          detects=flags(tables, "detects", row[21], warnings, identifier), charmable=bool(int(row[22])))
        old_attributes[identifier] = attributes
        technique = "historical-name"
        key = anchor
        bound_id = native_id
        if archived or historical_name in FAMILY_ANCHORS:
            technique = "archived-species" if archived else "historical-family-variant"
            bound_id = identifier if archived else 10000 + identifier
            key = "legacy_limbus_" + (anchor if archived else historical_name)
            if bound_id in by_id or key in by_name:
                raise ValueError(f"Archived species ID or symbol conflicts for ID {identifier}")
            by_id[bound_id] = key
            family_overlay = overlay.setdefault(ecosystem, {}).setdefault("families", {}).setdefault(family, {}).setdefault("species", {})
            family_overlay[key] = {"id": bound_id, "attributes": attributes}
        if historical_name == "biotechnological":
            technique = "pool-specific-biotechnological"
        tokens[identifier] = key
        bindings.append(dict(id=identifier, token=key, boundId=bound_id, historicalName=historical_name, matchMethod=technique,
                             nativeAnchorId=native_id, historicalFamilyId=int(row[2]), historicalEcosystemId=int(row[4]),
                             currentFamily=family, currentEcosystem=ecosystem, archivedHpPercent=int(row[7]), archivedMpPercent=int(row[8])))
    return tokens, old_attributes, {"ecosystems": overlay}, bindings


def resistances(row):
    values = [int(v) for v in row[2:]]
    # The authored 31-column schema predates the stun and gravity rank columns.
    values.extend((0, 0))
    return {
        "dmg_physical": dict(zip(("slashing", "piercing", "h2h", "blunt"), values[:4], strict=True)),
        "dmg_magic": dict(zip(("all", *ELEMENTS), values[4:13], strict=True)),
        "rank_element": dict(zip(ELEMENTS, values[13:21], strict=True)),
        "rank_status": dict(zip(STATUSES, values[21:31], strict=True)),
    }


def pool_fields(row, tables, species, old_attributes, mapping, resist, warnings):
    pool = int(row[0])
    render = {"look": look(row[4]), "entity_flags": int(row[18]), "name_prefix": int(row[16]),
              "name_vis": int(row[22]), "animation_sub": int(row[19])}
    for key, cell in (("model_size", row[26]), ("hitbox", row[27])):
        if cell != "NULL":
            render[key] = int(cell)
    if int(row[17]):
        warnings.append(dict(reason="legacy-pool-flag-unused-by-sql-loader", identity=pool, field="flag", raw=int(row[17])))
    species_id = int(row[3])
    attributes = {
        **old_attributes[species_id],
        "render": render,
        "jobs": [enum(tables, "job", row[5]), enum(tables, "job", row[6])],
        "combat": dict(skill=enum(tables, "skill_type", row[7]), delay=int(row[8]), dmg_mult=int(row[9])),
        "behaviors": dict(flags=flags(tables, "behavior", row[10], warnings, pool), aggressive=bool(int(row[11])),
                          true_detection=bool(int(row[12])), links=bool(int(row[13]))),
        "resists": {**resist, "immune_status": flags(tables, "immunity", row[15], warnings, pool)},
    }
    species_name = species[species_id]
    if species_id == 54:
        if row[1] not in ("Proto-Omega", "Proto-Ultima"):
            raise ValueError(f"Cannot disambiguate biotechnological pool {pool}")
        species_name = row[1].split("-")[1].lower()
    fields = dict(id=pool, display_name=row[2], species=species_name,
                  type=flags(tables, "mob_type", row[14], warnings, pool),
                  roam=flags(tables, "roam_flag", row[23], warnings, pool), attributes=attributes)
    for column, family, key in [(21, "mob_spell_lists", "spell_list"), (24, "mob_skill_lists", "skill_list")]:
        if int(row[column]):
            token = mapping[family].get(row[column])
            if not isinstance(token, str) or not token:
                raise ValueError(f"Pool {pool} has no native mapping for {family} ID {row[column]}")
            fields[key] = token
    return fields


def build(repo: Path, module: Path, loot: dict[int, dict], mapping: dict) -> tuple[dict, dict]:
    rows = {}
    hashes = {}
    for name, (filename, table, width) in TABLES.items():
        blob = (module / "sql/activate" / filename).read_bytes()
        hashes[filename] = digest(blob)
        rows[name] = sql_rows(blob.decode("utf-8"), "legacy_limbus_stage_" + table, width)

    def first(row):
        return int(row[0])

    archived_species = index(rows["species"], first)
    pools = index(rows["pools"], first)
    groups = index(rows["groups"], lambda row: (int(row[2]), int(row[0])))
    spawn_rows = index(rows["spawns"], first)
    npc_ids = set(index(rows["npcs"], first))
    if spawn_rows.keys() & npc_ids:
        raise ValueError("Archived mob and NPC identity sets overlap")
    tables = enums(repo, ("job", "skill_type", "mob_type", "roam_flag", "immunity", "behavior", "spawn_type", "element", "stat_rank", "detects", "allegiance"))
    warnings = []
    ecosystem_doc = yaml.safe_load((repo / "data/ecosystems.yaml").read_bytes())
    historical_path = "sql/mob_family_system.sql"
    historical_blob = git_blob(repo, LEGACY_FAMILY_TABLE, historical_path)
    legacy_species = index(sql_rows(historical_blob.decode("utf-8"), "mob_family_system", 23), first)
    species, old_attributes, overlay, species_bindings = species_overlay(
        ecosystem_doc, archived_species, legacy_species, {int(row[3]) for row in pools.values()}, tables, warnings)

    resist_path = "sql/mob_resistances.sql"
    resist_blob = git_blob(repo, LEGACY_REFERENCE, resist_path)
    resistance_rows = index(sql_rows(resist_blob.decode("utf-8"), "mob_resistances", 31), first)

    pool_fields_by_id = {}
    for pool, row in sorted(pools.items()):
        resist_id = int(row[25])
        if resist_id not in resistance_rows:
            raise ValueError(f"Resistance profile {resist_id} is absent from the authored SQL source")
        pool_fields_by_id[pool] = pool_fields(row, tables, species, old_attributes, mapping, resistances(resistance_rows[resist_id]), warnings)

    zones = {zone: {"templates": {}, "spawns": {}} for zone in ZONES.values()}
    group_templates = {}
    for (zone_id, group_id), row in sorted(groups.items()):
        zone = ZONES[zone_id]
        pool_id, drop_id = int(row[1]), int(row[6])
        key = f"Legacy_Limbus_{pool_id}_{group_id}"
        group_templates[zone_id, group_id] = key
        base = pool_fields_by_id[pool_id]
        attributes = {**base["attributes"], "spawn": dict(respawn=int(row[4]), type=flags(tables, "spawn_type", row[5], warnings, group_id)),
                      "stats": {**base["attributes"]["stats"], "hp": int(row[7]), "mp": int(row[8])}}
        fields = {**base, "attributes": attributes, "allegiance": enum(tables, "allegiance", row[9])}
        if row[10] != "NULL":
            fields["content"] = row[10]
        if drop_id and (drop_id not in loot or not isinstance(loot[drop_id], dict)):
            raise ValueError(f"Group {zone_id}/{group_id} has no native mapping for drop list {drop_id}")
        if drop_id and loot[drop_id]:
            fields["loot"] = loot[drop_id]
        zones[zone]["templates"][key] = fields

    desired = {zone: {} for zone in ZONES.values()}
    excluded_zero_positions = {zone: [] for zone in ZONES.values()}
    for identifier, row in sorted(spawn_rows.items()):
        zone_id = (identifier >> 12) & 4095
        if int(row[1]):
            raise ValueError(f"Spawn {identifier} needs lottery slot conversion")
        group = int(row[4])
        if (zone_id, group) not in group_templates:
            raise ValueError(f"Spawn {identifier} has no archived group {zone_id}/{group}")
        xyz = [float(value) for value in row[7:10]]
        record = dict(template=group_templates[zone_id, group], script=row[2], level=[int(row[5]), int(row[6])])
        if all(value == 0 for value in xyz):
            excluded_zero_positions[ZONES[zone_id]].append(identifier)
        else:
            record["at"] = [*xyz, int(row[10])]
        if row[11:13] != ["NULL", "NULL"]:
            if "NULL" in row[11:13]:
                raise ValueError(f"Spawn {identifier} has a partial spawn window")
            record["attributes"] = {"spawn": {"window": dict(start=int(row[11]), end=int(row[12]))}}
        desired[ZONES[zone_id]][identifier] = record

    zone_report = {}
    for zone, result in zones.items():
        base = yaml.safe_load((repo / "data/zones" / zone / "mobs.yaml").read_bytes())
        base_ids = base["spawns"]
        if set(base.get("templates", {})) & result["templates"].keys():
            raise ValueError(f"Legacy template symbols collide in native zone {zone}")
        removed = sorted(npc_ids & base_ids.keys())
        zeros = excluded_zero_positions[zone]
        if base.get("slots"):
            raise ValueError(f"Zone {zone} has native lottery slots that need an explicit migration review")
        result["spawns"] = {identifier: merge_patch(base_ids.get(identifier), record) for identifier, record in desired[zone].items()}
        for identifier in removed:
            result["spawns"][identifier] = None
        result["spawns"] = dict(sorted(result["spawns"].items()))
        zone_report[zone] = dict(templates=len(result["templates"]), archiveSpawns=len(desired[zone]),
                                 placedSpawns=len(desired[zone]) - len(zeros),
                                 replacedSpawns=len(desired[zone].keys() & base_ids.keys()),
                                 removedMobsForArchivedNpcs=removed,
                                 reservedUnplacedSpawns=zeros,
                                 untouchedNativeSpawns=len(base_ids.keys() - desired[zone].keys() - npc_ids - set(zeros)))

    report = dict(archiveSha256=hashes,
                  counts={key: len(table) for key, table in rows.items()},
                  speciesBindings=species_bindings, ecosystemsOverlay=overlay,
                  historicalSpeciesSource=dict(revision=LEGACY_FAMILY_TABLE, path=historical_path, sha256=digest(historical_blob)),
                  resistanceSource=dict(revision=LEGACY_REFERENCE, path=resist_path, sha256=digest(resist_blob),
                                        unavailableLegacyRankColumns=["stun", "gravity"], absentRankDefault=0),
                  zeroPositionRule="The prior zone SQL loader omitted zero placements but the ID lookup still registered them. Native unplaced records retain those ID reservations without loading actors.",
                  poolsWithoutArchivedGroups=sorted(pools.keys() - {int(row[1]) for row in groups.values()}),
                  groupsWithoutArchivedSpawns=[list(key) for key in sorted(groups.keys() - {((i >> 12) & 4095, int(r[4])) for i, r in spawn_rows.items()})],
                  zones=zone_report, warnings=warnings)
    return zones, report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", type=Path, required=True)
    parser.add_argument("--module", type=Path, required=True)
    parser.add_argument("--loot", type=Path, required=True, help="JSON object keyed by archived drop list ID")
    parser.add_argument("--lists", type=Path, required=True, help="Native list mappings keyed by archived IDs")
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    loot = {int(key): value for key, value in json.loads(args.loot.read_bytes()).items()}
    zones, report = build(args.repo, args.module, loot, json.loads(args.lists.read_bytes()))
    write_output(args.output, zones, report)


def write_output(output: Path, zones: dict, report: dict) -> None:
    output.mkdir(parents=True, exist_ok=False)
    for zone, document in zones.items():
        write_yaml(output / "data/zones" / zone / "mobs.yaml", document)
    write_yaml(output / "data/ecosystems.yaml", report["ecosystemsOverlay"])
    with (output / "report.json").open("x", encoding="utf-8", newline="\n") as stream:
        json.dump(report, stream, sort_keys=True, indent=2)
        stream.write("\n")


def write_yaml(path, document):
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("x", encoding="utf-8", newline="\n") as stream:
        yaml.dump(document, stream, Dumper=Dumper, sort_keys=False, allow_unicode=False)


if __name__ == "__main__":
    main()
