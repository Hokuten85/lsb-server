# Armor account flags

The English and Japanese client records for 24305, 24306 and 24307
give `0x0000F850`. The base YAML gave `0x0000F840`. The only difference
is `can_send_account`, bit 4 in the [native enum](https://github.com/Hokuten85/lsb-server/blob/edf3d1ca0ea506ab6014181f0f79b66f5e824724/data/enums/item_flag.yaml#L3-L28).
Retain `no_delivery` and all other bits. No upper native bits are set.

Square Enix lists Reciente Coselete, Mirce Wardecors and Noble Redingote
under Resolved Issues in the [August 12, 2026 update](https://forum.square-enix.com/ffxi/threads/64574-August-12-2026-%28JST%29-Version-Update).
This notice gives historical context. It does not determine the current
bits or establish a transfer.

## DAT-derived evidence

Each table contains 5,632 records of 5,120 bytes. Match the little-endian
unsigned 32-bit ID at +0 against 23040 plus the zero-based ordinal.
The [armor header](https://github.com/xi-client/xi-dats/blob/0370e39f396970c0e663a6faf19c6875c965bf5c/Formats/ItemInfo.md#L1765-L1795) is 48 bytes and matches across
languages. Read the [flag word](https://github.com/xi-client/xi-dats/blob/0370e39f396970c0e663a6faf19c6875c965bf5c/Formats/ItemInfo.md#L512-L534) at +4 as a decoded
little-endian uint32. Absolute offsets below are in bytes from zero.

| Original YAML | Ordinal | Record offset | Flag offset |
| --- | ---: | ---: | ---: |
| [24305](https://github.com/Hokuten85/lsb-server/blob/edf3d1ca0ea506ab6014181f0f79b66f5e824724/data/items.yaml#L309091-L309095) | 1265 | 6476800 | 6476804 |
| [24306](https://github.com/Hokuten85/lsb-server/blob/edf3d1ca0ea506ab6014181f0f79b66f5e824724/data/items.yaml#L309102-L309106) | 1266 | 6481920 | 6481924 |
| [24307](https://github.com/Hokuten85/lsb-server/blob/edf3d1ca0ea506ab6014181f0f79b66f5e824724/data/items.yaml#L309113-L309117) | 1267 | 6487040 | 6487044 |

English logical table 55668 has SHA-256 `80aab8379048ff487aacbb3254f4655727ed50d59627b42c83ef9a35a32ec68c`.
Japanese logical table 55548 has SHA-256 `c9eb68ed50460d6a32bcd92cf9f3ae5305fb05389e815e550ccc5d4eb0c2b732`.

### Item 24305

- English record SHA-256 `6f6e2b8b8c7d99154cb8954a114b31b7e72c24a5ed317d4eeb12f7b8826ef163`
- Japanese record SHA-256 `e9c0b15f52f7ed755060b7db5857169466b23555ccc1a979b60f5b4b25716a4f`
- Decoded header SHA-256 `0177581ded49bb45f3c52f1d9b9c7995891a7121f63a85d952eff5bb0530b6c9`
- Original flag line SHA-256 `4e3c046c9e0f188e2fc7f4ec225cf0c33640a607a1da97c2935467174d6cfa42`
- Observation citation SHA-256 `407ec85df417bd3f6fff872fa360b9e2f0615ebb1fcb86009f4e3a508954aadf`

### Item 24306

- English record SHA-256 `bebe0488d0770a1348291fe124017a0d99232ffe4951e38875faee540dbe0c88`
- Japanese record SHA-256 `815e51a03589c82485053eaa5b26292fc3a90fcef4cfec2289aefb1a99290182`
- Decoded header SHA-256 `900c8180b696cc0411cffec903f46952a86854b7a0115faaf5513c5499c3c156`
- Original flag line SHA-256 `4e3c046c9e0f188e2fc7f4ec225cf0c33640a607a1da97c2935467174d6cfa42`
- Observation citation SHA-256 `4e9204910fccbf7911cbbac7bff9d06a6b9b7ceec0d15ee346a02eedfb755282`

### Item 24307

- English record SHA-256 `e100fa5916f284d303549454bc857905121140ad4e84eac411fa20cf751a2e62`
- Japanese record SHA-256 `f94f338a8f1acb3bcd22bae12ea42701daab3fd0d25066907fc42450c119cc6d`
- Decoded header SHA-256 `59e517835b088aaaced4bcf2663f6fb87f88cb093932824db56596eb8b586aff`
- Original flag line SHA-256 `4e3c046c9e0f188e2fc7f4ec225cf0c33640a607a1da97c2935467174d6cfa42`
- Observation citation SHA-256 `ff2b601dbfeff6f89ad2e7542872c6cbe8789841e9fb45242712e8458b14a212`

## Reproduction

US build `30261204_0`, monthly review 16 at `edf3d1ca0ea506ab6014181f0f79b66f5e824724`.
Review manifest SHA-256 `0a9faf6d3baa0ad0cdd575d5ddd4131c6686ee4cc41c78c92f45cd37588dd8d7`, client receipt SHA-256
`09ffbf06efde192b471b3d2d9bca0b13e4c319a45b57a49ba596fdc1d1596237`, snapshot SHA-256 `461431f008796fec98489e6847acaf669aa82df4982c912909fd9268df01f9c9`.
Mapping revision `a8e38f1861f6d36f7c84d0f35daebab8e1752f9f`, parser revision `e6d351f3076593da75688a0985ddca4022be6874`.

The monthly projection verifies the English numeric context. The separate
bilingual armor comparison supplies the flags. Its manifest SHA-256 was
`57a947165b9274f82b8a37f9671787927b5890b458e76f8fb1df64979ea62b45` and its first read observation SHA-256 was `7ac512d2d1cf388f87d784b4b0a9d73fa45c06c83364c8bbb5a9f755ebde9847`.
Verify these records and the source blob `1c1be0ac0bf8cf5d1cedf3c0ea3821c8190cd86e`.

## Regression boundary

The [loader](https://github.com/Hokuten85/lsb-server/blob/edf3d1ca0ea506ab6014181f0f79b66f5e824724/src/map/data/datasets/items/dataset.cpp#L307-L318)
uses the [enum resolver](https://github.com/Hokuten85/lsb-server/blob/edf3d1ca0ea506ab6014181f0f79b66f5e824724/src/map/data/yaml/enum_token.h#L80-L100).
Run `[data][item]` on both versions. The [dataset regression](../../src/test/tests/data/items_dataset_tests.cpp)
checks all six full words. Only the three targets should change. Keep 24304
at `0x0000F840` and 24308 and 24309 at `0x0000F850`. The regression tests
stored flags only. It does not test delivery, equipment effects or access.
