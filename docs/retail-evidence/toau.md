# Treasures of Aht Urhgan encounter evidence

This guide covers the non-Assault Lua changes at `f8880c15b9` relative to
`85756b9e`, including the encounters merged in `1b3bcb51ce`. All paths are
relative to the server repository root.

Each SHA-256 below comes from a source or test comment. Each observation
describes what that comment attributes to the cited material.
This review used repository comments and tests only. The original files,
their digests and the publications cited in those comments remain unverified.
Test descriptions cover assertions in the source. No tests ran for this guide.

## Targeting the Captain

### Offer, trade and entry

- `scripts/quests/ahtUrhgan/Targeting_the_Captain.lua` cites Halshaob's offer
  event 301 and the Imperial Mythril Piece trade in event 302, completed with
  option 0. The full log cited for the offer has SHA-256
  `980b6b8b096c989289d81dfdb77366d417f1d6a7b5ec36fa21fbe0e55913c889`.
- `scripts/globals/instance.lua` attributes the commander's Cutter registration
  to event 221, including its seventh argument and finish option 4. Its packet
  reference has SHA-256
  `79fee0f8632cef05b36144d51138e0f5a60e239435be72b2ee0456e7f030d8ee`.
  The party member event 222 and option 6 follow the other Ashu Talif
  instances. A party capture is still needed.
- `scripts/zones/The_Ashu_Talif/instances/targeting_the_captain.lua` allows
  one to six players based on the cited 2019 menu and community guidance.
  The source also records a three-player minimum at launch in October 2006.
  `scripts/zones/The_Ashu_Talif/Zone.lua` follows community guidance for
  removing buffs on entry.
