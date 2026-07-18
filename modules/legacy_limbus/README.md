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
one plausible value remain unchanged.

No Square Enix DAT, extracted asset, or client hook binary belongs in this repository. A retail
client whose current DATs have removed original Limbus still needs an operator-supplied
mixed-era routing solution. Sagheera emits route profile `501` while this module is active;
that route must be configured in the client-side DAT router. Server logic and SQL can be tested
without those assets, but actual entry cutscenes and zone presentation cannot be called
client-playable until the historical DAT route is installed.

Run `python modules/legacy_limbus/tests/validate_content.py` from the repository root to check
SQL row shapes and references, entity/ID coverage, reward constants, Lua syntax, and all 14
battlefield constructors without connecting to a live game database.
