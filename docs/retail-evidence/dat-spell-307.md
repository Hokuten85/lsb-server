# Cait Sith summoning cost

Spell 307 has a base cost of **5 MP**. The client table and two separately maintained wiki pages agree on this field. The data change adds only `mp_cost` to the existing summoning spell. Cast time, recast time, avatar upkeep and Blood Pact costs are outside this comparison.

## Client observation

The pinned client spell table, logical DAT 81, has 1,024 decoded records. Record index 307 contains 5 in the unsigned 16-bit little-endian MP field. The field begins at byte 10 of the 100-byte decoded record, byte 30,710 relative to the decoded table. These offsets use zero-based indexing. The client file SHA-256 is `cea25d834e122d1d4caa38a044cb4f68a4085129b7732edd6df19a02817d5d16`.

The numeric snapshot uses XiDatTool revision `e6d351f3076593da75688a0985ddca4022be6874`. In `spells.json`, JSON pointer `/records/307/mp_cost` selects the digit at byte 46,900. Its adjacent record index must equal 307. The snapshot file SHA-256 is `e3a9d5e144d18b20d23e96aa0fbf44def6f72dadcc6fbb38f6053903935f3ca7`. The comparison retains the MP value without scaling at `fields-81.ndjson` line 2,144 and `differences.ndjson` line 83.

## Corroboration

The following lines use one-based numbering in the verified revision bodies. Offsets identify the single numeric digit using zero-based UTF-8 bytes and UTF-16 code units. Both units give the same offsets here.

| Page and revision | Field | Line | Offset | Body SHA-256 |
| --- | --- | --- | --- | --- |
| [BG-Wiki, Cait Sith (Avatar), page 109765, revision 785213](https://www.bg-wiki.com/ffxi/Cait_Sith_%28Avatar%29?oldid=785213) | Summoning cost in MP | 21 | 676 | `136adf3656ee20144c458a02654021eb8fdbaadd4a1af67d04f359c9868f2aef` |
| [FFXIclopedia, Cait Sith, page 205308, revision 1716439](https://ffxiclopedia.fandom.com/wiki/Cait_Sith?oldid=1716439) | Spell MP | 8 | 251 | `b61e06b979bfafe41949b95c7e8beeb59eaab88b6f951170722aed707e9762c9` |

The BG-Wiki value has an MP suffix and a trailing HTML comment. The archived release lists an older revision, 689107, as history. This comparison uses the frozen catalog's revision 785213. The wiki pages disagree on timing. Neither page measures the net expenditure of a particular cast.

## Server effect

At [the reviewed baseline](https://github.com/Hokuten85/lsb-server/tree/92346407234553008ce2ffd4ad99a118da49493d), `data/spells.yaml` line 5,390 starts the level-one Summoner declaration. It omits the cost. The spell dataset loader defaults that omission to zero in `src/map/data/datasets/spells/dataset.cpp` line 174. The historical fork SQL also stored zero.

- `src/map/spell.cpp` lines 189–192 and 558 include summoning in MP-bearing spells and transfer the loaded cost.
- `src/map/utils/battleutils.cpp` lines 5,679–5,777 calculate the base and modified cost and apply the affordability check.
- `src/map/ai/states/magic_state.cpp` lines 467–518 check available MP and spend it on completion through `src/map/entities/battle_entity.cpp` line 2,401. The spell script delegates to the standard summon handler.

An eligible player without modifiers or exemptions therefore needs 5 MP for the ordinary spell-cost check. Flags, statuses and modifiers can change expenditure. The native dataset regression in `src/test/tests/data/spells_dataset_tests.cpp` checks the spell group, job level and loaded base cost. It does not simulate a cast.

## Replay pins

| Input | SHA-256 |
| --- | --- |
| Monthly review manifest | `1f1a9261553fedac9b8cb1167f28355a06faff04d5df180ca9f42840442ee298` |
| Client receipt | `ee952299da860a3b45c14f41ace54ef7620c5f1dcdd869bc443d9fc8ae4e7dcf` |
| Client comparison summary | `d4321e69859f7dee986ed50ebbf1fef4403e8cce43661da4948b2edd357736b7` |
| Spell field observations | `4d746f36503568b96f6b3fbee082a25f0feab767cff56b5d27689ef8a60666df` |
| Difference queue | `59fbefbce109368f4519d2843e4caf2a903aac4429df88599e7e42b5c086be9e` |
| Frozen wiki catalog | `a857496dfc33a4ad507cb2a59fe10a09aea7b5409f14a897cc6ded1c375392b6` |
