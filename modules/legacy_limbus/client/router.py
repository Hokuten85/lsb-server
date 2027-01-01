#!/usr/bin/env python3
"""Safely install Phoenix-compatible legacy Limbus client DAT routing."""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import shutil
import stat
import sys
import tempfile
from pathlib import Path
from typing import Any


STATE_NAME = ".legacy_limbus_router"
RECORD_NAME = "installation.json"
TABLES = ("VTABLE.DAT", "FTABLE.DAT")


class RouterError(RuntimeError):
    pass


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def load_json(path: Path) -> dict[str, Any]:
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError) as exc:
        raise RouterError(f"cannot read {path}: {exc}") from exc


def atomic_bytes(path: Path, data: bytes) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, temp_name = tempfile.mkstemp(prefix=f".{path.name}.", dir=path.parent)
    try:
        with os.fdopen(fd, "wb") as stream:
            stream.write(data)
            stream.flush()
            os.fsync(stream.fileno())
        if path.exists():
            os.chmod(temp_name, stat.S_IMODE(path.stat().st_mode))
        os.replace(temp_name, path)
    except BaseException:
        try:
            os.unlink(temp_name)
        except FileNotFoundError:
            pass
        raise


def atomic_copy(source: Path, destination: Path) -> None:
    """Atomically copy file contents and filesystem metadata."""
    destination.parent.mkdir(parents=True, exist_ok=True)
    fd, temp_name = tempfile.mkstemp(prefix=f".{destination.name}.", dir=destination.parent)
    os.close(fd)
    try:
        shutil.copy2(source, temp_name)
        with open(temp_name, "r+b") as stream:
            os.fsync(stream.fileno())
        os.replace(temp_name, destination)
    except BaseException:
        try:
            os.unlink(temp_name)
        except FileNotFoundError:
            pass
        raise


def missing_parent_directories(root: Path, destinations: list[Path]) -> list[str]:
    """Return destination parents the installer will create, deepest first."""
    missing: set[Path] = set()
    for destination in destinations:
        parent = destination.parent
        while parent != root:
            try:
                relative = parent.relative_to(root)
            except ValueError as exc:
                raise RouterError(f"destination escapes client root: {destination}") from exc
            if not parent.exists():
                missing.add(relative)
            parent = parent.parent
    return [path.as_posix() for path in sorted(missing, key=lambda item: len(item.parts), reverse=True)]


def prune_created_directories(root: Path, relative_paths: list[str]) -> None:
    """Remove only installer-created directories, and only while they are empty."""
    for relative_path in sorted(relative_paths, key=lambda item: len(Path(item).parts), reverse=True):
        relative = Path(relative_path)
        if not relative_path or relative.is_absolute() or ".." in relative.parts:
            raise RouterError(f"unsafe created-directory record: {relative_path!r}")
        directory = root / relative
        try:
            directory.rmdir()
        except FileNotFoundError:
            pass
        except OSError:
            # A user/updater-created file makes the directory no longer ours to remove.
            pass


def validate_manifest(manifest: dict[str, Any]) -> None:
    if manifest.get("schema_version") != 1:
        raise RouterError("unsupported manifest schema")
    routing = manifest.get("routing", {})
    profile = routing.get("profile")
    event = routing.get("event", {})
    message = routing.get("message", {})
    if not isinstance(profile, int) or not 0 <= profile < 1000:
        raise RouterError("manifest routing profile must be an integer from 0 through 999")
    if not isinstance(routing.get("rom"), int) or not 2 <= routing["rom"] <= 255:
        raise RouterError("manifest ROM selector must be an integer from 2 through 255")
    if not isinstance(routing.get("folder"), int) or not 0 <= routing["folder"] <= 511:
        raise RouterError("manifest ROM folder must be an integer from 0 through 511")
    if any(not isinstance(item.get("file"), int) or not 0 <= item["file"] <= 127 for item in (event, message)):
        raise RouterError("manifest event/message files must be integers from 0 through 127")
    if event.get("vtable_index") != profile + 57881:
        raise RouterError("manifest event routing index does not match XIDivert formula")
    if message.get("vtable_index") != 57945 + profile:
        raise RouterError("manifest message routing index does not match XIDivert formula")
    if event.get("ftable_index") != event.get("vtable_index") or message.get("ftable_index") != message.get("vtable_index"):
        raise RouterError("manifest VTABLE and FTABLE indices differ")
    allocation = manifest.get("allocation")
    if allocation is not None and allocation.get("selected_profile") != profile:
        raise RouterError("manifest selected allocation does not match its routing profile")
    destinations: set[str] = set()
    for asset in manifest.get("assets", []):
        source = asset.get("source", "")
        destination = asset.get("destination", "")
        if not source or Path(source).is_absolute() or ".." in Path(source).parts:
            raise RouterError(f"unsafe asset source: {source!r}")
        if not destination or Path(destination).is_absolute() or ".." in Path(destination).parts:
            raise RouterError(f"unsafe asset destination: {destination!r}")
        if destination.casefold() in destinations:
            raise RouterError(f"duplicate asset destination: {destination}")
        destinations.add(destination.casefold())


