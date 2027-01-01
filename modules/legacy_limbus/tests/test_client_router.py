#!/usr/bin/env python3
"""Unit tests for the managed legacy Limbus client router installer."""

from __future__ import annotations

import copy
import hashlib
import os
import sys
import tempfile
import unittest
from pathlib import Path


CLIENT_DIR = Path(__file__).resolve().parents[1] / "client"
sys.path.insert(0, str(CLIENT_DIR))
import router  # noqa: E402


class RouterTest(unittest.TestCase):
    def test_production_manifest_allocation_contract(self) -> None:
        manifest = router.load_json(CLIENT_DIR / "manifest.json")
        router.validate_manifest(manifest)
        self.assertEqual(manifest["allocation"]["source_profile"], 501)
        self.assertEqual(manifest["allocation"]["selected_profile"], 400)
        self.assertEqual(manifest["routing"]["profile"], 400)

    def setUp(self) -> None:
        self.temp = tempfile.TemporaryDirectory()
        self.base = Path(self.temp.name)
        self.root = self.base / "ffxi"
        self.pack = self.base / "pack"
        self.root.mkdir()
        self.pack.mkdir()
        self.original_vtable = bytes(58447)
        self.original_ftable = bytes(58447 * 2)
        (self.root / "VTABLE.DAT").write_bytes(self.original_vtable)
        (self.root / "FTABLE.DAT").write_bytes(self.original_ftable)

        self.sources = {
            "Limbus/ROM/1/2.DAT": b"historical limbus data",
            "XIDivert/ROM255/1/1.DAT": b"historical event data",
            "XIDivert/ROM255/1/2.DAT": b"historical message data",
        }
        assets = []
        for source_name, data in self.sources.items():
            source = self.pack / source_name
            source.parent.mkdir(parents=True, exist_ok=True)
            source.write_bytes(data)
            destination = source_name.removeprefix("Limbus/").removeprefix("XIDivert/")
            assets.append({
                "source": source_name,
                "destination": destination,
                "size": len(data),
                "sha256": hashlib.sha256(data).hexdigest(),
                "exclusive": source_name.startswith("XIDivert/"),
            })
        self.manifest = {
            "schema_version": 1,
            "name": "test-pack",
            "source": {"repository": "test", "commit": "abc123"},
            "routing": {
                "profile": 400,
                "rom": 255,
                "folder": 1,
                "event": {"vtable_index": 58281, "ftable_index": 58281, "file": 1},
                "message": {"vtable_index": 58345, "ftable_index": 58345, "file": 2},
            },
            "assets": assets,
        }
        router.validate_manifest(self.manifest)

    def tearDown(self) -> None:
        self.temp.cleanup()

    def test_install_status_idempotency_and_uninstall(self) -> None:
        retail = self.root / "ROM/1/2.DAT"
        retail.parent.mkdir(parents=True)
        retail.write_bytes(b"retail original")
        requested_times = {
            path: 1_700_000_000_000_000_000 + offset
            for offset, path in enumerate((self.root / "VTABLE.DAT", self.root / "FTABLE.DAT", retail))
        }
        for path, timestamp in requested_times.items():
            os.utime(path, ns=(timestamp, timestamp))
        original_times = {path: path.stat().st_mtime_ns for path in requested_times}

        result = router.install(self.root, self.pack, self.manifest)
        self.assertIn("installed profile 400", result)
        self.assertEqual((self.root / "ROM255/1/1.DAT").read_bytes(), b"historical event data")
        vtable = (self.root / "VTABLE.DAT").read_bytes()
        ftable = (self.root / "FTABLE.DAT").read_bytes()
        self.assertEqual(vtable[58281], 255)
        self.assertEqual(vtable[58345], 255)
        self.assertEqual(int.from_bytes(ftable[58281 * 2:58281 * 2 + 2], "little"), 129)
        self.assertEqual(int.from_bytes(ftable[58345 * 2:58345 * 2 + 2], "little"), 130)
        self.assertEqual(router.status(self.root, self.manifest), (True, ["installed and healthy"]))
        self.assertEqual(router.install(self.root, self.pack, self.manifest), "already installed and healthy")

        self.assertIn("restored", router.uninstall(self.root))
        self.assertEqual((self.root / "VTABLE.DAT").read_bytes(), self.original_vtable)
        self.assertEqual((self.root / "FTABLE.DAT").read_bytes(), self.original_ftable)
        self.assertEqual(retail.read_bytes(), b"retail original")
        for path, timestamp in original_times.items():
            self.assertEqual(path.stat().st_mtime_ns, timestamp)
        self.assertFalse((self.root / "ROM255/1/1.DAT").exists())
        self.assertFalse((self.root / "ROM255").exists())
        self.assertTrue((self.root / "ROM").is_dir())
        self.assertFalse((self.root / router.STATE_NAME).exists())

    def test_refuses_occupied_table_slot_without_writing(self) -> None:
        vtable = bytearray(self.original_vtable)
        vtable[58281] = 7
        (self.root / "VTABLE.DAT").write_bytes(vtable)
        with self.assertRaisesRegex(router.RouterError, "occupied"):
            router.install(self.root, self.pack, self.manifest)
        self.assertFalse((self.root / router.STATE_NAME).exists())
        self.assertFalse((self.root / "ROM255/1/1.DAT").exists())

    def test_uninstall_preserves_preexisting_asset_directories(self) -> None:
        preexisting = self.root / "ROM255/1"
        preexisting.mkdir(parents=True)

        router.install(self.root, self.pack, self.manifest)
        router.uninstall(self.root)

        self.assertTrue(preexisting.is_dir())
        self.assertFalse((preexisting / "1.DAT").exists())
        self.assertFalse((preexisting / "2.DAT").exists())

    def test_refuses_malformed_table_size_relationship(self) -> None:
        (self.root / "FTABLE.DAT").write_bytes(self.original_ftable + b"extra")
        with self.assertRaisesRegex(router.RouterError, "malformed client tables"):
            router.install(self.root, self.pack, self.manifest)
        healthy, details = router.status(self.root, self.manifest)
        self.assertFalse(healthy)
        self.assertIn("malformed client tables", details[0])

    def test_install_refuses_compatible_slots_without_managed_state(self) -> None:
        tables = router.patched_tables(self.root, self.manifest)
        for name, data in tables.items():
            (self.root / name).write_bytes(data)
        with self.assertRaisesRegex(router.RouterError, "compatible but unmanaged"):
            router.install(self.root, self.pack, self.manifest)
        self.assertFalse((self.root / router.STATE_NAME).exists())

    def test_refuses_exclusive_asset_collision(self) -> None:
        collision = self.root / "ROM255/1/1.DAT"
        collision.parent.mkdir(parents=True)
        collision.write_bytes(b"belongs to another mod")
        with self.assertRaisesRegex(router.RouterError, "exclusive routing destination"):
            router.install(self.root, self.pack, self.manifest)
        self.assertEqual(collision.read_bytes(), b"belongs to another mod")

    def test_refuses_source_hash_mismatch(self) -> None:
        (self.pack / "Limbus/ROM/1/2.DAT").write_bytes(b"corrupt")
        with self.assertRaisesRegex(router.RouterError, "pinned manifest"):
            router.install(self.root, self.pack, self.manifest)
        self.assertEqual((self.root / "VTABLE.DAT").read_bytes(), self.original_vtable)

    def test_changed_installed_file_blocks_uninstall(self) -> None:
        router.install(self.root, self.pack, self.manifest)
        changed = self.root / "ROM255/1/2.DAT"
        changed.write_bytes(b"changed after installation")
        healthy, details = router.status(self.root, self.manifest)
        self.assertFalse(healthy)
        self.assertIn("changed: ROM255/1/2.DAT", details)
        with self.assertRaisesRegex(router.RouterError, "refusing unsafe uninstall"):
            router.uninstall(self.root)
        self.assertEqual(changed.read_bytes(), b"changed after installation")
        self.assertTrue((self.root / router.STATE_NAME).exists())

    def test_refresh_requires_adoption_and_restores_updated_retail_baseline(self) -> None:
        retail = self.root / "ROM/1/2.DAT"
        retail.parent.mkdir(parents=True)
        retail.write_bytes(b"retail original")
        router.install(self.root, self.pack, self.manifest)

        # Simulate a retail updater replacing both tables and one retail DAT.
        updated_vtable = bytearray(self.original_vtable)
        updated_ftable = bytearray(self.original_ftable)
        updated_vtable[100] = 47
        updated_ftable[200:202] = (900).to_bytes(2, "little")
        (self.root / "VTABLE.DAT").write_bytes(updated_vtable)
        (self.root / "FTABLE.DAT").write_bytes(updated_ftable)
        retail.write_bytes(b"retail updated")

        with self.assertRaisesRegex(router.RouterError, "--adopt-current"):
            router.refresh(self.root, self.pack, self.manifest)
        self.assertEqual((self.root / "VTABLE.DAT").read_bytes(), bytes(updated_vtable))
        self.assertEqual(retail.read_bytes(), b"retail updated")

        result = router.refresh(self.root, self.pack, self.manifest, adopt_current=True)
        self.assertIn("3 adopted client changes", result)
        self.assertEqual(router.status(self.root, self.manifest), (True, ["installed and healthy"]))
        self.assertEqual(retail.read_bytes(), b"historical limbus data")

        router.uninstall(self.root)
        self.assertEqual((self.root / "VTABLE.DAT").read_bytes(), bytes(updated_vtable))
        self.assertEqual((self.root / "FTABLE.DAT").read_bytes(), bytes(updated_ftable))
        self.assertEqual(retail.read_bytes(), b"retail updated")
        # This path was unchanged by the retail updater, so refresh retained the
        # original pre-install baseline: absent.
        self.assertFalse((self.root / "ROM255/1/1.DAT").exists())

    def test_refresh_refuses_incompatible_updated_slot(self) -> None:
        router.install(self.root, self.pack, self.manifest)
        vtable = bytearray((self.root / "VTABLE.DAT").read_bytes())
        vtable[58281] = 7
        (self.root / "VTABLE.DAT").write_bytes(vtable)
        with self.assertRaisesRegex(router.RouterError, "occupied"):
            router.refresh(self.root, self.pack, self.manifest, adopt_current=True)

    def test_refresh_delta_update_removes_owned_slots_from_new_baseline(self) -> None:
        router.install(self.root, self.pack, self.manifest)
        delta_vtable = bytearray((self.root / "VTABLE.DAT").read_bytes())
        delta_ftable = bytearray((self.root / "FTABLE.DAT").read_bytes())
        delta_vtable[100] = 61
        delta_ftable[200:202] = (1234).to_bytes(2, "little")
        (self.root / "VTABLE.DAT").write_bytes(delta_vtable)
        (self.root / "FTABLE.DAT").write_bytes(delta_ftable)

        router.refresh(self.root, self.pack, self.manifest, adopt_current=True)
        self.assertEqual(router.status(self.root, self.manifest), (True, ["installed and healthy"]))
        router.uninstall(self.root)

        restored_vtable = (self.root / "VTABLE.DAT").read_bytes()
        restored_ftable = (self.root / "FTABLE.DAT").read_bytes()
        self.assertEqual(restored_vtable[100], 61)
        self.assertEqual(int.from_bytes(restored_ftable[200:202], "little"), 1234)
        self.assertEqual(restored_vtable[58281], 0)
        self.assertEqual(restored_vtable[58345], 0)
        self.assertEqual(restored_ftable[58281 * 2:58281 * 2 + 2], b"\0\0")
        self.assertEqual(restored_ftable[58345 * 2:58345 * 2 + 2], b"\0\0")

    def test_status_rejects_record_for_different_manifest_version(self) -> None:
        router.install(self.root, self.pack, self.manifest)
        other_manifest = copy.deepcopy(self.manifest)
        other_manifest["source"]["commit"] = "different-commit"
        healthy, details = router.status(self.root, other_manifest)
        self.assertFalse(healthy)
        self.assertIn("source_commit does not match", details[0])


if __name__ == "__main__":
    unittest.main()
