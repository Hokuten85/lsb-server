# Legacy level-75 Limbus module

This module restores the original Chains of Promathia-era Apollyon and Temenos system. It
contains complete battlefield registration, entry NPCs, floor progression, mob mechanics,
portals, item/time/recovery crates, linked-crate rules, boss crates, and reward tables for
all 14 original areas.

## Activation

`modules/init.txt` is the only runtime switch. The module is enabled when it contains:

```text
legacy_limbus/
```

There is no second settings flag and no compiled runtime database gate. The Lua bootstrap
sets the module-active state before battlefield containers and zone scripts are loaded.

### Install the required client route

Each player must install the historical client assets before the server module is enabled for
them. No Square Enix DAT is stored in this repository. The managed installer consumes the
hash-pinned Phoenix Era-DATs revision, patches only the current-client allocation profile 400
into that player's lookup tables, and backs up every file it replaces. Phoenix used source
profile 501, but that slot is occupied in the audited July 2026 English retail tables and is
provenance only.

Obtain the pinned pack and check out its audited revision:

```powershell
git clone https://github.com/phoenixffxi/Era-DATs.git C:\path\to\Era-DATs
git -C C:\path\to\Era-DATs checkout 3a9eece69dd801f9fd90ec3d02bc9a9a628aec3b
```

Install and verify it from an elevated shell when FFXI is beneath `Program Files`:

```powershell
python modules/legacy_limbus/client/router.py install `
  --ffxi-root "C:\Program Files (x86)\PlayOnline\SquareEnix\FINAL FANTASY XI" `
  --pack-root "C:\path\to\Era-DATs"

python modules/legacy_limbus/client/router.py status `
  --ffxi-root "C:\Program Files (x86)\PlayOnline\SquareEnix\FINAL FANTASY XI"
```

`status` returns success only for a complete, hash-matching managed installation. The installer
refuses bad pack hashes, occupied or partially configured profile slots, malformed client tables,
and conflicting `ROM255` files. It never copies Phoenix's version-specific complete lookup tables
over the player's client.

### Enable the server module

Run `python tools/dbtool.py` through the normal server database workflow after enabling the
module. dbtool discovers these ten module SQL files and executes them after the base schema:

1. `sql/activate/010_mob_species_system.sql`
2. `sql/activate/014_mob_spell_lists.sql`
3. `sql/activate/015_mob_skill_lists.sql`
4. `sql/activate/016_mob_skills.sql`
5. `sql/activate/020_mob_pools.sql`
6. `sql/activate/025_mob_droplist.sql`
7. `sql/activate/030_mob_groups.sql`
8. `sql/activate/040_mob_spawn_points.sql`
9. `sql/activate/050_npc_list.sql`
10. `sql/activate/090_swap_profile.sql`

The species, pool, group, spawn, and NPC files populate staging tables. The drop-list file
installs module-owned Ancient Beastcoin rolls, and the last file backs up colliding base rows and
installs 23 species, 179 pools, 217 groups, 537 mob/crate spawns, and 193 NPC rows. A completed
install is idempotent, so later dbtool runs leave the original backup intact. If a database
failure interrupts the non-transactional entity swap, the install state fails closed and
requires rollback before dbtool is run again.

The swap also treats mob and NPC IDs as one runtime namespace. It backs up and removes a
current-era mob whose ID is reused by a legacy NPC (and the inverse) before loading the selected
profile, preventing the later-loaded entity from silently shadowing the intended one.

Module-owned spell profiles reserve IDs `4920` through `4939`. This range fits the base
`mob_pools.spellList` column and the map runtime's exclusive `5000` spell-list limit. Module-owned
drop lists reserve `4990` through `4999`, also below the runtime's exclusive `5000` drop-list
limit. Descriptive spell-list labels stay within the base `mob_spell_lists.spell_list_name`
30-character limit. The content validator enforces these schema/runtime boundaries and rejects
collisions with base SQL before dbtool is run.

## Deactivation and rollback

Removing or commenting `legacy_limbus/` in `modules/init.txt` disables all legacy battlefield,
entry-NPC, and zone-trigger registration on the next restart. SQL changes are intentionally
not reversed merely by editing the module list.

To restore the replaced base rows, stop every map process, remove the module from `init.txt`,
back up the database, then apply:

```text
modules/legacy_limbus/sql/rollback/090_restore_profile.sql.rollback
```

The rollback suffix is intentional. dbtool recursively imports every `.sql` file beneath an
enabled module, so the rollback must not have a `.sql` extension. It removes the staged legacy
rows, restores every colliding row captured during activation, and drops the module's staging,
backup, and install-state tables.

After the server no longer emits profile 400, restore a managed client with:

```powershell
python modules/legacy_limbus/client/router.py uninstall `
  --ffxi-root "C:\Program Files (x86)\PlayOnline\SquareEnix\FINAL FANTASY XI"
```

