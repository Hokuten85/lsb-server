# Legacy level-75 Limbus profile

**Disabled by default.** The historical Apollyon and Temenos tables have
been converted to native YAML patches in `data/`. Keep the module selector
commented out. The bootstrap leaves both `enabled` and `serverGameplayReady`
false. The ten `*.sql.legacy` files and the rollback procedure are historical
inputs. Never import them as a deployment step.

## Native conversion

| Archive | Native representation |
| --- | --- |
| 010 species | Ecosystem additions and historical variants. Resolve species names before using native IDs. |
| 014, 015, 016 lists and actions | 24 spell lists, 34 skill lists, two skill definitions. Shared timing changes stay in `reference/`. |
| 020 pools, 030 groups | 179 source pools and 217 zone templates. Unreferenced pool 10593 stays in the archive. |
| 025 rewards | 49 independent rolls across 16 lists, attached to the owning templates. List 2861 covers 17 groups and 39 spawns. |
| 040 mob slots | 531 placed mobs and six unplaced script reservations. A null deletes an inherited field or slot. |
| 050 NPCs | 193 NPCs including 72 doors. The patch also removes the 193 current mob slots with those IDs. |
| 090 swap and rollback | The native module loader combines the selected patches with core data. The core zone files are unchanged. |

The SQL loader at `38d04f84e3` excluded all-zero coordinates when placing
actors and kept them for ID lookup. The six Apollyon reservations have
neither a position nor an inherited region. The patch retains the other
103 Temenos and 313 Apollyon mob slots. For 45 Temenos and 13 Apollyon
doors the same client door ID occurs at a different NPC slot. Only the
optional profile removes the current slot after verifying the historical
door ID, script and position. All unrelated NPCs survive the merge.

The pre-renumbering family table at `5539d8c8fb` identifies Moblin 184,
which now maps to species 127. Resistance inputs come from `049c167029`.
The original Limbus membership snapshot at `b1f50aa4ae` keeps the Orc
abilities on list 334. Later data reused that number for a fly. The
converter gives shared and high-numbered lists separate native IDs where
needed and resolves their references by name.

## Offline validation

Use a local Git clone with the revisions above, Python 3.11 or newer,
the repository's Python requirements and a current build of
`xi_data_schema`. Code generation reads top-level module enums even when
the module is disabled. After updating data in an existing build, run
`python -m tools.codegen build` before the incremental build. The
native verifier reads one explicit folder independently of `modules/init.txt`.

```sh
python tools/build.py --target xi_data_schema
# Run the resulting xi_data_schema executable from the repository root.
xi_data_schema --verify-data
xi_data_schema --module-data modules/legacy_limbus/data
python -B modules/legacy_limbus/migration/extract_profiles.py --repo .
python -B modules/legacy_limbus/migration/replay.py
python -B modules/legacy_limbus/migration/test_archive.py
python -B modules/legacy_limbus/migration/test_mobs.py
python -B modules/legacy_limbus/migration/test_lists.py --repo . --module modules/legacy_limbus
python -B -m unittest discover -s modules/legacy_limbus/tests
python -B modules/legacy_limbus/tests/validate_content.py
```

The replay checks every generated document. Pass `--output` with a new
directory outside the repository to generate review copies. Lua 5.1 and
luac on PATH enable the mocked behavior and syntax checks. These commands
do not run SQL, start a server or install client data.

## Before any activation

- Verify portals and doors on the client, especially the Apollyon doors
  with a half-unit change in height. Review shared script names on
  surviving actors. A matching name alone cannot identify a door.
- Historical detection bit 8 was unused. The archived behavior bit 16
  and mob type bit 64 have no named native equivalent. The converter
  reports these and the 136 legacy pool flag values ignored by the old
  loader. Stun and gravity ranks absent from the authored table use zero.
- Review the 26 ready-time entries in `reference/mob_skills.yaml` and
  shared animation locks separately. The shared settings affect other
  zones. The two restored actions retain current native animation locks.
- Verify entry, actor placement, battles, rewards and client routing in
  isolation before deployment. Passing offline checks does not establish
  gameplay or client compatibility.

## Historical scope and evidence

The following evidence describes the former implementation and its
assumptions. It does not describe live zone behavior.

The archived battlefields were SW, NW, SE, NE, Central, and CS Apollyon; the Northern,
Eastern, and Western Temenos towers; Central Temenos floors 1-4; and the Central Temenos
basement. The implementation covered Cosmo-Cleanse/card requirements, chip trades, alliance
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
Proto-Ultima profile, and other encounter-specific timings remain module-owned. The archived activation
SQL preserved every displaced base timing in a module backup table, and the explicit rollback
was intended to restore those values. Short preparations whose packet-clock intervals still admit more than
one plausible value normally remain unchanged. The owner-approved historical-module exceptions
are Howl at a packet-constrained, community-baseline-provisional 500 ms and Ice Roar at a
one-capture, packet-constrained provisional 3000 ms; neither is claimed as packet-exact.

Central Temenos Basement Aerns use the packet-constrained 10-second revival delay and the
wiki-seeded maximum of three reraises while retaining the shared 40% continuation roll. Their
base drop-list coin, up to three guaranteed reraise coins, and at most one optional module
roll produce the packet-supported four-coin cap. The optional roll uses LSB's ordinary TH-adjusted
loot path once at a provisional 10% base rate; captures prove the structure, not that exact rate.
