# Prophetic weapon flags

For items 21600, 21739, 22189 and 22190, the base YAML mask was `0x0000F840`.
The English and Japanese weapon records both give `0x0000F850`. Bit 4,
`can_send_account`, is the sole difference. Keep `no_delivery` and every
other bit. The [native enum](https://github.com/Hokuten85/lsb-server/blob/f6960ea20f725c7ead3695b31da20d8f942ae1a5/data/enums/item_flag.yaml#L3-L28)
reserves bits 16 and above for server policy. Those bits are zero here.

## DAT-derived evidence

Match the little-endian unsigned 32-bit ID at +0 in each 5,120-byte record.
Read the [32-bit item flags](https://github.com/xi-client/xi-dats/blob/0370e39f396970c0e663a6faf19c6875c965bf5c/Formats/ItemInfo.md#L512-L534) at +4 in the decoded record.
Both tables contain 6,656 records. Ordinals and byte offsets are zero-based.

| Original YAML | Ordinal | Record offset | Flag offset |
| --- | ---: | ---: | ---: |
| [21600](https://github.com/Hokuten85/lsb-server/blob/f6960ea20f725c7ead3695b31da20d8f942ae1a5/data/items.yaml#L269265-L269269) | 5216 | 26705920 | 26705924 |
| [21739](https://github.com/Hokuten85/lsb-server/blob/f6960ea20f725c7ead3695b31da20d8f942ae1a5/data/items.yaml#L272195-L272199) | 5355 | 27417600 | 27417604 |
| [22189](https://github.com/Hokuten85/lsb-server/blob/f6960ea20f725c7ead3695b31da20d8f942ae1a5/data/items.yaml#L281262-L281266) | 5805 | 29721600 | 29721604 |
| [22190](https://github.com/Hokuten85/lsb-server/blob/f6960ea20f725c7ead3695b31da20d8f942ae1a5/data/items.yaml#L281278-L281282) | 5806 | 29726720 | 29726724 |

English logical table 75 has SHA-256 `7f5c3ae96c06259fbfff7c44bac0ee572b076ff6e32ea55735253468bb36851e`.
Japanese logical table 6 has SHA-256 `c8a848162235238f2148706699d34f33c6929fc40bb7058eefc7ee4877cbcada`.
The decoded 60-byte header matches across languages for each item.

### Item 21600

- English record SHA-256 `598c2632f6b78a12a5ed063852fba4b086617fab81f5ca9f63600c9c0bc33b8c`
- Japanese record SHA-256 `4cc801914f909c0fc6165cfc75634110ace8536ee5cb258f922c92202d29c3f1`
- Decoded header SHA-256 `50a8fc6769cbb36ea531c77c146a92c2ed624d7bf94724fb6d27cb61b6aaef65`
- Original flag line SHA-256 `4e3c046c9e0f188e2fc7f4ec225cf0c33640a607a1da97c2935467174d6cfa42`
- Observation citation SHA-256 `f5e8e99d20eb33af9546f3df4bc81e39688a4a2e9317123ba2292d889e100566`

### Item 21739

- English record SHA-256 `8a22bab3363bfecad43cf2d71e2d35887dd8a7c2df075297be11c41cc1f6a9a1`
- Japanese record SHA-256 `fe2fbd5c4ab453a87d1844b61bf9bc6ece8997be8ab5b750564234c9f8f947ba`
- Decoded header SHA-256 `05cf1b60b7be1189d80a31bc306c7d738a44c8a374c1d6ff9147e800484a2762`
- Original flag line SHA-256 `4e3c046c9e0f188e2fc7f4ec225cf0c33640a607a1da97c2935467174d6cfa42`
- Observation citation SHA-256 `427b1d1eedc381ebb89a90f9cffae7846a4e6b31d6bd8284f65b2f1ddd3831be`

### Item 22189

- English record SHA-256 `c73d9214172e7437fca92be8b58c9f4ce97d941b614dfcee11658722fc52f25e`
- Japanese record SHA-256 `b4b4d407f3468adc2091f985e05926cec10132e2bbcdd0115e25320109472430`
- Decoded header SHA-256 `7a44819a482eb2b51a3f2eaaf4a5c18ce05a7cfca74404f7d62475d070d43456`
- Original flag line SHA-256 `4e3c046c9e0f188e2fc7f4ec225cf0c33640a607a1da97c2935467174d6cfa42`
- Observation citation SHA-256 `b9fa847ac84d8e8698b122eed4d95876f2bfe341015596fe636a7e711b45ad4f`

### Item 22190

- English record SHA-256 `1b3943d2483bcacbb5e81e0c86aa41a2dfda8b0b7fa21a45989a43d200d1a6d2`
- Japanese record SHA-256 `849a03f049d4856358af5aea627fe65d651b34a62b300d0869e20653d7696748`
- Decoded header SHA-256 `f03de940a2424a74b1e4ba897060ede095366777cf47597367628d94e953bc36`
- Original flag line SHA-256 `4e3c046c9e0f188e2fc7f4ec225cf0c33640a607a1da97c2935467174d6cfa42`
- Observation citation SHA-256 `8227112c5fda3e222e20c82c777aac600d94b91d92861d2a60b2f6efe392d5eb`

## Reproduction

The input was US build `30261204_0`. Monthly review 15 at
`f6960ea20f725c7ead3695b31da20d8f942ae1a5` has manifest SHA-256 `0f5cd0634da2d8302433d980df7678c7007ad83f54d069578e2048390b6d7c2d`,
client receipt SHA-256 `8bef9d65b1e7b188bf88ffbc772488888ed901239f2357578540fb6ac22e9df9` and snapshot SHA-256
`461431f008796fec98489e6847acaf669aa82df4982c912909fd9268df01f9c9`. The mapping revision was `a8e38f1861f6d36f7c84d0f35daebab8e1752f9f`
and the parser revision was `e6d351f3076593da75688a0985ddca4022be6874`.

The monthly English projection supplies numeric context. The independent
bilingual weapon scan supplies the flag values. Its manifest SHA-256 was
`931991453ede7cc35143ad2dad8c2969d00a9ea5180fbe67ae920a46683d584a` and its read receipt SHA-256 was `09d3e7635f4ac14ba1f596f1cc1b673658535b38d1ae831d4277289d9b454668`.
Verify the same record hashes and base `data/items.yaml` blob `1eb919ee6cd9442e677f6c0dfcac477b7fcbdb32`.

## Regression boundary

The [item loader](https://github.com/Hokuten85/lsb-server/blob/f6960ea20f725c7ead3695b31da20d8f942ae1a5/src/map/data/datasets/items/dataset.cpp#L307-L318)
uses the [enum resolver](https://github.com/Hokuten85/lsb-server/blob/f6960ea20f725c7ead3695b31da20d8f942ae1a5/src/map/data/yaml/enum_token.h#L80-L100).
The [dataset regression](../../src/test/tests/data/items_dataset_tests.cpp) checks the full words for all
four targets, plus adjacent controls 21599, 21738 and 22188 at `0x0000F840`
and item 22311 at `0x0000F850`. Run `[data][item]` against both versions.
Only the four target checks should change. This evidence covers stored
flags only. It establishes no delivery outcome, equip effect or access rule.
