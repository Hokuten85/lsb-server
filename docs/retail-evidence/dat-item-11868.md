# Item 11868 vitality

Change only `equipment.mods.vit` from 70 to 17. Keep defense 70 and the
other modifier unchanged. The [base declaration](https://github.com/Hokuten85/lsb-server/blob/92346407234553008ce2ffd4ad99a118da49493d/data/items.yaml#L100800-L100803)
gives both stats 70. Its Git blob is `984818d7cbf355d99ab952771a404556777685ad`,
SHA-256 `1b523631a020d3db71749e1fc4b89e69be7660d588629c9500c289c9cffe325d`.
[Modifier 10](../../data/enums/mod.yaml#L40) is an integer vitality bonus.
The [loader](../../src/map/data/datasets/items/dataset.cpp#L204) maps the
unconditional block to [equipment modifiers](../../src/map/utils/itemutils.cpp#L354-L357).

## DAT-derived evidence

Both installed descriptions start with defense 70 and vitality +17.
This is displayed text outside the numeric equipment projection. Read the
[packed directory](https://github.com/xi-client/xi-dats/blob/a8e38f1861f6d36f7c84d0f35daebab8e1752f9f/Formats/ItemInfo.md#L2671-L2708)
at +0x30 of [armor record](https://github.com/xi-client/xi-dats/blob/a8e38f1861f6d36f7c84d0f35daebab8e1752f9f/Formats/ItemInfo.md#L2885-L2891)
1628, stride 5120, offset 0x7F3000. Verify ID 11868, level 95 and body
slot 0x20. The offsets below locate the vitality token within the record.
Both hashes cover stored bytes before decoding.

| Logical ID | Field | Offset | File SHA-256 | Record SHA-256 |
| --- | --- | --- | --- | --- |
| 76 English | 4 | +0x107 | `5fc12c5c7ca24b4ccf0b50c0d6a7df6d8a54cf076899f209424c2162ce8496d5` | `d0fa55cd0c1acca63923c250052b8ae22f24168177deaac096462ae31d9c07aa` |
| 7 Japanese | 1 | +0x91 | `c4624e033487e14f5b8c6ce8b686048674f9b759ff1ac88e3d63d70c2a49807d` | `945179833f68c8a6765ce7224c4d7971ff1c9178ec0a9fc337ca2cf990297c14` |

## Community references

Both selected revisions in the 2026.12.16 archive give the same pair before
conditional bonuses. [BG Wiki](https://www.bg-wiki.com/ffxi/Mekira_Meikogai)
page 83065, revision 750454, includes both numeric item references. Body SHA-256
`24519c3e0afbbec0150470d265322ffb63639985fd0a7cf44ead9b0b3d92c211`.
[FFXIclopedia](https://ffxiclopedia.fandom.com/wiki/Mekira_Meikogai)
page 188994, revision 1799552, matches the English display name, level, slot and icon ID.
Body SHA-256 `9fdf87ee39b8702457f47b53a7626e76557cbd93a74ee2afec4f524552e64266`.
Neither independent authorship nor separate retail measurements are established.

The [native dataset regression](../../src/test/tests/data/items_dataset_tests.cpp)
checks both values on `xi_test` startup. The offline replay checks the
declaration. Native execution, actual equip deltas and conditional effects
remain unverified. A controlled equip comparison should isolate vitality
with fixed character state, other equipment and buffs.
