# Torrid Gages base modifiers

Item 11907 is a level 87 hands piece. Only the following
unconditional [integer modifiers](../../data/enums/mod.yaml) change.
The original items blob is `8b698402a3daac4e9a4cdddc5e8a33f21eb1bd8e`.

| Declaration | Previous | Client | Static proof SHA-256 |
| --- | ---: | ---: | --- |
| [`equipment.mods.mp`](https://github.com/Hokuten85/lsb-server/blob/892d6840c797abebd5de26f99cd4b04c1a84ea9f/data/items.yaml#L101487) | 80 | -80 | `073ef9602d0f1325983d7095bb6a13ff0bb02da384635820c5613cd0d1285256` |

## DAT-derived evidence

Read [ItemInfo](https://github.com/xi-client/xi-dats/blob/a8e38f1861f6d36f7c84d0f35daebab8e1752f9f/Formats/ItemInfo.md)
record 1667 at file offset 0x823C00, stride 5120.
Match item ID 11907, slot mask 0x40 and level 87. The signed
values are printed in both description fields. Token offsets below
are byte offsets within each decoded record. Each token hash
covers the exact matched bytes.

| Language | Logical ID | File SHA-256 | Record SHA-256 |
| --- | ---: | --- | --- |
| en | 76 | `5fc12c5c7ca24b4ccf0b50c0d6a7df6d8a54cf076899f209424c2162ce8496d5` | `0537209675de7b14950265232fc495065b9efbcc926bbb85f636243f2d8dee29` |
| ja | 7 | `c4624e033487e14f5b8c6ce8b686048674f9b759ff1ac88e3d63d70c2a49807d` | `c6dac1c6a549502da06c38ab425f66939e900e22b475b6c912426863ca674919` |

| Modifier | Language | Offset | Length | Token SHA-256 |
| --- | --- | ---: | ---: | --- |
| mp | en | 0x116 | 5 | `11eafbbc61a88ebfc2c306b814315bfeeae5f3b8d3f1e8a263bde5fe04b8a04d` |
| mp | ja | 0x98 | 5 | `11eafbbc61a88ebfc2c306b814315bfeeae5f3b8d3f1e8a263bde5fe04b8a04d` |

## Community references

These revisions supply the citations required for the static
description policy. They do not establish independent authorship
or measure an effect on a live character.

Links open current pages. The recorded revisions identify the snapshots.

- [BG Wiki](https://www.bg-wiki.com/ffxi/Torrid_Gages) page 65139, snapshot revision 649432, body SHA-256 `23640cae93e4a488f3138a67431448f7e2993e8b7dade4837feeb67fc6c8a633`.
- [FFXIclopedia](https://ffxiclopedia.fandom.com/wiki/Torrid_Gages) page 182049, snapshot revision 1780151, body SHA-256 `096b59ea8325a6a1a07e88b88316c639efdad2c533779cf9046349603dbca3e6`.

## Scope of the check

The [dataset test](../../src/test/tests/data/items_dataset_tests.cpp)
checks the signed modifiers and the unchanged adjacent values
after native loading. No latent, trigger, equip restriction or
combat formula is inferred from the displayed modifiers.

Static proof manifest SHA-256 `4b14fac00d459d9d74a35155b83564bda7d40b7d5ec79a1e9b4b935c8fe54459`.
