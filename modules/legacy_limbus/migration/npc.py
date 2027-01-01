#!/usr/bin/env python3
"""Project archived Limbus NPCs into two standalone native YAML candidates.

Python 3.11+, PyYAML. Input is text only. Never executes SQL, edits modules,
loads a client, starts a server, or overlays current zone files.
"""

from __future__ import annotations

import argparse
from collections import Counter
from hashlib import sha256
import json
from pathlib import Path
import re
from tempfile import TemporaryDirectory

import yaml


ZONES = {37: "temenos", 38: "apollyon"}
COUNTS = {37: 95, 38: 98}
SOURCE = "050_npc_list.sql.legacy"
SPAWNS = "040_mob_spawn_points.sql.legacy"
ANIMATIONS = {0: "none", 8: "open_door", 9: "close_door"}
STATUSES = {0: "normal", 2: "disappear", 6: "cutscene_only"}
# Only accept the literal, single-row fixture grammar. Unknown record shapes
# must be reviewed before another conversion is attempted.
NPC = re.compile(
    r"(?P<id>\d+),'(?P<script>[a-zA-Z0-9_]+)','(?P<display>[^'\\]*)',(?P<rot>\d+),"
    r"(?P<x>-?\d+\.\d{3}),(?P<y>-?\d+\.\d{3}),(?P<z>-?\d+\.\d{3}),"
    r"(?P<moving>\d+),(?P<speed>\d+),(?P<anim_speed>\d+),(?P<animation>\d+),"
    r"(?P<sub>\d+),(?P<vis>\d+),(?P<status>\d+),(?P<flags>\d+),"
    r"0x(?P<look>[0-9a-fA-F]{40}),(?P<prefix>\d+),'(?P<content>COP|SOA)',(?P<scan>[01])",
    re.ASCII,
)


def require(valid, message: str) -> None:
    if not valid:
        raise ValueError(message)


def records(raw: bytes, table: str):
    quoted = f"`legacy_limbus_stage_{table}`"
    header = [
        f"CREATE TABLE IF NOT EXISTS {quoted} LIKE `{table}`;",
        f"TRUNCATE TABLE {quoted};",
    ]
    prefix = f"INSERT INTO {quoted} VALUES ("
    for line in raw.decode("utf-8-sig").splitlines():
        line = line.strip()
        if not line or line.startswith("--"):
            continue
        if header:
            require(line == header.pop(0), "unexpected archived staging header")
            continue
        line = re.sub(r"(?<=\);)\s+-- .*", "", line)
        require(line.startswith(prefix) and line.endswith(");"), "unsupported archive statement")
        yield line[len(prefix):-2]
    require(not header, "incomplete archive header")


def convert(source: str) -> tuple[int, dict]:
    match = NPC.fullmatch(source)
    require(match, "expected one supported 19-column NPC row")
    row = match.groupdict()
    for key, bits in (("id", 32), ("rot", 8), ("moving", 16), ("speed", 8), ("anim_speed", 8),
                      ("sub", 8), ("vis", 8), ("flags", 32), ("prefix", 8)):
        require(int(row[key]) < 1 << bits, "NPC value exceeds native field width")
    identity = int(row["id"])
    require(identity >> 24 == 1 and (identity >> 12) & 0xFFF in ZONES, "unexpected NPC zone")
    require(int(row["animation"]) in ANIMATIONS and int(row["status"]) in STATUSES,
            "unsupported animation or status")
    script = row["script"]
    require(len(script) <= 64 and len(row["display"]) <= 50, "invalid name width")
    xyz = [float(row[axis]) for axis in ("x", "y", "z")]
    require(all(abs(number) < 10000 for number in xyz), "position exceeds source precision")

    look = bytes.fromhex(row["look"])
    require(not any(look[4:]) and look[1] == 0, "unexpected look payload")
    if look[0] == 0:
        render = {"look": {"type": "standard", "model": int.from_bytes(look[2:4], "little")}}
    else:
        require(look[:4] == bytes([2, 0, 0, 0]) and len(script) == 4, "unsupported door look")
        render = {"look": {"type": "door"}, "door_id": int.from_bytes(script.encode("ascii"), "little")}
    render.update(
        moving=int(row["moving"]), entity_flags=int(row["flags"]),
        animation=ANIMATIONS[int(row["animation"])], animation_sub=int(row["sub"]),
        name_vis=int(row["vis"]), name_prefix=int(row["prefix"]),
    )
    return identity, {
        "script": script,
        "display_name": row["display"],
        "at": [*xyz, int(row["rot"])],
        "render": render,
        "status": STATUSES[int(row["status"])],
        "speed": int(row["speed"]),
        "animation_speed": int(row["anim_speed"]),
        "content": row["content"].lower(),
        "widescan": row["scan"] == "1",
    }


