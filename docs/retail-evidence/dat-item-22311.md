# Prophetica item flags

Item 22311 uses the [ammunition slot](https://github.com/Hokuten85/lsb-server/blob/93506e774f782b03eb73e2abe3ba7e4b8df59f28/data/items.yaml#L283131-L283141).
Its stored flag word changes from `0x0000F840` to `0x0000F850`. The only
difference is bit 4, `can_send_account`. Keep `no_delivery` and every other bit.
The [native flag definitions](https://github.com/Hokuten85/lsb-server/blob/93506e774f782b03eb73e2abe3ba7e4b8df59f28/data/enums/item_flag.yaml#L3-L28)
reserve the upper 16 bits for server policy. Both upper words are zero here.

## DAT-derived evidence

Read the [item flags](https://github.com/xi-client/xi-dats/blob/0370e39f396970c0e663a6faf19c6875c965bf5c/Formats/ItemInfo.md#L512-L534) as a little-endian 32-bit mask at
record offset +4. Match the 32-bit item ID at +0 before comparing. Both weapon
tables have 6,656 entries of 5,120 bytes. Zero-based ordinal 5927
starts at file offset 30346240 bytes. The two decoded 60-byte headers
share SHA-256 `586d9bd880001d83831c749a4c4b209fb941480f8bba976325d50c184217dded`.

| Logical table | Table SHA-256 | Original record SHA-256 |
| --- | --- | --- |
| 75 English | `7f5c3ae96c06259fbfff7c44bac0ee572b076ff6e32ea55735253468bb36851e` | `a6fdcd52b24cb4e90f471d1d7ff1f5cfdffc5eb343da30e75523ccfbf19be097` |
| 6 Japanese | `c8a848162235238f2148706699d34f33c6929fc40bb7058eefc7ee4877cbcada` | `3d5ca0642b368c1fd2a2ba4698052c462cded232248c899d6d82ad4e64f59d1c` |

The parser revision was `e6d351f3076593da75688a0985ddca4022be6874`,
the snapshot mapping was `a8e38f1861f6d36f7c84d0f35daebab8e1752f9f` and
the [layout reference](https://github.com/xi-client/xi-dats/blob/0370e39f396970c0e663a6faf19c6875c965bf5c/Formats/ItemInfo.md#L522) was `0370e39f396970c0e663a6faf19c6875c965bf5c`.
The current and previous monthly comparisons share snapshot SHA-256
`461431f008796fec98489e6847acaf669aa82df4982c912909fd9268df01f9c9` and weapon field ledger SHA-256
`54ba223e4011382bf974a66f2aed00ccfd38c130876a949f7811bb27f37a13b5`. The monthly ledger checks numeric context.
The bilingual ammunition scan supplies the extra flag comparison.

| Baseline | Monthly manifest SHA-256 | Client receipt SHA-256 |
| --- | --- | --- |
| `93506e774f782b03eb73e2abe3ba7e4b8df59f28` | `ce6067e4960895dad3f9b0f84bfafddd15e68ddd26d5e50b105e57f6556a2cde` | `9ca38a811bd2c0fdd2c482a1537ffd8d6b3a9fdd0464f2b38cd49064471c490e` |
| `74dc5115fd5845fbb81a33dc6dfa015840fdbcfc` | `482ebe389bd2b7865d6495c9745904e36ba8618a4202ee424f880f1712dd7eb9` | `598f1971083db5ca085e600ead67101e47dc3fa8c2b92b1a5125aea3d10ea703` |

The scan at the previous baseline has manifest SHA-256 `f69a15c37f9174eda9c4c49eac29a900639af94ea22a9328a79b2a7f79e84d3f`
and item citation SHA-256 `0984ee976a0a154c59a14ef0c8f9aa5b6b3f6064b18be6ea46ce3ceed0d964b6`. Its numeric comparison
reproduces the earlier ledger bound by manifest SHA-256 `3404ea8cbe3c5511f5ae1dbb83ef04a11808eecf45c22c986ff8d214d6f27176`.
For this baseline verify the same installed table and record hashes, the same
items blob `1d9911a46eb3f596d3826767843381b705e6e3d5`, and unchanged native calibration files.
The previous flag line SHA-256 is `4e3c046c9e0f188e2fc7f4ec225cf0c33640a607a1da97c2935467174d6cfa42`.

## Scope of the check

The [item loader](https://github.com/Hokuten85/lsb-server/blob/93506e774f782b03eb73e2abe3ba7e4b8df59f28/src/map/data/datasets/items/dataset.cpp#L307-L318)
combines declared flags using the [enum resolver](https://github.com/Hokuten85/lsb-server/blob/93506e774f782b03eb73e2abe3ba7e4b8df59f28/src/map/data/yaml/enum_token.h#L80-L100).
The [dataset test](../../src/test/tests/data/items_dataset_tests.cpp) checks all 32 bits, level 99 and the ammo
slot. Item 18165 retains `0x0000F840` and item 18166 retains `0x0000F850`.
Run the native `[data][item]` cases against the original and corrected data.
Only the target flag assertion should change. This comparison establishes
no delivery outcome, equip effect, acquisition rule or combat behavior.