If a retail update changes managed files, `status` becomes unhealthy and ordinary uninstall
fails closed instead of restoring stale pre-update backups. After confirming those changes came
from a completed retail update, rebase onto them explicitly and verify again:

```powershell
python modules/legacy_limbus/client/router.py refresh `
  --adopt-current `
  --ffxi-root "C:\Program Files (x86)\PlayOnline\SquareEnix\FINAL FANTASY XI" `
  --pack-root "C:\path\to\Era-DATs"

python modules/legacy_limbus/client/router.py status `
  --ffxi-root "C:\Program Files (x86)\PlayOnline\SquareEnix\FINAL FANTASY XI"
```

Refresh preserves unrelated retail changes, reapplies the six profile-routing bytes and pinned
assets, and makes the adopted retail files the new rollback baseline. Do not use
`--adopt-current` for unexplained file drift.

## Gameplay coverage

The registered battlefields are SW, NW, SE, NE, Central, and CS Apollyon; the Northern,
Eastern, and Western Temenos towers; Central Temenos floors 1-4; and the Central Temenos
basement. The implementation includes Cosmo-Cleanse/card requirements, chip trades, alliance
entry, occupancy timers, floor gates and teleporters, randomized crates, recovery and time
extensions, Ancient Beastcoin/AF-upgrade material loot, advanced-area chips, Proto-Omega,
Proto-Ultima, and their Homam/Nashira component rewards.

## Evidence and client assets

