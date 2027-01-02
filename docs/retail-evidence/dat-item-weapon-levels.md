# Weapon item-level magic accuracy

Change only `weapon.item_level_skills.magic_accuracy` in [items.yaml](../../data/items.yaml).
Both localized descriptions print the same signed skill values.
The [earlier SQL](https://github.com/Hokuten85/lsb-server/blob/97f4a5665b173d35ccc9b9dc50226fcd16669426/sql/item_weapon.sql)
already contained the previous numbers. The YAML migration preserved them.

| ID | Weapon | Item level | Before | After | Weapon and parrying each | Unchanged peer |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| 20601 | Blurred Knife | 119 | 118 | 188 | 242 | 20605 |
| 20602 | Blurred Knife +1 | 119 | 118 | 188 | 242 | 20605 |
| 20634 | Leisilonu +1 | 113 | 128 | 126 | 162 | 20637 |
| 21606 | Enriching Sword | 119 | 188 | 201 | 242 | 21610 |

## DAT-derived evidence

Review 18 used US build `30261204_0` and server `e3148c66a128d8becd43562128824cf6bcec3e4e`.
Read 5,120-byte records at `(item ID - 16384) * 5120`. Require identical
60-byte headers in English and Japanese. Check item ID, type, level,
slots, jobs, damage, delay, skill type and item level. Verify all three
adjacent skills. The offsets below count bytes from the beginning of
the decoded record. Page offsets count from the start of the archived
body. All offsets are zero-based.

The DAT supplies the numbers. Page links lead to current articles.
The revision and body hash identify the exact corroborating sources.

### Blurred Knife (20601)

Ordinal 4217, stored byte 21591040, YAML line 249632 at the reviewed base.

- EN token at 347 for 25 bytes, SHA-256 `031eb545d68605a3339e077eadf06d63029105d0668ee7a7fe39d6c263440430`. Stored record SHA-256 `02365af43c2bacccadb9d3d068f0c87b93dda3c4de7fe8e1f4610e57b3568db6`.
- JA token at 214 for 14 bytes, SHA-256 `be69b8c7bd4899856f7c096a7ed7acd0901d2285e9a7b3b145f75a7c0a48b66f`. Stored record SHA-256 `a8c1e48dc772ce881408b9b88cfc3561c7b3facbee16817312413860b2a83d6b`.
- [BG Wiki - Blurred Knife](https://www.bg-wiki.com/ffxi/Blurred_Knife) page 115807, revision 428168, body SHA-256 `e102eedced757c542094ce93cd4e61d2d888ef5035e35b46d0ce15f5304ae805`. Signed number at 121 for 4 UTF-16 units.
- [FFXIclopedia - Blurred Knife](https://ffxiclopedia.fandom.com/wiki/Blurred_Knife) page 210831, revision 1735348, body SHA-256 `21bf62195fbfdd4cb38e555eb02eb29a067bdb8fbef6b3d2df3dd4ffda167a9e`. Signed number at 392 for 4 UTF-16 units.

### Blurred Knife +1 (20602)

Ordinal 4218, stored byte 21596160, YAML line 249656 at the reviewed base.

- EN token at 358 for 25 bytes, SHA-256 `031eb545d68605a3339e077eadf06d63029105d0668ee7a7fe39d6c263440430`. Stored record SHA-256 `f00aad26c80455e682b7a981516a56cb38e53c849f6f6ddd3a977b1d9ddf3771`.
- JA token at 213 for 14 bytes, SHA-256 `be69b8c7bd4899856f7c096a7ed7acd0901d2285e9a7b3b145f75a7c0a48b66f`. Stored record SHA-256 `e6866dc11c18ea6ea1acbd7d9208a1d2e70c96674f84b7198d9a335266ab2897`.
- [BG Wiki - Blurred Knife +1](https://www.bg-wiki.com/ffxi/Blurred_Knife_%2B1) page 115808, revision 428163, body SHA-256 `8d54331a4e7e35cc26edb23fefb5334f7a481e5cf2d1f6adea6d87f833d3c8ff`. Signed number at 120 for 4 UTF-16 units.
- [FFXIclopedia - Blurred Knife +1](https://ffxiclopedia.fandom.com/wiki/Blurred_Knife_%2B1) page 210832, revision 1692401, body SHA-256 `fe1bca873d8df8b710a186cc22ff99b89188bb9a7cdd4890702475c486c7bea2`. Signed number at 398 for 4 UTF-16 units.

### Leisilonu +1 (20634)

Ordinal 4250, stored byte 21760000, YAML line 250351 at the reviewed base.

- EN token at 334 for 25 bytes, SHA-256 `98659aee0e632ac630fca984b3c568cb23708e13ffd59b5ee3b8ad4872c21a10`. Stored record SHA-256 `1ade976d2bc9bc4d5181bca97a00591109ae980ae130b3563d7ca11ab0e87631`.
- JA token at 205 for 14 bytes, SHA-256 `3d62acd3b0f21015119238ec05dae320a39f9d5778cfb87fea1158e7c6f82e2a`. Stored record SHA-256 `5fe97ac7870eed3dedb5211ab6ac52ed3175071ea6492c9759f3f44ea23bff21`.
- [BG Wiki - Leisilonu +1](https://www.bg-wiki.com/ffxi/Leisilonu_%2B1) page 102443, revision 623832, body SHA-256 `3b4b9bf817690d410859cc074abbc02319fa327ab3760c02db828df4a8f251b7`. Signed number at 107 for 4 UTF-16 units.
- [FFXIclopedia - Leisilonu +1](https://ffxiclopedia.fandom.com/wiki/Leisilonu_%2B1) page 256279, revision 1804796, body SHA-256 `4474f789c5f1a21a68faf47898ec7305e286f91e665234045b3dde334a825c6e`. Signed number at 417 for 4 UTF-16 units.

### Enriching Sword (21606)

Ordinal 5222, stored byte 26736640, YAML line 269404 at the reviewed base.

- EN token at 366 for 25 bytes, SHA-256 `44d930b4b7553e036c8b3377a60db8203286f8f26ccf26b50c91636dc93150f2`. Stored record SHA-256 `9c7b82c47ce612fca200017a207d2f36890761c4f5adb3eb8c8925232c45089b`.
- JA token at 229 for 14 bytes, SHA-256 `c0a392f1c001b52f83c33bd89f3d5c0cb1da5414f08e907da424b2359b9f686a`. Stored record SHA-256 `a73353d94ee0c3fd16e1b5872073f72847b7a3aebb3c57ca4c63e3080de6ae57`.
- [BG Wiki - Enriching Sword](https://www.bg-wiki.com/ffxi/Enriching_Sword) page 130180, revision 472745, body SHA-256 `819deff2868557056aaf633225c87abbff08369cb3b7b4612542e4c15a957d27`. Signed number at 135 for 4 UTF-16 units.
- [FFXIclopedia - Enriching Sword](https://ffxiclopedia.fandom.com/wiki/Enriching_Sword) page 253667, revision 1752821, body SHA-256 `b3673da4cb692e75747667e775a7c42a90f39de363a4eb23cb6e4770a3ca444d`. Signed number at 400 for 4 UTF-16 units.

## Excluded effects

The Blurred Knife descriptions continue with additional effects. The
+1 description also mentions a possible second attack. Leisilonu +1
ends at the skill. Enriching Sword has a separate sword-enhancement
damage entry followed by conditional bonuses. Its flat magic accuracy
bonus of 23 belongs to that later section. Do not add it to 201.

## Reproduction

- English weapon table 75 SHA-256 `7f5c3ae96c06259fbfff7c44bac0ee572b076ff6e32ea55735253468bb36851e`
- Japanese weapon table 6 SHA-256 `c8a848162235238f2148706699d34f33c6929fc40bb7058eefc7ee4877cbcada`
- Review manifest SHA-256 `b655e15f8319b35b59d525453bd07d3df87a8301dc7e1d3a8412ce508a53e039`
- Client receipt SHA-256 `db71cdb9a4d7f69ddf62e7fe86228a2677fa689db4e270baa62dc82d2482c26e`
- Numeric snapshot SHA-256 `461431f008796fec98489e6847acaf669aa82df4982c912909fd9268df01f9c9`
- Parser `e6d351f3076593da75688a0985ddca4022be6874` and mapping `a8e38f1861f6d36f7c84d0f35daebab8e1752f9f`
- Base items blob `7f33077ad9ba7476489e2fa69a9da0159fd6322b`
- Skill comparison SHA-256 `0f70787a03f7e0574adebcaa5c66e69a53a24c0afb6b591e040fd1d2f34ab9f9`
- Paired citations SHA-256 `cc4af16315a3a0a5cfcf7d1e036f32adc5c4543ad2d1a8b7a71f6f02a9fae79e`
- Description boundaries SHA-256 `09fcb77e57d19bd78ded4675c992e698a45f1378e1ccff8221062608bfcc5d7a`

## Regression boundary

The [dataset loader](../../src/map/data/datasets/items/dataset.cpp)
fills `ItemLevelMagicAccuracy`. The [item initializer](../../src/map/utils/itemutils.cpp)
transfers it to the weapon. The [main-hand accessor](../../src/map/lua/lua_base_entity.cpp)
supplies the skill to the [magic hit calculation](../../scripts/combat/basic/magic_hit_rate.lua),
which accounts for flat MACC separately.

Run `data-tests.exe [data][item]`. The [dataset test](../../src/test/tests/data/items_dataset_tests.cpp)
checks the three loaded values on each weapon and its named peer.
With the original data only the four target magic accuracy checks
should fail. Run the [equipment tests](../../scripts/tests/systems/items/equip.lua)
with `xi_test --keep-going --seed 1234 --file 'equip[.]lua$'`.
The new case checks each main-hand item and the three skill getters
on a level 99 character with the required job and superior level.
These tests do not measure retail hit rates, extra effects or activation.
