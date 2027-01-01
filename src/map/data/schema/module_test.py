"""Exercise offline module validation without changing modules/init.txt."""

from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory


def check(binary, root, success, expected):
    result = subprocess.run(
        [binary, "--module-data", str(root / "data"), "--output", str(root / "schemas")],
        capture_output=True, text=True, timeout=120,
    )
    log = result.stdout + result.stderr
    if (result.returncode == 0) != success or expected not in log.replace("\\", "/"):
        raise RuntimeError(f"Unexpected verification result {result.returncode} for {expected}\n{log[-1500:]}")


def main(binary):
    with TemporaryDirectory() as directory:
        root = Path(directory)
        data = root / "data"
        data.mkdir()
        check(binary, root, False, "module has no YAML datasets")
        global_patch = data / "mob_skills.yaml"
        global_patch.write_text("mob_skills:\n  combo_1:\n    ready_time: 0\n", encoding="ascii")
        zone = data / "zones/temenos/npcs.yaml"
        zone.parent.mkdir(parents=True)
        zone.write_text("npcs:\n  16929268:\n    widescan: false\n", encoding="ascii")
        check(binary, root, True, "applying zones/temenos/npcs.yaml")
        zone.write_text("npcs:\n  16929268:\n    status: unknown_test_status\n", encoding="ascii")
        check(binary, root, False, "unknown_test_status")
        zone.rename(zone.with_name("missing.yaml"))
        check(binary, root, False, "no matching core dataset")
        global_patch.write_text("mob_skills:\n  combo_1:\n    target: [unknown_test_target]\n", encoding="ascii")
        check(binary, root, False, "unknown_test_target")


if __name__ == "__main__":
    main(sys.argv[1])