def expected_slot(manifest: dict[str, Any], kind: str) -> tuple[int, int, int]:
    routing = manifest["routing"]
    item = routing[kind]
    word = (routing["folder"] << 7) | item["file"]
    return item["vtable_index"], routing["rom"], word


def inspect_slots(vtable: bytes, ftable: bytes, manifest: dict[str, Any]) -> str:
    if len(ftable) != 2 * len(vtable):
        raise RouterError(
            f"malformed client tables: FTABLE.DAT is {len(ftable)} bytes but "
            f"expected exactly {2 * len(vtable)} for VTABLE.DAT"
        )
    states = []
    for kind in ("event", "message"):
        index, expected_rom, expected_word = expected_slot(manifest, kind)
        if index >= len(vtable) or index * 2 + 2 > len(ftable):
            raise RouterError(f"client tables are too short for {kind} routing index {index}")
        rom = vtable[index]
        word = int.from_bytes(ftable[index * 2:index * 2 + 2], "little")
        if rom == expected_rom and word == expected_word:
            states.append("compatible")
        elif rom == 0 and word == 0:
            states.append("empty")
        else:
            states.append("incompatible")
    if "incompatible" in states or len(set(states)) > 1:
        return "incompatible"
    return states[0]


def patched_tables(
    root: Path,
    manifest: dict[str, Any],
    *,
    refuse_unmanaged_compatible: bool = False,
) -> dict[str, bytes]:
    paths = {name: root / name for name in TABLES}
    for name, path in paths.items():
        if not path.is_file():
            raise RouterError(f"missing client table: {path}")
    vtable = bytearray(paths["VTABLE.DAT"].read_bytes())
    ftable = bytearray(paths["FTABLE.DAT"].read_bytes())
    state = inspect_slots(vtable, ftable, manifest)
    if state == "incompatible":
        raise RouterError("profile routing slots are occupied or only partially configured; refusing to overwrite them")
    if state == "compatible" and refuse_unmanaged_compatible:
        raise RouterError(
            "profile routing slots are already compatible but unmanaged; "
            "refusing to claim another installation"
        )
    for kind in ("event", "message"):
        index, rom, word = expected_slot(manifest, kind)
        vtable[index] = rom
        ftable[index * 2:index * 2 + 2] = word.to_bytes(2, "little")
    return {"VTABLE.DAT": bytes(vtable), "FTABLE.DAT": bytes(ftable)}


def validate_sources(pack_root: Path, manifest: dict[str, Any]) -> list[tuple[dict[str, Any], Path]]:
    result = []
    for asset in manifest["assets"]:
        source = pack_root / Path(asset["source"])
        if not source.is_file():
            raise RouterError(f"missing source asset: {source}")
        if source.stat().st_size != asset["size"] or sha256(source) != asset["sha256"]:
            raise RouterError(f"source asset does not match pinned manifest: {source}")
        result.append((asset, source))
    return result


def record_health(root: Path, record: dict[str, Any]) -> list[str]:
    problems = []
    for item in record.get("installed_files", []):
        path = root / Path(item["path"])
        if not path.is_file():
            problems.append(f"missing: {item['path']}")
        elif sha256(path) != item["installed_sha256"]:
            problems.append(f"changed: {item['path']}")
    return problems