- The quest requires completion of Royal Painter Escort. The quest and
  instance share `AshuTalifDailyLockout`, set for 24 hours at completion.
  The source cites [BG Wiki](https://www.bg-wiki.com/ffxi/Targeting_the_Captain) revision 705855 and FFXIclopedia for the shared
  rule. Full progression through the three quests remains unverified.

### Combat, lockboxes and departure

- `scripts/zones/The_Ashu_Talif/mobs/Cutthroat_Kabsalah.lua` attributes a
  3000 TP gain for Kabsalah and Bubbly followed by a Fomor move to the Wild
  Card action sequence in the caplog with SHA-256
  `cb25842e3ebe6fbccb2d080aa4940ef1e1173290920356576f86810564d73a8f`.
  The delay, move selection and double attack rate need more observations.
  Both cited runs show message 7614. A failed surprise attempt would help
  test the rear attack and Bubbly aggression conditions.
- `scripts/zones/The_Ashu_Talif/mobs/Bubbly.lua` and the instance track
  Bubbly's defeat separately from the surprise attack. The captain's death
  completes the encounter. `scripts/zones/The_Ashu_Talif/IDs.lua` assigns
  the two bonus conditions to side crates 17023024 and 17023025. Community
  sources disagree on the assignment. Runs earning one bonus at a time
  would distinguish the two.
- `scripts/zones/The_Ashu_Talif/npcs/Ancient_Lockbox.lua` cites both full
  logs listed under entry for the same four rewards. Its item mapping uses
  the logged names and the historical item table to resolve a conflicting
  packet offset interpretation. Giving the same set to every earned crate
  is provisional. Per-crate rewards, appraisal sources and odds remain open.
- `scripts/zones/The_Ashu_Talif/npcs/_1o0.lua` and
  `scripts/zones/The_Ashu_Talif/npcs/_1o1.lua` use ordinary door animations.
  The comments report no separate door event on the recorded route.
  `scripts/zones/The_Ashu_Talif/npcs/_1o2.lua` cites Lifeboat Gate event 3
  and a repeated decline in the zone capture with SHA-256
  `25feda775a30ef3260543f73e103c67bd358daaa2d09b1bf712a208938e5fbd4`.
  The source maps historical gate 17023059 to 17023066. A guard prevents a
  second acceptance from queuing exit event 102 twice.

`scripts/tests/systems/targeting_the_captain.lua` checks the trade, actors,
buff removal, completion, lockout, Wild Card follow-up, one-time rewards
and gate retries. It supplies the prerequisite quest and creates the instance
outside the entrance zone. Direct crate and gate callbacks leave actual
Cutter entry and duplicate-name NPC routing to be checked end to end.

## Arrapago Remnants

### Temporary crates

The artifact cited by `scripts/globals/salvage.lua` and the zone scripts has
SHA-256 `0b8f4be2a13e5a5ca64803ce6091480ae76d0793ee3f3766c9eb795279cb960b`.

- `scripts/zones/Arrapago_Remnants/IDs.lua` and
  `scripts/zones/Arrapago_Remnants/npcs/Armoury_Crate.lua` identify 17080598
  as the entrance cell crate and 17080586 through 17080595 as reusable
  temporary-item crates.
  `scripts/zones/Arrapago_Remnants/instances/arrapago_remnants.lua`
  resets the pool separately for each instance.
- The reported event 2 menu has eight quantity and item slots. Unassigned
  slots use the area's fireflies item. Exhausted slots keep their item ID.
  The same item can occupy two independently selectable slots. Cancellation
  leaves quantities and crate state unchanged.
- The slot count model samples the first menus of seven crates. Repeated
  items and observed quantities inform the generator. The distribution,
  item weights, eligible enemies, drop rates and floor rules remain open.

`scripts/tests/systems/arrapago_remnants_temp_crates.lua` checks actor roles,
packing, duplicates, cancellation, selective depletion, instance isolation
and reuse. It also checks that other areas retain the three-slot limit.

### Final telepad

The completion artifact has SHA-256
`605d7d5cd603c6b5fa660a8f881f4125ff302243019553380625762bdd303963`.
The cited run records Armored Chariot's defeat, the approach to the final
telepad, acceptance of event 211 and exit event 1 in that order.

`scripts/zones/Arrapago_Remnants/mobs/Armored_Chariot.lua` marks completion.
`scripts/zones/Arrapago_Remnants/Zone.lua` defines trigger area 12. The
instance script gates the prompt on completion and handles the return to
Alzadaal Undersea Ruins. The exact radius and every prerequisite for
activation remain unverified from this one route.

`scripts/tests/systems/arrapago_remnants_completion.lua` checks the dormant
pad, accepted exit and rearming after leaving the trigger. The test calls
the boss death handler directly, leaving normal death dispatch untested.

## Silver Sea Remnants

Three sources are cited for the route and crate behavior.

- The crate report has SHA-256
  `99875fdf769e9e3caf7c4263411cb447672d54284c746ea133e3b2fff965bd7d`.
  `scripts/zones/Silver_Sea_Remnants/IDs.lua` lists nine observed event 2
  crates and the central C1 crate 17088823. The client presentation and
  selectability of slots containing the fireflies item remain open.
- The packet artifact has SHA-256
  `fc2c96e47728e5a32221c262953b41bcbd733d709dd9485373881b37ad7aa27c`.
  The cited actor updates identify specific doors and crate locations.
  `scripts/zones/Silver_Sea_Remnants/instances/silver_sea_remnants.lua`
  records the open question of kill and route requirements for event 300
  doors. A single route leaves unseen door identities unconfirmed.
- The companion caplog has SHA-256
  `a3520f4b4788ff1c15edd75eb7695a575aaeb43b4b3ce47185a7647477913862`.
  `scripts/zones/Silver_Sea_Remnants/npcs/Armoury_Crate.lua` routes the
  central crate to the shared cell handler following ten reported pool
  additions. The nine other actors use the temporary-item handlers in
  `scripts/globals/salvage.lua`. Their spawn conditions, lifetime, full pool
  membership and random contents need more evidence.
  `scripts/zones/Silver_Sea_Remnants/mobs/Long-Armed_Chariot.lua` cites
  repeated Brainjack sequences and Discharge. Target order, cadence,
  resets and move weights remain unresolved.

`scripts/tests/systems/silver_sea_remnants_temp_crates.lua` checks actor
metadata, observed door identities, direct cell routing and event 2 packing,
selection and cancellation with manually populated slots. A synchronized
actor visibility timeline or marked video would help establish when the
crates become available.

## Einherjar Siegrune entry

`scripts/tests/systems/einherjar_siegrune_entry.lua` identifies the
PacketViewer capture by SHA-256
`4fcade5fbf856aa7889e8139562fd4b59a8f7c1bbc0a1b709cc6fcbab24e79e9`
and the CaptureLogger transcript by SHA-256
`bb48ca02da8d9296abb57f0e171b76a12cb3ff087b430350a543a1bb5b06b993`.
The test also names `toau-einherjar-siegrune-entry-audit-v1.md` as a
follow-up reference.

- `scripts/zones/Hazhalm_Testing_Grounds/npcs/_260.lua` cites zone 78 in
  gate event 2 and the one-hour re-entry value in that event, the
  reservation update and event 3 for the recorded character.
- `scripts/globals/einherjar/lockout.lua` attributes the one-hour override
  for Rhapsody in Azure to the May 2015 Rhapsodies table and BG Wiki's
  Einherjar guide. Other characters use the configured interval.
  `scripts/zones/Nashmau/npcs/Kilusha.lua` uses that rule for
  Kilusha's explanation. The server also uses it to save the lockout.

The test checks gate 17097342, the vacant next slot and neighboring actors,
the reservation and lamp exchange, Kilusha's event 24 and both expiry
calculations. The surrounding actor layout uses historical DAT references.
Unidentified event parameters, chamber HP, encounter composition and loot
rates still need independent observations.