def reverse(identity: int, npc: dict, enums: dict) -> str:
    """Recover all 19 canonical source fields after native serialization."""
    render = npc["render"]
    look = render["look"]
    if look["type"] == "door":
        require(render["door_id"].to_bytes(4, "little") == npc["script"].encode("ascii"),
                "door identity changed")
        payload = bytes([2]) + bytes(19)
    else:
        require(look["type"] == "standard" and "door_id" not in render, "unexpected look")
        payload = bytes(2) + look["model"].to_bytes(2, "little") + bytes(16)
    require(npc["content"] in enums["content"], "missing native content tag")
    require(type(npc["widescan"]) is bool, "invalid widescan")
    x, y, z, rotation = npc["at"]
    values = [
        identity, f"'{npc['script']}'", f"'{npc['display_name']}'", rotation,
        f"{x:.3f}", f"{y:.3f}", f"{z:.3f}", render["moving"], npc["speed"],
        npc["animation_speed"], enums["animation"][render["animation"]],
        render["animation_sub"], render["name_vis"], enums["status"][npc["status"]],
        render["entity_flags"], "0x" + payload.hex().upper(), render["name_prefix"],
        f"'{npc['content'].upper()}'", int(npc["widescan"]),
    ]
    return ",".join(map(str, values))


def serialize(document: dict) -> bytes:
    return yaml.safe_dump(document, sort_keys=False, allow_unicode=True, width=120).encode("utf-8")


def build(repo: Path, module: Path) -> tuple[dict, dict]:
    fingerprints = {}

    def read(path: Path) -> bytes:
        data = path.read_bytes()
        fingerprints[path.name] = sha256(data).hexdigest()
        return data

    archive = module / "sql/activate"
    mob_ids = set()
    for row in records(read(archive / SPAWNS), "mob_spawn_points"):
        key, _, _rest = row.partition(",")
        require(key.isdecimal() and int(key) not in mob_ids, "invalid or duplicate archived mob ID")
        mob_ids.add(int(key))
    require(len(mob_ids) == 537, "incomplete archived mob identity set")

    enums = {name: yaml.safe_load(read(repo / "data/enums" / (name + ".yaml")))["values"]
             for name in ("animation", "status", "content")}
    sources = {}
    grouped = {key: {} for key in ZONES}
    for source in records(read(archive / SOURCE), "npc_list"):
        key, npc = convert(source)
        require(key not in sources and key not in mob_ids, "duplicate or conflicting NPC ID")
        sources[key] = source
        grouped[(key >> 12) & 0xFFF][key] = npc

    zones, summaries = {}, {}
    for zone_id, name in ZONES.items():
        rows = dict(sorted(grouped[zone_id].items()))
        require(len(rows) == COUNTS[zone_id], "unexpected archive NPC count")
        encoded = serialize({"npcs": rows})
        document = yaml.safe_load(encoded)
        require(list(document["npcs"]) == list(rows), "NPC slot order changed")
        doors = set()
        for key, row in document["npcs"].items():
            require(reverse(key, row, enums) == sources[key], "NPC round-trip mismatch")
            if "door_id" in row["render"]:
                door = row["render"]["door_id"]
                require(door not in doors, "duplicate door within a zone")
                doors.add(door)
        native = repo / "data/zones" / name
        overlaps = {}
        for dataset, section in (("mobs", "spawns"), ("npcs", "npcs")):
            raw = (native / (dataset + ".yaml")).read_bytes()
            fingerprints[f"{name}/{dataset}.yaml"] = sha256(raw).hexdigest()
            overlaps[dataset] = len(rows.keys() & yaml.safe_load(raw)[section].keys())
        zones[name] = document
        summaries[name] = {
            "zone_id": zone_id, "npcs": len(rows), "doors": len(doors),
            "statuses": dict(Counter(r["status"] for r in rows.values())),
            "native_id_overlaps": overlaps, "output_sha256": sha256(encoded).hexdigest(),
        }
    report = {
        "schema_version": 1, "record_kind": "legacy-limbus-npc-projection",
        "input_sha256": fingerprints, "zones": summaries, "rows_verified": len(sources),
        "columns_verified_per_row": 19, "archived_mob_id_conflicts": 0,
        "activation_verified": False,
        "limitations": [
            "A separate historical profile is required. Do not overlay current zone data.",
            "Static checks do not verify NPC scripts, client rendering, or server behavior.",
        ],
    }
    return zones, report


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    for option in ("repo", "module", "output"):
        parser.add_argument("--" + option, type=Path, required=True)
    args = parser.parse_args()
    output = args.output.resolve()
    require(not output.exists() and not args.output.is_symlink(), "choose a new output directory")
    require(not output.is_relative_to(args.repo.resolve()) and not output.is_relative_to(args.module.resolve()),
            "output must be outside the repository and module")
    zones, report = build(args.repo, args.module)
    output.parent.mkdir(exist_ok=True, parents=True)
    with TemporaryDirectory(dir=output.parent) as working:
        candidate = Path(working) / "candidate"
        for name, data in zones.items():
            path = candidate / "data/zones" / name / "npcs.yaml"
            path.parent.mkdir(parents=True, exist_ok=True)
            encoded = serialize(data)
            require(sha256(encoded).hexdigest() == report["zones"][name]["output_sha256"],
                    "unstable candidate encoding")
            path.write_bytes(encoded)
        (candidate / "report.json").write_text(json.dumps(report, indent=2, sort_keys=True) + "\n",
                                                encoding="utf-8", newline="\n")
        require(not output.exists(), "output directory already exists")
        candidate.rename(output)
    print(f"Verified {report['rows_verified']} archived NPCs. No profile activated.")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError, KeyError, TypeError, OverflowError, yaml.YAMLError):
        raise SystemExit("Incomplete or unsupported NPC conversion inputs or output location.") from None