def record_manifest_health(record: dict[str, Any], manifest: dict[str, Any]) -> list[str]:
    expected = {
        "manifest_name": manifest["name"],
        "source_commit": manifest["source"]["commit"],
        "profile": manifest["routing"]["profile"],
    }
    return [
        f"installation record {key} does not match selected manifest"
        for key, value in expected.items()
        if record.get(key) != value
    ]


def status(root: Path, manifest: dict[str, Any]) -> tuple[bool, list[str]]:
    state_dir = root / STATE_NAME
    record_path = state_dir / RECORD_NAME
    if record_path.is_file():
        record = load_json(record_path)
        problems = record_manifest_health(record, manifest) + record_health(root, record)
        return not problems, (["installed and healthy"] if not problems else problems)
    try:
        table_state = inspect_slots((root / "VTABLE.DAT").read_bytes(), (root / "FTABLE.DAT").read_bytes(), manifest)
    except (OSError, RouterError) as exc:
        return False, [str(exc)]
    if table_state == "compatible":
        return False, ["routing slots are configured but no installation record exists"]
    if table_state == "incompatible":
        return False, ["routing slots are occupied incompatibly"]
    return False, ["not installed"]


def install(root: Path, pack_root: Path, manifest: dict[str, Any]) -> str:
    root = root.resolve()
    state_dir = root / STATE_NAME
    transaction = root / f"{STATE_NAME}.installing"
    if transaction.exists():
        raise RouterError(f"incomplete installation marker exists: {transaction}; inspect it before retrying")
    if state_dir.exists():
        healthy, details = status(root, manifest)
        if healthy:
            return "already installed and healthy"
        raise RouterError("existing installation is not healthy: " + "; ".join(details))

    sources = validate_sources(pack_root.resolve(), manifest)
    tables = patched_tables(root, manifest, refuse_unmanaged_compatible=True)
    for asset, _ in sources:
        destination = root / Path(asset["destination"])
        if asset.get("exclusive") and destination.exists() and sha256(destination) != asset["sha256"]:
            raise RouterError(f"exclusive routing destination already contains different data: {destination}")

    transaction.mkdir(parents=False)
    backups = transaction / "backups"
    destinations = [root / name for name in TABLES]
    destinations.extend(root / Path(asset["destination"]) for asset, _ in sources)
    record: dict[str, Any] = {
        "schema_version": 2,
        "manifest_name": manifest["name"],
        "source_commit": manifest["source"]["commit"],
        "profile": manifest["routing"]["profile"],
        "created_directories": missing_parent_directories(root, destinations),
        "installed_files": [],
    }
    writes: list[tuple[Path, bytes]] = [(root / name, data) for name, data in tables.items()]
    writes.extend((root / Path(asset["destination"]), source.read_bytes()) for asset, source in sources)
    try:
        for destination, data in writes:
            relative = destination.relative_to(root).as_posix()
            existed = destination.is_file()
            backup_rel = None
            if existed:
                backup = backups / Path(relative)
                backup.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(destination, backup)
                backup_rel = backup.relative_to(transaction).as_posix()
            record["installed_files"].append({
                "path": relative,
                "installed_sha256": hashlib.sha256(data).hexdigest(),
                "original_existed": existed,
                "backup": backup_rel,
            })
        for destination, data in writes:
            atomic_bytes(destination, data)
        (transaction / RECORD_NAME).write_text(json.dumps(record, indent=2) + "\n", encoding="utf-8")
        os.replace(transaction, state_dir)
    except BaseException:
        for item in reversed(record["installed_files"]):
            destination = root / Path(item["path"])
            backup_rel = item["backup"]
            if backup_rel and (transaction / backup_rel).is_file():
                atomic_copy(transaction / backup_rel, destination)
            elif not item["original_existed"]:
                destination.unlink(missing_ok=True)
        prune_created_directories(root, record["created_directories"])
        shutil.rmtree(transaction, ignore_errors=True)
        raise
    return f"installed profile {manifest['routing']['profile']} with {len(sources)} verified assets"


