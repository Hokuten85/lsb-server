# Latria Sash base modifiers

Item 26324 is a level 99 waist piece. Only the following
unconditional [integer modifiers](../../data/enums/mod.yaml) change.
The original items blob is `8b698402a3daac4e9a4cdddc5e8a33f21eb1bd8e`.

| Declaration | Previous | Client | Static proof SHA-256 |
| --- | ---: | ---: | --- |
| [`equipment.mods.agi`](https://github.com/Hokuten85/lsb-server/blob/892d6840c797abebd5de26f99cd4b04c1a84ea9f/data/items.yaml#L322373) | 7 | 5 | `2f55084af948270d4961d325189fc5479e979afe826197d292f398e43d25249b` |
| [`equipment.mods.dex`](https://github.com/Hokuten85/lsb-server/blob/892d6840c797abebd5de26f99cd4b04c1a84ea9f/data/items.yaml#L322371) | 7 | 5 | `19cd8c22989a704e166b81cccfa3e0461c75b68da9bcdb0adf68a5fb6e1279e6` |
| [`equipment.mods.mnd`](https://github.com/Hokuten85/lsb-server/blob/892d6840c797abebd5de26f99cd4b04c1a84ea9f/data/items.yaml#L322375) | 7 | 5 | `5b745cc9f05f9cb09a2aaf4d4e167d85901062ed1c442fd3c760e1ee848f8a73` |

## DAT-derived evidence

Read [ItemInfo](https://github.com/xi-client/xi-dats/blob/a8e38f1861f6d36f7c84d0f35daebab8e1752f9f/Formats/ItemInfo.md)
record 3284 at file offset 0x1009000, stride 5120.
Match item ID 26324, slot mask 0x400 and level 99. The signed
values are printed in both description fields. Token offsets below
are byte offsets within each decoded record. Each token hash
covers the exact matched bytes.

| Language | Logical ID | File SHA-256 | Record SHA-256 |
| --- | ---: | --- | --- |
| en | 55668 | `80aab8379048ff487aacbb3254f4655727ed50d59627b42c83ef9a35a32ec68c` | `b0369b94f96096b7d07705941b0dd8a7f108d331726df3b05475c7027e145de0` |
| ja | 55548 | `c9eb68ed50460d6a32bcd92cf9f3ae5305fb05389e815e550ccc5d4eb0c2b732` | `9a442516dc3240f66cac84c733dbcabfccce2a3afbd729fdcba3649d9ce2fb13` |

| Modifier | Language | Offset | Length | Token SHA-256 |
| --- | --- | ---: | ---: | --- |
| agi | en | 0x10A | 5 | `0819e739c83abfb7ee7ea28ed7848ec261f9e7bbd04e74231fababa762263962` |
| agi | ja | 0xA2 | 5 | `0819e739c83abfb7ee7ea28ed7848ec261f9e7bbd04e74231fababa762263962` |
| dex | en | 0xFE | 5 | `7ff210d9dc4611829377a5e0349ee638ac12ec474b35f9a8778f34cdaea91b05` |
| dex | ja | 0x96 | 5 | `7ff210d9dc4611829377a5e0349ee638ac12ec474b35f9a8778f34cdaea91b05` |
| mnd | en | 0x116 | 5 | `1300d6164e6b6ba29f5658b02dd397f55de56698c09d77640e86e4fea7fcc488` |
| mnd | ja | 0xAE | 5 | `1300d6164e6b6ba29f5658b02dd397f55de56698c09d77640e86e4fea7fcc488` |

## Community references

These revisions supply the citations required for the static
description policy. They do not establish independent authorship
or measure an effect on a live character.

Links open current pages. The recorded revisions identify the snapshots.

- [BG Wiki](https://www.bg-wiki.com/ffxi/Latria_Sash) page 119192, snapshot revision 587052, body SHA-256 `0a4be35a4570e2f46e48ee5db00d2595ed721e532f5ba5d8ca93c58fdb33c224`.
- [FFXIclopedia](https://ffxiclopedia.fandom.com/wiki/Latria_Sash) page 256251, snapshot revision 1784330, body SHA-256 `884732f9ccdc30b7d783f590752fbf175b97117a4e0c16613430b3ade3150d64`.

## Scope of the check

The [dataset test](../../src/test/tests/data/items_dataset_tests.cpp)
checks the signed modifiers and the unchanged adjacent values
after native loading. No latent, trigger, equip restriction or
combat formula is inferred from the displayed modifiers.

Static proof manifest SHA-256 `4b14fac00d459d9d74a35155b83564bda7d40b7d5ec79a1e9b4b935c8fe54459`.
