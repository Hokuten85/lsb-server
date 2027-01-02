# Dispel Couse reuse interval

Restore `usable.recast_time` for weapon 18095 from 10 to 30 seconds in
[items.yaml](../../data/items.yaml). This DAT-derived change preserves
the 30-second equip delay, 50 charges, animation 10 and item script.

## Direct observations

Both installed weapon tables give 30 at `reuseInterval`. With
[xi-dats](https://github.com/xi-client/xi-dats/blob/a8e38f1861f6d36f7c84d0f35daebab8e1752f9f/Formats/ItemInfo.md#L729-L733)
([reader](https://github.com/xi-client/xi-dats/blob/a8e38f1861f6d36f7c84d0f35daebab8e1752f9f/Formats/ItemInfo.md#L2948-L2970)),
read zero-based record 1711 (18095 minus 16384), stride 5120, at `0x85AC00`.
Check ID at +0, charges at +0x2C, equip delay at +0x2E and the unsigned
little-endian 32-bit seconds at +0x30 (absolute `0x85AC30`).
SHA-256 below covers each original file and its full stored record.

| Logical ID | File SHA-256 | Record SHA-256 |
| --- | --- | --- |
| 75 English | `7f5c3ae96c06259fbfff7c44bac0ee572b076ff6e32ea55735253468bb36851e` | `85cc6df0ead08b0a344d5496b38ec9582e488e199fd5c904a756b6469dc7a362` |
| 6 Japanese | `c8a848162235238f2148706699d34f33c6929fc40bb7058eefc7ee4877cbcada` | `be18d1fe7ee98dda1b351b906475e49e6d34f27e861dcadfb88ab50cefce5d4c` |

The independent [Windower export](https://github.com/Windower/Resources/blob/512c5bcd2aa6e42d6700e659ad6463fcd7685ebd/resources_data/items.lua#L15647)
also gives `recast_delay=30`. Blob `e07456d31c0e6cad27d2d509400f2863e5f052ab`,
SHA-256 `91b0378fa15411f8ebf02dd19f418cf2dd4395fedad7291d992d89569182c6ab`. These readings share client
lineage. Live retail timing and the exact installed release remain unobserved.

## Conflict and regression

[Base line 211306](https://github.com/Hokuten85/lsb-server/blob/92346407234553008ce2ffd4ad99a118da49493d/data/items.yaml#L211306)
has 10. Blob `984818d7cbf355d99ab952771a404556777685ad`,
SHA-256 `1b523631a020d3db71749e1fc4b89e69be7660d588629c9500c289c9cffe325d`.
[Earlier SQL](https://github.com/Hokuten85/lsb-server/commit/fd749eda9eb35ab1a1ae859f167b247e598d14a1)
changed animation from 0 to 10 and reuse from 30 to 10 together. The
[loader](../../src/map/data/datasets/items/dataset.cpp#L158-L159) keeps the
two delays separate. [Readiness](../../src/map/items/item_usable.cpp#L154)
takes the later deadline, so waiting after equip alone cannot test reuse.

The [dataset regression](../../src/test/tests/data/items_dataset_tests.cpp)
checks loaded values. The [native runner](../../src/test/main.cpp#L39-L44)
executes all Catch2 tests on `xi_test` startup before the Lua suite.
The offline comparison found one discrepancy among 567 active reuse
declarations before this change and zero after. Native execution and retail
use-to-use observations remain separate checks.