def refresh(root: Path, pack_root: Path, manifest: dict[str, Any], *, adopt_current: bool = False) -> str:
    """Reapply routing after an update while retaining an honest rollback baseline.

    Files still matching the prior installed hashes keep their prior original
    backups. Files changed by an updater become the new originals only when the
    caller explicitly opts into ``adopt_current``.
    """
    root = root.resolve()
    state_dir = root / STATE_NAME
    record_path = state_dir / RECORD_NAME
    transaction = root / f"{STATE_NAME}.refreshing"
    previous_state = root / f"{STATE_NAME}.previous"
    if not record_path.is_file():
        raise RouterError("no managed legacy Limbus installation found to refresh")
    if transaction.exists() or previous_state.exists():
        raise RouterError("incomplete refresh marker exists; inspect it before retrying")

    old_record = load_json(record_path)
    manifest_problems = record_manifest_health(old_record, manifest)
    if manifest_problems:
        raise RouterError("; ".join(manifest_problems))
    sources = validate_sources(pack_root.resolve(), manifest)
    # Empty slots are expected after a retail table replacement; compatible
    # slots are expected when only another managed asset was replaced.
    current_vtable = (root / "VTABLE.DAT").read_bytes()
    current_ftable = (root / "FTABLE.DAT").read_bytes()
    current_slot_state = inspect_slots(current_vtable, current_ftable, manifest)
    if current_slot_state == "incompatible":
        raise RouterError("profile routing slots are occupied or only partially configured; refusing to overwrite them")
    tables = patched_tables(root, manifest)
    writes: list[tuple[Path, bytes]] = [(root / name, data) for name, data in tables.items()]
    writes.extend((root / Path(asset["destination"]), source.read_bytes()) for asset, source in sources)

    old_by_path = {item["path"]: item for item in old_record.get("installed_files", [])}
    write_paths = {path.relative_to(root).as_posix() for path, _ in writes}
    if set(old_by_path) != write_paths:
        raise RouterError("installation record file set does not match the selected manifest")

    changed = []
    for destination, _ in writes:
        relative = destination.relative_to(root).as_posix()
        item = old_by_path[relative]
        if not destination.is_file() or sha256(destination) != item["installed_sha256"]:
            changed.append(relative)
    if changed and not adopt_current:
        raise RouterError(
            "current client files differ from the managed installation; "
            "rerun refresh with --adopt-current to use them as the new rollback baseline: "
            + ", ".join(changed)
        )

    transaction.mkdir(parents=False)
    backups = transaction / "backups"
    new_directories = missing_parent_directories(root, [destination for destination, _ in writes])
    created_directories = list(dict.fromkeys(old_record.get("created_directories", []) + new_directories))
    new_record: dict[str, Any] = {
        "schema_version": 2,
        "manifest_name": manifest["name"],
        "source_commit": manifest["source"]["commit"],
        "profile": manifest["routing"]["profile"],
        "created_directories": created_directories,
        "installed_files": [],
    }
    current_values: list[tuple[Path, bytes | None]] = []
    try:
        for destination, data in writes:
            relative = destination.relative_to(root).as_posix()
            old_item = old_by_path[relative]
            current = destination.read_bytes() if destination.is_file() else None
            current_values.append((destination, current))
            is_changed = current is None or hashlib.sha256(current).hexdigest() != old_item["installed_sha256"]

            backup_rel = None
            if is_changed:
                original_existed = current is not None
                if current is not None:
                    baseline = current
                    # A delta retail update can alter unrelated table bytes while
                    # leaving our route intact. Preserve those retail changes but
                    # remove our owned entries from the adopted uninstall baseline
                    # using the previous known-clean table backup.
                    if relative in TABLES and current_slot_state == "compatible":
                        if not old_item["original_existed"] or not old_item["backup"]:
                            raise RouterError(f"prior table baseline is missing; refusing refresh: {relative}")
                        old_backup = state_dir / Path(old_item["backup"])
                        if not old_backup.is_file():
                            raise RouterError(f"backup is missing; refusing refresh: {old_backup}")
                        prior = old_backup.read_bytes()
                        baseline_data = bytearray(current)
                        for kind in ("event", "message"):
                            index = manifest["routing"][kind]["vtable_index"]
                            if relative == "VTABLE.DAT":
                                baseline_data[index] = prior[index]
                            else:
                                baseline_data[index * 2:index * 2 + 2] = prior[index * 2:index * 2 + 2]
                        baseline = bytes(baseline_data)
                    backup = backups / Path(relative)
                    backup.parent.mkdir(parents=True, exist_ok=True)
                    atomic_bytes(backup, baseline)
                    shutil.copystat(destination, backup, follow_symlinks=False)
                    backup_rel = backup.relative_to(transaction).as_posix()
            else:
                original_existed = old_item["original_existed"]
                if original_existed:
                    old_backup = state_dir / Path(old_item["backup"])
                    if not old_backup.is_file():
                        raise RouterError(f"backup is missing; refusing refresh: {old_backup}")
                    backup = backups / Path(relative)
                    backup.parent.mkdir(parents=True, exist_ok=True)
                    shutil.copy2(old_backup, backup)
                    backup_rel = backup.relative_to(transaction).as_posix()

            new_record["installed_files"].append({
                "path": relative,
                "installed_sha256": hashlib.sha256(data).hexdigest(),
                "original_existed": original_existed,
                "backup": backup_rel,
            })

        for destination, data in writes:
            atomic_bytes(destination, data)
        (transaction / RECORD_NAME).write_text(json.dumps(new_record, indent=2) + "\n", encoding="utf-8")
        os.replace(state_dir, previous_state)
        try:
            os.replace(transaction, state_dir)
        except BaseException:
            os.replace(previous_state, state_dir)
            raise
        # The new record is already committed. A stale previous-state directory
        # is harmless and is detected before the next refresh.
        shutil.rmtree(previous_state, ignore_errors=True)
    except BaseException:
        for destination, current in reversed(current_values):
            if current is None:
                destination.unlink(missing_ok=True)
            else:
                atomic_bytes(destination, current)
        prune_created_directories(root, new_directories)
        shutil.rmtree(transaction, ignore_errors=True)
        if previous_state.exists() and not state_dir.exists():
            os.replace(previous_state, state_dir)
        raise
    return f"refreshed profile {manifest['routing']['profile']} with {len(changed)} adopted client changes"


