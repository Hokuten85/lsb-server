# Assault evidence

Review scope covers the existing fork and the registration fixes through
`f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b`. The original SQL and Lua
source is [the archived fork](https://github.com/Hokuten85/lsb-server/tree/382579bda77174528cd50135075fead67b310efe).
Hashes below are SHA-256. The linked audit dossiers are pinned to commit
`309cecda25ba4958196b216d19375ccad795b53f` of the owner's audit repository.
They may require repository access.

## Runic Seal entry

**Compatibility defect.** Under lazy zone loading the server can visit a
seal before it loads the destination. The old registration loop then
missed eligible missions. The Requiem test explicitly primed the cache.

**Source.** In [the prior container](https://github.com/Hokuten85/lsb-server/blob/8990bd8b888f138267fb3d31543730e95613df6f/scripts/globals/assault/container.lua#L238-L264),
selection consulted `contentsByZone` first. In `src/map/utils/instanceutils.cpp`,
`GetScriptPath` loads the named Assault. Its `register()` populates the cache.
`PopulateIDLookupsByFilename` in `src/map/lua/luautils.cpp` preloads zone IDs.

**Decision.** Commit `f1d386a5af` loads only the requested, unregistered
container in its matching area. The eleven names in `scripts/globals/assault/data.lua`
come from the registered Lua scripts and their YAML instances. Keep the
other two legacy handlers and undeveloped missions on the existing fallback.
Orders, armband, level and entry event parameters still come from the original checks.

**Verification.** `tools/tests/assault/runic_entry.lua` failed on Lamia No.13
before the change. It starts with empty registries, loads all eleven
containers using a stub native lookup, checks the original entry parameters,
and exercises repeat triggers, missing armband, wrong zone, missing orders
and an undeveloped mission. `scripts/tests/systems/instances/assault.lua`
covers entry with the native server. Run that file in a fresh process to
exercise first use. A warm registry can satisfy the native test too.

## Wamoura Farm Raid

**Evidence.** The [analysis method](https://github.com/Hokuten85/ffxi-retail-audit/blob/309cecda25ba4958196b216d19375ccad795b53f/docs/toau-wamoura-farm-raid-focused-analysis.md)
describes the transition. The local July 19 analysis for `30c0d4aa` matched
`21d26ebbad3037e2ce5b52562b8df4b34895b09ac287e5a96a29c06de56dc305`.
The observed Eclosion, replacement actor and retirement sequence support
the transition. The retiring actor had status 7. Its broader meaning
is unresolved. The [upstream status definition](https://github.com/LandSandBoat/server/blob/179f0024075f398ccf9803b5bc87e3d7abf6aa55/data/enums/status.yaml)
was restored byte for byte. The first timer and its distribution were not measured.
[BG Wiki](https://www.bg-wiki.com/ffxi/Wamoura_Farm_Raid) revision 718265 supports 17 objectives. Other walkthroughs report 16.

**Compatibility defect.** [Upstream change 52ab4630](https://github.com/LandSandBoat/server/commit/52ab4630b1bad85a1fcf9753ee0730cb7be9fbea)
removed scheduling from the family mixin. The old Ranch script reset
an existing deadline but never started one. Commit `67f657cdc1` restores
the four parent IDs derived from the archived mixin's child-minus-one rule
and retains the Ranch script's 600 to 1200 second interval. The change
applies only to this instance. Keep the timing classified as inherited.

**Verification.** `tools/tests/assault/wamoura_roam.lua` failed at parent
17035363 before the fix. It exercises all 17 initial actors, both sides of
the deadline, disengage, a second instance and the once-only callback.
`scripts/tests/systems/wamoura_farm_raid.lua` adds a native roam test.
The offline check stubs the ability and cannot prove the child spawn.

## Breaking Morale

**Evidence.** The [mission dossier](https://github.com/Hokuten85/ffxi-retail-audit/blob/309cecda25ba4958196b216d19375ccad795b53f/docs/dossiers/toau-breaking-morale-audit-v1.md)
lists full log `48962f60bebe95c4d70e7309575760e8af588bc51eaafceafb4718664340ad46`
and caplog `1fbbf30c7377358f1c7a58b2b8d805eb33c45ef32efbe753af5a33792b72f948`.
They document event 104, confiscation and prison placement. Crate restoration
is a community baseline. These hashes were checked against the dossier only.

**Compatibility defect.** `Mamool_Ja_Trainer.lua` starts a targetless
event. `LoadEventScript` in `src/map/lua/luautils.cpp` tries the zone's
legacy instances directory and then the zone. The handler lives in
`scripts/assaults`. Commit `606368321c` routes 104 for this mission to
the registered callback. It retains the zone exit for 102.

**Verification.** `tools/tests/assault/trainer_finish.lua` reproduced a
pending catch after event completion. It checks duplicate engagement,
wrong mission, one catch, repeated finish and exit with a simulated player.
`scripts/tests/systems/breaking_morale.lua` exercises native event completion
with supplies. Inventory and crate behavior need that native run.

## Lamia No 13

The [focused analysis](https://github.com/Hokuten85/ffxi-retail-audit/blob/309cecda25ba4958196b216d19375ccad795b53f/docs/toau-lamia-no13-focused-analysis.md) and
[event 222 review](https://github.com/Hokuten85/ffxi-retail-audit/blob/309cecda25ba4958196b216d19375ccad795b53f/docs/dossiers/toau-lamia-no13-event222-current-resolution-v1.md)
cover leader entry and the observed charm changes. The local analysis matched
`90e0616aa4bc8c051fe7547ddb081d332b432e7e8740ccbf8930ab89803770ec`.
The leader's event is 222. Member event 227 and reward rates remain open.
Verify Belly Dance selection after Dispel separately. The observed charm
change does not establish the correct skill list or its frequency.

## Saving Private Ryaaf

The [mission dossier](https://github.com/Hokuten85/ffxi-retail-audit/blob/309cecda25ba4958196b216d19375ccad795b53f/docs/dossiers/toau-saving-private-ryaaf-audit-v1.md)
identifies full log `582a55d9cdda4531c0a32678bd04029d9e6ad29bb36d87033e0776757e1369c8`.
The dossier supports layout 5, reveals, completion actors and the observed
exit. The other layouts, points and reward rates need separate confirmation.
This pass checked the dossier reference only. Exercise failure event 102
through the Periqia fallback in a native run.

## Troll Fugitives

The inherited handler cites packet log
`9be45f96ec4122b0e73d0ecb5bfadb6cea8756f7686a33acf4e6c1b87d81ac85`
and caplog `d5233a2232939f668eb776d37427e045086ac924f292068f9d0bdda27533f285`
for the 15 actors, completion and one reward. These references have not
been reprocessed. Starting HP and reward distributions remain uncertain.
See `scripts/tests/systems/troll_fugitives.lua`.
