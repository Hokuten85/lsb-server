"""Regenerate or compare the archived Limbus profile. Never selects a module."""

import argparse
from collections import Counter
from pathlib import Path
from tempfile import TemporaryDirectory

import yaml

import drops
import lists
import mobs
import npc


MODULE = Path(__file__).resolve().parents[1]
ROOT = MODULE.parents[1]


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def apply(base, patch):
    """RFC 7396. In particular, deleting a field differs from omitting it."""
    if not isinstance(patch, dict):
        return patch
    result = dict(base) if isinstance(base, dict) else {}
    for key, value in patch.items():
        if value is None:
            result.pop(key, None)
        else:
            result[key] = apply(result.get(key), value)
    return result


def load(path):
    return yaml.load(path.read_bytes(), Loader=lists.StrictLoader)


def npc_patch(zone, current, archived):
    """A client door identity must have exactly one owner in a selected profile."""
    def index(entities, selected=None):
        result = {}
        for entity, row in entities.items():
            door = row.get("render", {}).get("door_id")
            if door is None or (selected is not None and door not in selected):
                continue
            require(door not in result, "duplicate client door")
            result[door] = entity
        return result

    require(not (current.keys() & archived.keys()), "unexpected NPC slot collision")
    legacy = index(archived)
    existing = index(current, legacy)
    replacements = existing.keys() & legacy.keys()
    require(len(replacements) == {"temenos": 45, "apollyon": 13}[zone], "door identity drift")
    patch = dict(archived)
    for door in sorted(replacements):
        before = current[existing[door]]
        after = archived[legacy[door]]
        require(before["script"] == after["script"], "door script changed")
        x, y, z = before["at"][:3]
        ax, ay, az = after["at"][:3]
        # Eleven Apollyon doors moved half a unit vertically in the current data.
        offsets = {0} if zone == "temenos" else {0, 0.5}
        require((x, z) == (ax, az) and ay - y in offsets, "door moved beyond reviewed positions")
        patch[existing[door]] = None
    owners = index(apply(current, patch), legacy)
    require(owners == legacy, "door owner mismatch")
    return {"npcs": patch}


def verify_slots(zone, patch, entities):
    base = ROOT / "data/zones" / zone
    current = load(base / "mobs.yaml")
    current_npcs = load(base / "npcs.yaml")["npcs"]
    actors = apply(current, patch)
    removed = {key for key, value in patch["spawns"].items() if value is None}
    # The SQL loader at 38d04f84e3 excluded all six unplaced Apollyon rows.
    unplaced = {16933001, 16933002, 16933015, 16933016, 16933029, 16933030} if zone == "apollyon" else set()
    require(removed == entities.keys(), "incomplete cross-kind removal")
    require(removed <= current["spawns"].keys(), "unexpected new NPC slot")
    require(not (current_npcs.keys() & entities.keys()), "unexpected NPC replacement")
    require(not (actors["spawns"].keys() & (current_npcs.keys() | removed)), "overlapping actor IDs")
    for identity, delta in patch["spawns"].items():
        if delta is None:
            continue
        spawn = actors["spawns"][identity]
        require(("at" in spawn) == (identity not in unplaced), "unplaced reservation drift")
        require(not ({"path", "region", "circuit"} & spawn.keys()), "ambiguous placement")
        require(spawn["template"] in patch["templates"], "missing historical template")
    for key in current["spawns"].keys() - patch["spawns"].keys():
        require(actors["spawns"][key] == current["spawns"][key], "unrelated slot changed")
    return npc_patch(zone, current_npcs, entities)


def build():
    tables, mapping, lists_report = lists.build(ROOT, MODULE)
    loot = drops.build(ROOT, MODULE)
    zones, report = mobs.build(ROOT, MODULE, loot, mapping)
    npc_zones, npc_report = npc.build(ROOT, MODULE)
    files = {f"data/{key}.yaml": tables[key] for key in lists.TABLES}
    files["reference/mob_skills.yaml"] = tables["timing-preview"]
    files["data/ecosystems.yaml"] = report["ecosystemsOverlay"]
    overlaps = {}
    for zone, patch in zones.items():
        npcs = npc_zones[zone]
        resolved = verify_slots(zone, patch, npcs["npcs"])
        overlaps[zone] = len(resolved["npcs"]) - len(npcs["npcs"])
        files[f"data/zones/{zone}/mobs.yaml"] = patch
        files[f"data/zones/{zone}/npcs.yaml"] = resolved
    counts = {
        "templates": sum(len(p["templates"]) for p in zones.values()),
        "spawns": sum(sum(row is not None for row in p["spawns"].values()) for p in zones.values()),
        "npcs": npc_report["rows_verified"],
        "loot_rolls": sum(len(row.get("drops", [])) for row in loot.values()),
    }
    require(counts == dict(templates=217, spawns=537, npcs=193, loot_rolls=49), "profile census changed")
    print("Native archive", counts, lists_report["counts"])
    print("Review before activation", dict(reassigned_client_doors=overlaps,
                                           warnings=dict(Counter(w["reason"] for w in report["warnings"])),
                                           pools_without_group=report["poolsWithoutArchivedGroups"]))
    return files


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, help="Stage a new external tree instead of comparing tracked YAML.")
    args = parser.parse_args()
    files = build()
    if args.output is None:
        existing = {p.relative_to(MODULE).as_posix() for section in ("data", "reference")
                    for p in (MODULE / section).rglob("*.yaml")}
        require(existing == files.keys(), "unexpected module file set")
        for path, doc in files.items():
            require(load(MODULE / path) == doc, f"stale profile file {path}")
        print("All archived records match the checked-in profile.")
        return
    output = args.output.resolve()
    require(not output.exists() and not output.is_relative_to(ROOT), "choose a new external directory")
    output.parent.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(dir=output.parent) as temp:
        staging = Path(temp) / "profile"
        for path, doc in files.items():
            mobs.write_yaml(staging / path, doc)
            require(load(staging / path) == doc, f"serialization drift in {path}")
        staging.rename(output)


if __name__ == "__main__":
    main()
