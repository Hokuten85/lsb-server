#!/usr/bin/env python3
"""Reproduce legacy_profiles.json from the original local commit without checkout.

The module creates new spell lists by selecting historical base rows. The
upstream data tree no longer includes that SQL, and some lists now exist only
as inline mob attributes. Freeze the minimum numeric source rows used here.
"""

from __future__ import annotations

import argparse
import csv
import json
import re
import subprocess
from pathlib import Path

from lists import ARCHIVES, PIN, PROFILES_SHA, SKILL_LISTS, SPELL_LISTS, require, sha


def blob(repo, relative):
    raw = subprocess.check_output(
        ["git", "-C", str(repo), "--no-lazy-fetch", "--no-replace-objects", "show", PIN + ":" + relative]
    )
    return raw.decode("utf-8").replace("\r\n", "\n")


def rows(text):
    for line in text.splitlines():
        if not line.startswith("INSERT INTO "):
            continue
        body = re.split(r"VALUES? *\(", line, maxsplit=1)[1].split(");", 1)[0]
        yield next(csv.reader([body], quotechar="'", escapechar="\\"))


def extract(repo):
    root = "modules/legacy_limbus/sql/activate/"
    for name, digest in ARCHIVES.items():
        require(sha(blob(repo, root + name + ".sql").encode("utf-8")) == digest, f"Archive drift: {name}")
    pools = list(rows(blob(repo, root + "020_mob_pools.sql")))
    require(len(pools) == 179 and all(len(row) == 28 for row in pools), "Unexpected archived pool layout")
    selected = {
        SKILL_LISTS: {int(r[24]) for r in pools if 0 < int(r[24]) < 65010},
        SPELL_LISTS: {int(r[21]) for r in pools if 0 < int(r[21]) < 4920},
    }
    for path in ("Apollyon/mobs/Proto-Omega.lua", "Temenos/mobs/Proto-Ultima.lua"):
        script = blob(repo, "scripts/zones/" + path)
        selected[SKILL_LISTS].update(int(i) for i in re.findall(r"xi\.mobMod\.SKILL_LIST,\s*(\d+)", script))
    spell_sql = blob(repo, root + "014_mob_spell_lists.sql")
    selected[SPELL_LISTS].update(int(i) for i in re.findall(r"WHERE .spell_list_id.=(\d+);", spell_sql))
    result = {"source": PIN, "core": {}}
    documents = {key: blob(repo, "sql/" + key + ".sql") for key in (SKILL_LISTS, SPELL_LISTS)}
    for key, text in documents.items():
        result["core"][key] = sha(text.encode("utf-8"))
    for key in (SPELL_LISTS, SKILL_LISTS):
        result[key] = {str(i): [] for i in sorted(selected[key])}
        seen = set()
        for row in rows(documents[key]):
            if int(row[1]) not in selected[key]:
                continue
            pair = (int(row[1]), int(row[2]))
            require(pair not in seen, f"Duplicate original member {pair}")
            seen.add(pair)
            value = int(row[2]) if key == SKILL_LISTS else list(map(int, row[2:]))
            result[key][row[1]].append(value)
    empty = {int(i) for i, values in result[SKILL_LISTS].items() if not values}
    require(empty == set(range(99, 107)), "Unexpected empty skill lists")
    require(all(result[SPELL_LISTS].values()), "Missing spell list")
    content = (json.dumps(result, separators=(",", ":")) + "\n").encode("utf-8")
    require(sha(content) == PROFILES_SHA, "Historical profile projection disagrees with the frozen input")
    return content


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", type=Path, required=True, help="Local repository containing the source commit")
    parser.add_argument("--out", type=Path, help="Optional new profile file. Omit for read-only verification.")
    args = parser.parse_args()
    raw = extract(args.repo)
    if args.out:
        with args.out.open("xb") as stream:
            stream.write(raw)
    print(sha(raw))


if __name__ == "__main__":
    main()