The implementation is based on LandSandBoat's preserved historical Limbus tree, the playable
local restoration derived from pinned Phoenix work, historical packet captures, and community
documentation. Useful behavior guidance includes BG Wiki's
[Original Limbus overview](https://www.bg-wiki.com/index.php?title=Category:Limbus/Original&oldid=749871)
and FFXIclopedia's [Limbus archive](https://ffxiclopedia.fandom.com/wiki/Limbus/Archive). Wiki
claims guide test cases; packet captures and reproducible server behavior remain the standard
for exact event parameters, message IDs, probabilities, and timing.

### Pinned evidence index

Comments in pre-existing LSB scripts refer here so that the source stays readable while retaining
the exact evidence boundary:

- Historical implementation baseline: Phoenix commit
  `af44cb241ee3a7693881482e3eb3eab8d57e7f84`, audited against LSB baseline
  `34a92a55ff383c37ccd00c2abba7c21c0b3c1b84`. This is implementation guidance, not retail proof.
- Original-era community baseline: archived BG Wiki Original Limbus revision `749871` and the
  FFXIclopedia Limbus archive linked above. These are provisional where packets do not validate the
  exact value.
- Mechanical source audit: `legacy-limbus-source-audit-v1.1-20260716.json`, SHA-256
  `44d5505741c55ffd67a756fbc6da156c568a02a3eb14a7341ee380298c7fcd45`.
- Entry event audit: `legacy-limbus-entry-event-analysis-v1-20260716.json`, SHA-256
  `184706344d0ac0c72af7c068570330e69ad023de289232399446f6c750818d5a`.
- Win event audit: `legacy-limbus-win-event-analysis-v1-20260716.json`, SHA-256
  `5bc854131873c96eb311f075219e09078232abd5a570c129bc0bb40fa3272e67`.
- Reward audits: `legacy-limbus-central-temenos-4th-crates-fixed-v2-20260716.json` SHA-256
  `000e89a45b83a9e828f5ed7a3de35f1ff9d5254015fb62c4dbef41e3c359fde5`;
  `legacy-limbus-proto-ultima-fixed-v2-20260716.json` SHA-256
  `2a439d6ace3921fbf238ff6b8a2729d1483f7e8d805a34896663f1baab482e83`;
  `legacy-limbus-final-crates-fixed-v3-20260716.json` SHA-256
  `9adf0770c381eea90682ae944a793aa03f12eea2c3f5e1558a3f4a5353762070`; and
  `legacy-limbus-item-crates-fixed-v7-20260716.json` SHA-256
  `51b2e3710b3617845cf810562245a40b4fa9e50a9a3de89b707d78cc3f8539f4`.
- Mob/drop audit: `legacy-limbus-mob-coin-drops-v12-20260716.json`, SHA-256
  `1a0952ce3b77dd8e16e389f879f861e435f18935c65c921b980872d82ee1c2b0`.
- Combat availability audit: `legacy-limbus-mob-skills-v8-20260717.json`, SHA-256
  `f7edc6b4a33e742ce1b8f11231e5dd9f5066af064a75687addf589ede83825df`.
- Final combat/timing audit: `legacy-limbus-mob-actions-v18-20260717.json`, SHA-256
  `ae54963e9045880577fd977412823e3218c3f6c00015f3045f389a2f12bd2d70`.
- Cross-zone timing control: `mob-skill-preparation-controls-v2-20260717.json`, SHA-256
  `5b24d1329443c822d591c5025303c354ac539faf77daa9591e0bd83a8935672b`.
- Central Basement Aern Reraise analysis/claim/options: SHA-256
  `3bcb4a661dd56a568344066cf7ecdb5b60d63cb80c434e774974705f6bf2b53d`,
  `b04e80136fc6c53a832da53562ee61af4d5d699be2c8cbcba0e3065efb63edbc`, and
  `a82bc3ef748c1e04be573b0079a0c0187a5701a60cbb2ff6aef7e9680e1881d6`.
- Central Basement Aern coin analysis/claim/options: SHA-256
  `1bb0a21ac755f58bb4ab31bf76d313b8c37947af3793e1052915ad1d04a069f0`,
  `3fc9f679ab162115b27b16efec4f262ee28c4b3c6ec89930543c08a0aa322392`, and
  `dbe0cbe057da5bf3536d72f5870ba4575e25a9f827bd38b9bbd5afbd72e80bb7`.
- Howl timing claim/options: SHA-256
  `29d44378e950ff2ef98a552561f815bb794e730f5cb8f3ca2498166454928ddb` and
  `1f3a7198028f093299aa9e82925de7f0ac96f736a8add08ceaa049713bdcc457`.
- Ice Roar timing claim/options/provisional plan: SHA-256
  `511ce4fb5b7c916d36e397c16191662e976ec4200fd6513d778e317f07bc66aa`,
  `e6e9b73de6235ebeee5338d3842a0880b0e488f7aec0e92b32c2efad76f8d112`, and
  `235b76ace18849a73ade63683e77c86ed090c7d260717d2ef6089a46a9faff01`.

When changing a pre-existing LSB script, keep a concise comment beside the changed behavior that
names the applicable item above and its evidence class (`packet-observed`, `wiki-baseline-provisional`,
or `historical-implementation-baseline`). Do not describe a Phoenix or wiki-derived value as retail
packet proof.

The entry NPC event-update payload is packet-validated at its first work word: historical
captures show `0x05C` word 0 carrying zone `38` for Sentinel Column and zone `37` for the
Scanning Device. The module sends those zone IDs rather than the inherited zero placeholder;
the remaining occupancy/timer words stay under evidence review.

Sentinel Column event `221` also now includes all six Apollyon battlefield-state values in
the initial menu packet. Captures show the ordinary-entry mask in word 0 followed by those
six values; the inherited script previously sent only the mask until a client update.

The original win event is also packet-validated: event `32001` word 2 carries the remaining
battlefield time in seconds. The Limbus lifecycle override now supplies that value alongside
the already-correct exit location, zone, and zero-based battlefield area.

BG Wiki's [current Limbus category](https://www.bg-wiki.com/ffxi/Category:Limbus) describes the
2025 replacement and is not used as evidence for level-75 mechanics.

The combat profile is also packet-audited. Across 26 historical Discord artifacts, 22,040
mob-authored action packets now have no observed spell completion outside the pinned SQL and
runtime Lua spell profiles. Reused Yagudo, Kindred, and Aern elemental-pet entities choose a
matching model and module-owned elemental spell list on every spawn. The eligible sets follow
historical community rosters except that Temenos captures directly establish Earth magic for
Aern pets; that zone-specific packet evidence takes precedence over the usual six-element list.
The captures establish eligible elements but not their selection probabilities, so the current
uniform selection remains provisional pending model-bearing summon trials.

Packet target counts additionally correct Hypnosis to conal targeting and Chemical Bomb and
Target Analysis to radial AoE. Multiple packet targets disprove the former single-target SQL
rows; the captures do not by themselves establish an exact radius.

Same-actor mob-skill start and finish actions are also timed against the monotonic millisecond
clock carried by surrounding outgoing client-position packets. Repeated observations from two
or more independent artifacts correct preparation rows while the module is installed. A
corpus-wide control pass separates content-specific behavior from shared skill behavior:
Shoulder Attack, Feather Storm, Double Kick, Sweep, Lodesong, Wing Thrust, and Vorpal Blade
agree across non-Limbus zones and are corrected in base SQL, while the rage pair, Ore Toss,
Proto-Ultima profile, and other encounter-specific timings remain module-owned. The activation
SQL preserves every displaced base timing in a module backup table, and the explicit rollback
restores those values. Short preparations whose packet-clock intervals still admit more than
one plausible value normally remain unchanged. The owner-approved historical-module exceptions
are Howl at a packet-constrained, community-baseline-provisional 500 ms and Ice Roar at a
one-capture, packet-constrained provisional 3000 ms; neither is claimed as packet-exact.

Central Temenos Basement Aerns use the packet-constrained 10-second revival delay and the
wiki-seeded maximum of three reraises while retaining the shared 40% continuation roll. Their
base drop-list coin, up to three guaranteed reraise coins, and at most one optional module
roll produce the packet-supported four-coin cap. The optional roll uses LSB's ordinary TH-adjusted
loot path once at a provisional 10% base rate; captures prove the structure, not that exact rate.

No Square Enix DAT, extracted asset, or client hook binary belongs in this repository. Sagheera
emits named XIDivert route profile `400` while this module is active. Phoenix's original profile
`501` remains recorded as source provenance but is never written into a current client. The
managed client tool and hash manifest live in `modules/legacy_limbus/client/`; the external
historical assets remain a per-client prerequisite. See `client/INTEGRATION_AUDIT.md` for the
exact lookup formulas, pinned asset hashes, update risks, and English-client play acceptance
checklist.

Run `python modules/legacy_limbus/tests/validate_content.py` from the repository root to check
SQL row shapes and references, entity/ID coverage, reward constants, Lua syntax, and all 14
battlefield constructors without connecting to a live game database.
