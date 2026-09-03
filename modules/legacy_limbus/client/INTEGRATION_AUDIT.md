# Legacy Limbus client routing integration audit

This document is the reproducible integration contract between the `legacy_limbus`
server module and a player client. It records what was verified locally; it does not
treat a Phoenix implementation choice as retail packet evidence.

## Audited sources

The audit was performed against these exact revisions:

| Repository | Revision | Use |
| --- | --- | --- |
| [sruon/XIDivert](https://github.com/sruon/XIDivert/tree/ec95f42a1992703fce471857c21c001920d287c7) | `ec95f42a1992703fce471857c21c001920d287c7` | Lookup formulas, table encoding, generator behavior, and limitations |
| [phoenixffxi/Era-DATs](https://github.com/phoenixffxi/Era-DATs/tree/3a9eece69dd801f9fd90ec3d02bc9a9a628aec3b) | `3a9eece69dd801f9fd90ec3d02bc9a9a628aec3b` | Phoenix's published source-profile 501 tables and historical Limbus assets |
| [phoenixffxi/Phoenix](https://github.com/phoenixffxi/Phoenix/tree/af44cb241ee3a7693881482e3eb3eab8d57e7f84) | `af44cb241ee3a7693881482e3eb3eab8d57e7f84` | Server-side Sagheera call and absence of a client DAT router |
| Local English retail client | Tables last written July 4, 2026 | Real-current-client slot allocation and collision audit |

The relevant primary files are XIDivert's `README.md`, `docs/TECHNICAL.md`, and
`xidivert.py`; Era-DATs' `XIDivert/` and `Limbus/` trees; Phoenix's
`scripts/zones/Port_Jeuno/npcs/Sagheera.lua`; and LSB's
`src/map/packets/s2c/0x034_eventnum.cpp` and `src/map/lua/lua_base_entity.cpp`.

## What XIDivert is, and is not

XIDivert is an offline table generator/patcher. There is no resident router process,
DLL, addon, or packet hook. The FFXI client already supports selecting an alternate
event table through `EventNum2`; XIDivert exposes otherwise-unused lookup entries by
patching the client's `VTABLE.DAT` and `FTABLE.DAT`.

It is distinct from:

- **xiloader**, which launches FFXI without PlayOnline and redirects private-server
  network connections. The audited Phoenix xiloader has no XIDivert, `FTABLE`,
  `VTABLE`, or `ROM255` implementation.
- **XIPivot**, an Ashita/Windower client plugin that intercepts ordinary DAT file
  access and redirects whole paths to overlay directories. XIDivert instead changes
  the event lookup index selected by one server event, so one Port Jeuno NPC can use
  historical event data while ordinary Port Jeuno interactions retain retail data.

XIPivot could deliver replacements for named paths, but it does not by itself create
the allocated profile-400 `EventNum2` lookup. Conversely, XIDivert does not provide a general
runtime overlay or load-order system.

## Exact lookup contract

For an ordinary event, `EventNum` and `EventNum2` both contain the current zone. When
`EventNum2 = X` differs from `EventNum`, the client takes its alternate lookup path.
XIDivert describes this as an internal `+1000` shift; its final English-client table
indices, with that behavior folded in, are:

| Resource | VTABLE/FTABLE entry |
| --- | ---: |
| Event data | `X + 57881` |
| Event messages | `57945 + X` |

`VTABLE.DAT` has one byte per lookup entry:

- `0` means no file.
- `1` selects `ROM/`.
- `2` through `255` select `ROM2/` through `ROM255/`.

`FTABLE.DAT` has one little-endian 16-bit word per lookup entry. The word is:

```text
word   = (folder << 7) | file
folder = word >> 7
file   = word & 0x7f
```

Phoenix published the historical asset pair using source profile 501. That profile is
not safe on the audited July 2026 retail tables: its message slot is now occupied by a
retail `ROM/192/23.DAT` mapping. The managed integration therefore allocates the same
asset pair to verified-empty profile 400. Profile numbers select table entries; they are
not encoded into `ROM255/1/1.DAT` or `ROM255/1/2.DAT`.

Profile 400 has this complete managed routing contract:

| Resource | Index | VTABLE byte | FTABLE word | Resolved path |
| --- | ---: | ---: | ---: | --- |
| Event data | `400 + 57881 = 58281` | `255` | `129` (`0x0081`) | `ROM255/1/1.DAT` |
| Event messages | `57945 + 400 = 58345` | `255` | `130` (`0x0082`) | `ROM255/1/2.DAT` |

The only intended table modifications are consequently:

```text
VTABLE[58281] = ff
VTABLE[58345] = ff
FTABLE[116562:116564] = 81 00
FTABLE[116690:116692] = 82 00
```

All other bytes must remain identical to the player's pre-install tables.

## Server packet contract

LSB parses the first eight numeric arguments after `startEvent(csid, ...)` into the
event work words. A ninth numeric argument becomes `EventInfo.textTable`. Packet
`0x034` then writes the zone to `EventNum`, the CSID to `EventPara`, and the optional
text table to `EventNum2`.

The enabled legacy Sagheera call must therefore produce:

```text
EventNum  = 246  (Port Jeuno)
EventPara = 310  (Sagheera menu)
EventNum2 = 400  (managed legacy Sagheera route)
num[0..7] = menu, arg3, arg4, gil, cosmoTime, 1, hasCosmoCleanse, storedABCs
```

This branch defines the managed profile as 400 and retains Phoenix profile 501 only as
source provenance. The metadata lives at
`xi.legacyLimbus.clientRouting.profiles.SAGHEERA_LEGACY_MENU` in
`modules/legacy_limbus/lua/bootstrap.lua` and appends its `textTable` in Sagheera's
script only while legacy Limbus is enabled. With the module disabled, the event must
remain an ordinary Port Jeuno event with `EventNum2 = 246`.

Phoenix uses the literal source profile `501` in the same Sagheera call. Era-DATs'
generated `XIDivert/divert.lua` names it `PORT_JEUNO_2008 = 501`. Neither value may be
copied into this branch's live packet contract because the current retail collision
takes precedence over Phoenix's older allocation.

XIDivert can mechanically replace little-endian 32-bit entity IDs inside a historical
event DAT when generating an output pack. That capability matters when an old event
references an NPC whose retail entity ID shifted. Era-DATs does not publish the source
manifest or replacement map used to build its current binaries, so its already-built
profile assets are pinned by hash below rather than claimed to be reproducible from a
documented entity map.

## Pinned Phoenix Limbus assets

The managed installer consumes only the 13 assets below from the pinned Era-DATs
revision. Sizes are bytes and hashes are SHA-256. The first eleven replace historical
Limbus paths; the last two are Phoenix's source-profile-501 event pair, reused without
binary modification by this integration's profile-400 table mapping.

| Source and destination path | Size | SHA-256 |
| --- | ---: | --- |
| `Limbus/ROM/175/35.DAT` -> `ROM/175/35.DAT` | 2,243,564 | `c0620b545407e1e62daf136936b513289c5da27a6e59622d8c4c267befca1839` |
| `Limbus/ROM3/0/103.DAT` -> `ROM3/0/103.DAT` | 7,132 | `3ab520a0d30054cabbb0d7fe8a598d3fd8634d3190e2be0c5d4e545ae1cbbc9f` |
| `Limbus/ROM3/0/104.DAT` -> `ROM3/0/104.DAT` | 7,376 | `a461c0030b9fa28d22a51514fc8fcf50d987ea940f1267d6baa3063ec150703e` |
| `Limbus/ROM3/1/75.DAT` -> `ROM3/1/75.DAT` | 1,073,024 | `a526d03d334a1772cf2ae6bc1235ae8cc1ce79197b5dbad2afcab54c07e7b30e` |
| `Limbus/ROM3/1/76.DAT` -> `ROM3/1/76.DAT` | 1,400,928 | `2746037d9c6c1d15ac254fded71705230935d73a482ed22a1884d6fca0e8c571` |
| `Limbus/ROM3/2/47.DAT` -> `ROM3/2/47.DAT` | 839,972 | `610fc7fbdad3cd25ecaa2a910833d14dae9657e94a4b0955b1a0c3d3a21f9dae` |
| `Limbus/ROM3/2/48.DAT` -> `ROM3/2/48.DAT` | 839,004 | `70a0d6ac39d50915cad2de00116c9b27423c2cf14c9fafe7f87827151a90b5a8` |
| `Limbus/ROM3/3/19.DAT` -> `ROM3/3/19.DAT` | 13,280 | `e682a13306820971a53d4f37c2de7ec0026bd7d9109cd3ac6c5b24887e26f247` |
| `Limbus/ROM3/3/20.DAT` -> `ROM3/3/20.DAT` | 11,264 | `a4019ab657eeea827f7152ac1cc552204bbe51a17a9137e1c4db17d519479d25` |
| `Limbus/ROM3/3/82.DAT` -> `ROM3/3/82.DAT` | 6,646,656 | `7b29bd7bfd29783c90d72296053804c2d2e0f5c6a4251cc690be5d5485c69065` |
| `Limbus/ROM3/5/1.DAT` -> `ROM3/5/1.DAT` | 14,180,448 | `0caa269696c4257a2a626f97a21aa3a1d0efec714445f3b28186a10fb3104f0e` |
| `XIDivert/ROM255/1/1.DAT` -> `ROM255/1/1.DAT` | 122,060 | `8654f2d7a80f7b85ec764f63667e95aafddc539d86e2f84f9dea5fb98a0755de` |
| `XIDivert/ROM255/1/2.DAT` -> `ROM255/1/2.DAT` | 107,924 | `5cdbcffc49f3f1a5a1a2c27da8e7cc12b68fc3af55cbc29ae795baa8260bbb94` |

The Era-DATs checkout also contains prepatched tables. They are historical evidence for
Phoenix's source route, not installer inputs: the installer must patch the player's
current tables instead of replacing them wholesale.

| Reference file | Size | SHA-256 |
| --- | ---: | --- |
| `XIDivert/VTABLE.DAT` | 109,701 | `ebeb8daa1ee07f2b0156d6e44a67808dc542750ca1349fd2738347da94b01948` |
| `XIDivert/FTABLE.DAT` | 219,402 | `8491c8ae98fe85cf1b2f922aa5b7368bf6181c6a0f8f475ade5a8d9960ca468e` |
| `XIDivert/divert.lua` | 47 | `a002670c9091bc443216c6f520e98851408425de95d06d27eab50d00b0625f9f` |

Era-DATs still contains `ROM255/2` through `ROM255/9` and table routes left from the
initial guild-NPC pack. They are not required by Phoenix's published
`PORT_JEUNO_2008 = 501` source contract or by this integration's allocated profile 400,
and must not be installed by this Limbus-only integration.

### July 2026 retail table audit

The local English retail client used for the real-current-client drill had the table
files below. The hashes identify this observation; they are not a permanent allowlist
for future retail clients.

| Retail file | Size | Last write | SHA-256 |
| --- | ---: | --- | --- |
| `VTABLE.DAT` | 109,701 | `2026-07-04T03:09:13.6011710-05:00` | `0fe26704ee8693656ea8510e017255fc1a92bb40d8aae2db45f9b1bdef39ede5` |
| `FTABLE.DAT` | 219,402 | `2026-07-04T04:17:38.1989459-05:00` | `c009e42c25df89286f559d0c726380a2e5b5a6273b22653f31dd7a0362791f9e` |

Direct slot inspection produced:

| Profile/resource | Index | VTABLE | FTABLE word/bytes | Resolution |
| --- | ---: | ---: | --- | --- |
| 400 event | 58281 | `0` | `0` / `00 00` | Empty |
| 400 message | 58345 | `0` | `0` / `00 00` | Empty |
| 501 event | 58382 | `0` | `0` / `00 00` | Empty |
| 501 message | 58446 | `1` | `24599` / `17 60` | `ROM/192/23.DAT` |

Profile 501 is therefore partially occupied and incompatible, even though its event
slot alone looks free. Replacing Phoenix's whole `VTABLE.DAT`/`FTABLE.DAT`, or forcing
profile 501 into the current tables, would overwrite that retail message mapping. The
safe allocation found by the same audit is profile 400, for which both required slots
are empty. Every future retail update must repeat this two-slot inspection; a prior
empty result is not a permanent reservation.

A dry run against a temporary copy of those exact retail tables changed only VTABLE
byte offsets `58281` and `58345` and FTABLE byte offsets `116562` and `116690`.
The installer owns two one-byte VTABLE entries and two two-byte FTABLE words (six bytes
total), but each FTABLE high byte was already zero in this snapshot, so only four byte
values differ. After the dry run, profile 501 remained exactly `0/0` for event data and
`1/24599` for messages.

## Activation and deactivation

### Client first

Each player machine needs the pinned Era-DATs checkout and a current, healthy retail
FFXI installation. From the server repository root, run:

```powershell
python modules/legacy_limbus/client/router.py install `
  --ffxi-root "C:\Program Files (x86)\PlayOnline\SquareEnix\FINAL FANTASY XI" `
  --pack-root "C:\path\to\Era-DATs"

python modules/legacy_limbus/client/router.py status `
  --ffxi-root "C:\Program Files (x86)\PlayOnline\SquareEnix\FINAL FANTASY XI"
```

The installer verifies every source size/hash, patches only allocated profile 400 in the current
tables, installs the 13 assets, and records original files beneath
`.legacy_limbus_router/`. A nonzero `status` result means that client must not be used
for legacy Limbus until the reported condition is resolved.

### Server second

Add `legacy_limbus/` to `modules/init.txt`, run the normal database loader, and restart
the server processes:

```powershell
python tools/dbtool.py
```

The runtime switch is the `modules/init.txt` entry. There is no second settings flag.
The SQL profile is intentionally persistent because removing a runtime module cannot
safely infer that database rollback was intended.

### Disable in reverse order

First remove or comment `legacy_limbus/` in `modules/init.txt` and restart the server.
This stops profile 400 packets. If the database also must return to the base profile,
stop all map processes, back up the database, and apply
`modules/legacy_limbus/sql/rollback/090_restore_profile.sql.rollback` explicitly.

Then restore each client:

```powershell
python modules/legacy_limbus/client/router.py uninstall `
  --ffxi-root "C:\Program Files (x86)\PlayOnline\SquareEnix\FINAL FANTASY XI"
```

Managed uninstall restores every original file from its recorded backup and removes
files that did not exist before installation. It must refuse if an installed file has
changed, because restoring a stale pre-update backup over a newer retail file would be
unsafe.

## Retail-update and compatibility risks

- XIDivert's own limitation is explicit: its tables must be repatched after every
  retail update. Installing Phoenix's complete prebuilt tables would discard unrelated
  updates; this integration instead patches the current tables in place.
- A retail update can overwrite either table or any of the 11 ordinary Limbus paths.
  `status` must detect that as unhealthy. It must never silently restore a pre-update
  backup over the updated client.
- Profile 400 is not an assigned Square Enix compatibility guarantee. It is an empty
  allocation observed in one current-client snapshot, not a permanent reservation. If
  either slot becomes nonempty with a different mapping, installation must fail closed
  rather than steal it.
- Phoenix source profile 501 is already unsafe on the audited July 2026 client because
  its message slot belongs to retail. It must remain provenance only; the server must
  not emit it and the installer must not patch it.
- A partial route (only one matching slot), a table too short for either index, a bad
  source hash, an occupied `ROM255/1/1.DAT` or `1/2.DAT`, or a missing backup must also
  fail closed.
- XIDivert documents only English strings and warns that historical DAT formats can
  crash newer clients. This pack is therefore English-client-only until separate
  language assets and in-game validation exist.
- The server cannot prove from ordinary FFXI packets that the client has these files.
  A server/client version handshake would require launcher or custom client support;
  until then, launcher-side `status` gating and an operator-supported pack revision are
  the enforceable boundary.
- Era-DATs does not publish a generative manifest for its historical binary inputs or
  entity-ID replacements. The hash-pinned binaries are reproducible as artifacts, but
  not yet reproducible from documented source DATs plus transformations.

After a retail update, the safe lifecycle is: keep the server route disabled for that
client, inspect `status`, preserve the state/backups, obtain a pack revision validated
against the new client, and inspect every path that `status` reports as changed. Once
those files are confirmed to be the new clean retail baseline, explicitly rebase and
verify the installation:

```powershell
python modules/legacy_limbus/client/router.py refresh `
  --ffxi-root "C:\Program Files (x86)\PlayOnline\SquareEnix\FINAL FANTASY XI" `
  --pack-root "C:\path\to\Era-DATs" `
  --adopt-current

python modules/legacy_limbus/client/router.py status `
  --ffxi-root "C:\Program Files (x86)\PlayOnline\SquareEnix\FINAL FANTASY XI"
```

`refresh` without `--adopt-current` lists changed managed paths and refuses to rewrite
them. The explicit flag makes those inspected files the new uninstall baseline, then
reapplies the pinned assets and profile bytes. An update that occupies profile 400
incompatibly is still rejected. Only re-enable client access after `status` is healthy
and the play checks pass. Deleting the state directory or copying Phoenix's old tables
over the update is not a safe recovery procedure.

## Acceptance checklist

### Automated table and installer checks

- [ ] Manifest validation proves the two index formulas and rejects unsafe or duplicate destinations.
- [ ] All 13 source sizes and SHA-256 hashes match the pinned Era-DATs revision before any write.
- [ ] `FTABLE.DAT` contains two bytes per `VTABLE.DAT` entry and both profile indices are in range.
- [ ] Profile 400 is empty in both slots before installation; checking only its event slot is insufficient.
- [ ] Profile 400 patches to exactly `ff/81 00` and `ff/82 00` at the offsets above.
- [ ] A binary diff proves that no other VTABLE/FTABLE bytes changed, including occupied Phoenix source-profile-501 index 58446.
- [ ] A healthy managed installation is idempotent; compatible profile slots without this installer's state record are refused as unmanaged.
- [ ] Different, occupied, or partially configured profile slots are rejected without writing.
- [ ] Missing, corrupt, or wrong-revision source assets are rejected before any client write.
- [ ] A conflicting pre-existing `ROM255/1/1.DAT` or `1/2.DAT` is rejected.
- [ ] An interrupted install rolls back all writes or leaves an explicit recoverable transaction marker.
- [ ] `status` detects a missing or modified installed file and returns nonzero.
- [ ] `status` rejects a state record whose manifest name, source commit, or route profile differs from the selected manifest.
- [ ] A clean uninstall restores byte-identical originals and deletes only newly created files.
- [ ] An uninstall after external modification fails without overwriting the modified file.
- [ ] `refresh` refuses changed managed files unless `--adopt-current` is explicit.
- [ ] Refresh adopts verified new-retail files as the uninstall baseline and reapplies the pinned pack atomically.

Disposable-client drill on 2026-07-18: profile 400 installed from the pinned Era-DATs
revision with all 13 assets verified, reported healthy, and then uninstalled. A read-only
`robocopy /MIR /L` comparison against the untouched English/US retail client examined 65,761
files and 1,028 directories and reported zero copies, mismatches, failures, or extras. The
installer-created `ROM255` tree was absent afterward. The router unit suite also verifies that
original file modification times are restored and that pre-existing destination directories
are retained. The route was then reinstalled on the disposable copy and left healthy for the
English-client play checks below; the live retail client was not modified.

### Server and packet checks

- [ ] With the module disabled, Sagheera event 310 has `EventNum = EventNum2 = 246`.
- [ ] With the module enabled, the same event has `EventNum = 246`, `EventPara = 310`, and `EventNum2 = 400`.
- [ ] No enabled or disabled server path emits Phoenix source profile 501.
- [ ] The eight Sagheera work words are unchanged by adding the text-table argument.
- [ ] Other Port Jeuno NPC events retain their ordinary zone table; profile 400 is not applied zone-wide.
- [ ] Removing the module entry and restarting prevents all subsequent profile-400 packets.

### English-client play checks

- [ ] Status is healthy immediately before launching FFXI.
- [ ] Sagheera's original menu opens repeatedly without a crash or missing text.
- [ ] Cosmo-Cleanse purchase, cooldown, Ancient Beastcoin balance, AF+1, relic+1, and chip options render and respond correctly.
- [ ] A packet capture confirms the profile-400 `0x034` fields while the visible menu comes from the historical DAT.
- [ ] At least three unrelated Port Jeuno NPCs still execute current retail events.
- [ ] Temenos and Apollyon load without a crash and have the historical geometry/collision, entity names, entry devices, portals, crates, and exit objects expected by server IDs.
- [ ] All 14 original battlefields can be entered, progressed, won, and exited with correct visible objects and messages.
- [ ] A complete uninstall returns Sagheera and both Limbus zones to the unmodified retail-client presentation.

### Update drill

- [ ] Mutating either table or one tracked DAT makes `status` unhealthy without changing any further file.
- [ ] A retail update cannot be “repaired” by restoring stale tables automatically.
- [ ] Rebase/reinstall against a new retail table pair preserves every byte except the six profile-routing bytes.
- [ ] If an updater changes unrelated table bytes but leaves the managed route bytes intact, refresh preserves the new unrelated bytes while uninstall still restores the pre-install route-slot values.
- [ ] If profile 400 becomes occupied by retail, installation stops and requires a newly assigned server/client profile.

No client pack should be called playable or update-safe until the automated checks and
English-client play checks pass. Update-safe additionally requires a successful update
drill on a copied client tree.
