# Euxine Hat base modifiers

Item 10902 is a level 99 head piece. Only the following
unconditional [integer modifiers](../../data/enums/mod.yaml) change.
The original items blob is `8b698402a3daac4e9a4cdddc5e8a33f21eb1bd8e`.

| Declaration | Previous | Client | Static proof SHA-256 |
| --- | ---: | ---: | --- |
| [`equipment.mods.agi`](https://github.com/Hokuten85/lsb-server/blob/892d6840c797abebd5de26f99cd4b04c1a84ea9f/data/items.yaml#L84997) | 5 | 12 | `178d87c30d930d274b2659f2f3d064a9015fe473b238d39e19c97397f7726ed0` |

## DAT-derived evidence

Read [ItemInfo](https://github.com/xi-client/xi-dats/blob/a8e38f1861f6d36f7c84d0f35daebab8e1752f9f/Formats/ItemInfo.md)
record 662 at file offset 0x33B800, stride 5120.
Match item ID 10902, slot mask 0x10 and level 99. The signed
values are printed in both description fields. Token offsets below
are byte offsets within each decoded record. Each token hash
covers the exact matched bytes.

| Language | Logical ID | File SHA-256 | Record SHA-256 |
| --- | ---: | --- | --- |
| en | 76 | `5fc12c5c7ca24b4ccf0b50c0d6a7df6d8a54cf076899f209424c2162ce8496d5` | `670c5318b5e258740c9c34c987f8681c9331aa07e22c2e58dd3b5e554704e92d` |
| ja | 7 | `c4624e033487e14f5b8c6ce8b686048674f9b759ff1ac88e3d63d70c2a49807d` | `26d6cae0105c872d74c2fc36fcf392ebc53e047b769df7fe4817c2d78df2a08f` |

| Modifier | Language | Offset | Length | Token SHA-256 |
| --- | --- | ---: | ---: | --- |
| agi | en | 0x101 | 6 | `75cbc46a9922f9db0e9992c2eba1031f221d54531d8e7ba89ddbbfd754bfbf9e` |
| agi | ja | 0x97 | 6 | `75cbc46a9922f9db0e9992c2eba1031f221d54531d8e7ba89ddbbfd754bfbf9e` |

## Community references

These revisions supply the citations required for the static
description policy. They do not establish independent authorship
or measure an effect on a live character.

Links open current pages. The recorded revisions identify the snapshots.

- [BG Wiki](https://www.bg-wiki.com/ffxi/Euxine_Hat) page 87533, snapshot revision 713734, body SHA-256 `96475c3f99b3421b248016c415735988ba6b62cfd5333c058f4a302a5dee1c71`.
- [FFXIclopedia](https://ffxiclopedia.fandom.com/wiki/Euxine_Hat) page 253717, snapshot revision 1805520, body SHA-256 `6f88084c42e3422514d32001ab401fe6dea510c11b5819241acd4e4b9e227bb9`.

## Scope of the check

The [dataset test](../../src/test/tests/data/items_dataset_tests.cpp)
checks the signed modifiers and the unchanged adjacent values
after native loading. No latent, trigger, equip restriction or
combat formula is inferred from the displayed modifiers.

Static proof manifest SHA-256 `4b14fac00d459d9d74a35155b83564bda7d40b7d5ec79a1e9b4b935c8fe54459`.
