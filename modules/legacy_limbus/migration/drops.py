"""Convert the archived independent loot rolls to native template loot."""
from pathlib import Path
import re

import yaml

# Ordered rates per thousand from sql/mob_droplist.sql at
# 38d04f84e3ff069101fd334b9650770c73fe7696, before the upstream zone conversion.
# The fork at 382579bda7 also preserves 2861. All 35 rows are independent
# Ancient Beastcoin rolls. Repeated values represent separate rolls.
INHERITED = {
    2856: [240],
    2857: [150],
    2858: [240],
    2860: [1000],
    2861: [1000],
    2862: [1000] * 2,
    2863: [1000] * 5,
    2865: [1000, 240],
    3233: [1000] * 4 + [240, 240],
    3234: [1000, 240, 240],
    3235: [1000] * 6 + [240, 240],
    3237: [1000] * 3 + [100],
}


def archived_rates(text: str) -> dict[int, list[int]]:
    result = {}
    for line in text.splitlines():
        if not line.lstrip().upper().startswith("INSERT"):
            continue
        match = re.fullmatch(
            r"INSERT INTO `mob_droplist` VALUES \((499[0-3]),0,0,1000,1875,(\d+)\);\s*(?:--.*)?", line
        )
        if not match:
            raise ValueError("Unexpected legacy drop shape or item")
        result.setdefault(int(match[1]), []).append(int(match[2]))
    if {key: len(rows) for key, rows in result.items()} != {4990: 2, 4991: 3, 4992: 7, 4993: 2}:
        raise ValueError("Incomplete legacy drop list")
    return result


def build(repo: Path, module: Path) -> dict[int, dict]:
    text = (module / "sql/activate/025_mob_droplist.sql.legacy").read_text(encoding="utf-8-sig")
    rates = INHERITED | archived_rates(text)
    values = yaml.safe_load((repo / "data/enums/drop_rate.yaml").read_bytes())["values"]
    names = {rate: token for token, rate in values.items()}
    if len(names) != len(values):
        raise ValueError("Ambiguous native chance")
    items = (repo / "data/items.yaml").read_text(encoding="utf-8")
    if not re.search(r"^  ancient_beastcoin:\s+id:\s+1875\s*$", items, re.MULTILINE):
        raise ValueError("Unexpected native reward identity")
    result = {0: {}}
    for key, rolls in rates.items():
        if not all(r in names for r in rolls):
            raise ValueError(f"Unknown native chance in reward {key}")
        result[key] = {"drops": [{"chance": names[r], "item": "ancient_beastcoin"} for r in rolls]}
    return result