def uninstall(root: Path) -> str:
    root = root.resolve()
    state_dir = root / STATE_NAME
    record_path = state_dir / RECORD_NAME
    if not record_path.is_file():
        raise RouterError("no managed legacy Limbus installation found")
    record = load_json(record_path)
    problems = record_health(root, record)
    if problems:
        raise RouterError("installed files changed; refusing unsafe uninstall: " + "; ".join(problems))
    # Validate every backup before restoring anything so uninstall is fail-closed
    # and cannot leave the client in a half-restored state.
    for item in record["installed_files"]:
        if item["original_existed"]:
            backup = state_dir / Path(item["backup"])
            if not backup.is_file():
                raise RouterError(f"backup is missing; refusing uninstall: {backup}")
    for item in reversed(record["installed_files"]):
        destination = root / Path(item["path"])
        if item["original_existed"]:
            backup = state_dir / Path(item["backup"])
            atomic_copy(backup, destination)
        else:
            destination.unlink()
    prune_created_directories(root, record.get("created_directories", []))
    shutil.rmtree(state_dir)
    return "uninstalled and restored original client files"


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("command", choices=("status", "install", "refresh", "uninstall"))
    parser.add_argument("--ffxi-root", type=Path, required=True, help="FINAL FANTASY XI installation directory")
    parser.add_argument("--pack-root", type=Path, help="checkout of the pinned Phoenix Era-DATs repository")
    parser.add_argument(
        "--adopt-current",
        action="store_true",
        help="with refresh, adopt files changed by a retail update as the new uninstall baseline",
    )
    parser.add_argument("--manifest", type=Path, default=Path(__file__).with_name("manifest.json"), help=argparse.SUPPRESS)
    args = parser.parse_args(argv)
    if args.command in ("install", "refresh") and args.pack_root is None:
        parser.error(f"{args.command} requires --pack-root")
    if args.adopt_current and args.command != "refresh":
        parser.error("--adopt-current is only valid with refresh")
    return args


def main(argv: list[str] | None = None) -> int:
    args = parse_args(argv)
    try:
        manifest = load_json(args.manifest)
        validate_manifest(manifest)
        if args.command == "status":
            healthy, details = status(args.ffxi_root.resolve(), manifest)
            print("; ".join(details))
            return 0 if healthy else 1
        if args.command == "install":
            print(install(args.ffxi_root, args.pack_root, manifest))
        elif args.command == "refresh":
            print(refresh(args.ffxi_root, args.pack_root, manifest, adopt_current=args.adopt_current))
        else:
            print(uninstall(args.ffxi_root))
        return 0
    except (OSError, RouterError) as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
