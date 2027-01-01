# Server and data migration evidence

## Migration

The owner fork [382579bd](https://github.com/Hokuten85/lsb-server/tree/382579bda77174528cd50135075fead67b310efe)
is the source for inherited behavior. The [migration record](https://github.com/Hokuten85/ffxi-retail-audit/blob/309cecda25ba4958196b216d19375ccad795b53f/docs/server-integration-2027-01-01.md)
pins the new loader, conversion inputs and verification scripts at the first
integrated data snapshot. That replay covers 967 changed rows in 12 retired
SQL tables. Use its original revision when reproducing the historical check.
Later edits to Lua cannot be validated by that snapshot alone.

The [path index](data.md) links the effective change to its last integration
merge through `f8880c15b9`. For a file with several edits, inspect its
full history with `git log --full-history 85756b9e..f8880c15 -- path`.
Treat older files without a detailed citation as migration evidence only.

## Equipment

Merge `7d0617e6eb` translated 87 affected items to native YAML.
The inherited weapon skill test in `scripts/tests/systems/items/equip.lua`
records the plan, dossier, DAT and community digests. The historical dossier
artifact is `29a9ffaaab81cab51fda7555bd162d1197f059612c309fc284d3c49d6e0c27b3`.
It has not been revalidated here. The modifier test records expected effects.

On January 1, the [numeric DAT comparison](https://github.com/Hokuten85/ffxi-retail-audit/blob/309cecda25ba4958196b216d19375ccad795b53f/docs/wiki-baseline/client-dat-yaml.md)
was repeated on the integrated branch. Manifest SHA-256
`d2cf310bd37977f23b21c5d46d06ee78e31df9bbb3dc882e0559189d0ae8b429`
produced summary `4df26c20a1b1d458065f0a82c24ce252bd01c4cdc1a904d85e4ace866b0d7e9e`
at `f8880c15b9`. All 177,162 field outcomes agreed with the upstream
comparison. This includes its 148 mismatches. Review flags for items 17719
and 22283 were deliberately scoped to the upstream revision. No additional
base item or spell differences were found. The supported fields cannot
verify all modifiers, scripts, rates or equipment behavior.

## Instances

Merge `93118d1864` preserved the packet subnumber independently of the
physical actor overlay. `data/zones/everbloom_hollow/instances.yaml`
sets 653 and 662. `src/map/packets/s2c/0x00a_login.cpp` reads the resolved
subnumber. The physical membership replay selected 40 and 109 actors with
no unresolved selectors. See [mission observations](wotg.md) and
`src/test/tests/data/zones/instances_tests.cpp`. Loader tests establish
selection semantics only. Packet timing still needs a runtime replay.

## Shared behavior

The same merge brings over the self-only targeting exception used by
Distorter of Time, static battlefield allies and mission synchronization.
The inherited transition comment in `src/map/lua/lua_base_entity.cpp`
cites SHA-256 `2ddfe1d00ba5e492edc85e78c4bfed7fc3f2812b4519713d8d9f3a54f75728ed`,
observations 1369 through 1474 and 2105 through 2106. See [Wings of the
Goddess](wotg.md). This reference has not been independently replayed.
Merge `7dcb17076c` ports shared Lua helpers and corresponding instance
and interaction tests. Exercise unrelated callers when changing these APIs.

## Mob actions

Merge `eb4b9e426b` migrated the existing action scripts and skill and
spell lists. The archived implementations and the migration replay establish
their origin. Consult [Assault](assault.md) for Eclosion and Belly Dance
and [Wings of the Goddess](wotg.md) for encounter-specific actions.
Where individual actions lack observations, effectiveness, timing and
selection remain unverified. Never extend an encounter-specific observation
to the whole family without a separate review.

## Disabled archive

See the [legacy profile evidence index](../../modules/legacy_limbus/README.md).
The archive remains disabled. Its files are indexed for provenance only.
