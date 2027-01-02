# Wings of the Goddess evidence guide

Merge `0539bfd957` brought in `2dc42ff644` over first parent `7dcb17076c`.
All 54 changed files still match the merge at `f8880c15b9`. Links below
resolve from this guide and line numbers refer to that snapshot.

This review checked repository comments and test definitions only. Every
retail observation below is an inherited claim. The SHA-256 values identify
the cited materials for follow-up. The original captures, client tables,
reports and external pages remain unverified here. Community references
describe baselines. Tests document intended server behavior. This review
did not run them. Earlier commit `b2411304a5` added the linked
[instance tests](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/tests/systems/instances.lua#L4).

## Mission progression and encounters

### 12. [Affairs of State](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/missions/wotg/12_Affairs_of_State.lua#L37)

Observation 349 ties event 175 to the Bastok-first route. The leading
value varies with Campaign allegiance. The reverse route's event 178
selector is inferred. The second value varies between 7 and 27 for
unknown reasons. [Tests](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/tests/missions/wotg.lua#L24) cover both orders and the letter reward.

- PacketViewer `5faee0280773f5c23160d634287540e936ddd00474dab3e09a6452af716cf8b7`
- Normalized `317b6f6123f02b6667bb4c275283d45c68c4e351488ebb1d934790bbd18d779a`

### 14. [A Nation on the Brink](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/missions/wotg/14_A_Nation_on_the_Brink.lua#L57)

Observations 268 and 4085 cover the hatch and registration. The
[Everbloom Hollow instance](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/zones/Everbloom_Hollow/instances/a_nation_on_the_brink.lua#L209) treats 18491 and 18500 as one
success. The allied march began after 132 seconds in one run. Gwajboj
used [Invincible](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/zones/Everbloom_Hollow/mobs/One-eyed_Gwajboj.lua#L12) near 58% HP once. Neither value establishes
a general trigger. [BG Wiki](https://www.bg-wiki.com/ffxi/A_Nation_on_the_Brink) revision 668354 supplies the party and
Sleep rules. [Mission tests](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/tests/missions/wotg.lua#L116) set victory state to check the
4/20/21/22 event chain. [Instance tests](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/tests/systems/instances.lua#L297) cover staging,
wing order, ally victory and a failure safeguard. A retail failure
payload is still missing.

- Packet and actions `c33ef97da0f8fc30ca7a10af8f3cd60d0044cc8d080df3d73be13b719e826d9b`
- Normalized `fb0b512b692dfbca81324b3cdd99b66deca2313fa12e929afd7b370114d33286`
- EventView `d38ac3ab248a97555ae7819291a6712b6eb62d49e5a50cd88ce72e802bbcc8c1`

### 18. [Traitor in the Midst](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/missions/wotg/18_Traitor_in_the_Midst.lua#L34)

Two traces single out event 11 with work0 equal to 1. The finale's race
selector comes from `ROM/20/73.DAT`. The [July 2022 update](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/missions/wotg/18_Traitor_in_the_Midst.lua#L74)
supports immediate retries. The samples predate the April 2025 facing
change, leaving current odds open. [Tests](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/tests/missions/wotg.lua#L152) cover inputs,
retry, success tracking and the finale.

- Normalized run A `ac495557db8eb428318f297333664d0e45fbb4cb55421b9e8b2c9954f52aad15`
- Normalized run B `fec14e360c18ea79f5b6013fc07cd0d9384fe6aca4299866fcf230c90f5ef3c6`

### 19. [Betrayal at Beaucedine](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/missions/wotg/19_Betrayal_at_Beaucedine.lua#L53)

[Count Halphas](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/zones/Beaucedine_Glacier_%5BS%5D/mobs/Count_Halphas.lua#L12) and four adds share speed 70. The adds use
distinct elements. Observations 39885-39940 show surviving adds reaching
zero HP on victory. [BG Wiki](https://www.bg-wiki.com/ffxi/Betrayal_at_Beaucedine) revision 729101 supplies the Count-only Sleep rule.
Event 16 arguments, the full move pool and the single death message for
two adds need more evidence. [Tests](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/tests/missions/wotg.lua#L261) cover the fight, surviving
adds, reset and event 30.

- PacketViewer `0a64ed1883a617fbf6c0a3018bf247bd344d825abac5e21228c84cbba636f604`
- Activity report `427d60948ab145c6a3e83e6fca09044d35b26eea7b3af71aeb1062fb381ea62b`

### 20. [On Thin Ice](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/missions/wotg/20_On_Thin_Ice.lua#L28)

Event 147 carries allegiance and 56. The [Bastok case](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/tests/missions/wotg.lua#L353)
checks the arguments and advancement without an item. Other
allegiances need separate confirmation.

- Packet `80eb7c5fc6a0f849568a44c0aa69a90ddf3cf22c5c7a4e5a30090df9d5f57338`
- Normalized `0a0bfde42bab826ec15370ee4659534a1ce3396c123ce6d1b5c4be47c6cfda57`
- Dossier `c94702665f7c56d85ce55573a7689f0deb094a0dabeda7e796cc47730e056d80`

### 21. [Proof of Valor](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/missions/wotg/21_Proof_of_Valor.lua#L153)

Observations 3571, 4241 and 5209 cover events 115, 118 and 116.
[Tests](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/tests/missions/wotg.lua#L403) check these free signatures. The [scoring report](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/missions/wotg/21_Proof_of_Valor.lua#L424)
attributes petition gains of 6, 4, 6 and 6 to events 125-128. Test
partial scores through event finish and recheck single-bolt trades
and the greens formula.

- Packet `6cb13efd78f0cd5d5a1e11d7892c136c3046b49ae24ede51af78209165b4e823`
- Normalized `970ab56dff4339d4d198c8db2854c72843a057c91c9b3a0cdcc6b1ea8ff35c73`
- Scoring report `4e7c41a3798741d2bdace44516c4322476209fcb5412229cb256451394d837be`

### 22. [A Sanguinary Prelude](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/missions/wotg/22_A_Sanguinary_Prelude.lua#L24)

Event 17 starts before the current and completed mission updates
(observations 304 and 316). The Aroma Bug follows successful finish.
[Tests](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/tests/missions/wotg.lua#L462) check ordering and the pending reward. Disconnects,
re-entry and nonzero finish options remain open.

- Packet `9897eb7be99882c29536107f3550e86693e78dc8c6f748472596d1fbcaed4626`
- Normalized `a7ff3f8279fe1b259b1a26558b4b625e003ce552734522bbc7b6e0f3656a331a`

### 23. [Dungeons and Dancers](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/missions/wotg/23_Dungeons_and_Dancers.lua#L30)

Observations 136 and 791 cover introduction and entry. The
[instance](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/zones/Everbloom_Hollow/instances/dungeons_and_dancers.lua#L114) follows two explosive slots at 1577-1578 and
one success at 19710/19716. [Interaction logic](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/zones/Everbloom_Hollow/dungeons_and_dancers.lua#L17) accounts for
shifted target IDs. [BG Wiki](https://www.bg-wiki.com/ffxi/Dungeons_and_Dancers) revision 732849 supports retry and party
exit. The five-minute Goblin respawn is provisional. Red and blue
detonation routes need captures. [Mission](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/tests/missions/wotg.lua#L552) and
[system tests](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/tests/systems/dungeons_and_dancers.lua#L85) cover reissue, seven walls, green detonation,
ratstails, party exit and failure.

- Packet `974ccf94637d0fb4975796a311fdf3530eac361d807b77be4530088975dfac44`
- Normalized `4e193ae057ef1474873f97cb58936aef93566b60a570fe32762ce6665c5a326e`

### 24. [Distorter of Time](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/missions/wotg/24_Distorter_of_Time.lua#L37)

Observations 94 and 21167 identify registration event 24. Both
attempts finish event 10000 with option 0. The [instance](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/zones/Ruhotz_Silvermines/instances/distorter_of_time.lua#L196)
distinguishes failure code 500 from success code 300. [BG Wiki](https://www.bg-wiki.com/ffxi/Distorter_of_Time) revision 731438
and the attempt order inform next-day retry. The [actor test](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/tests/systems/instances.lua#L4)
forces Soul Vacuum and Soul Infusion. Natural recurrence, Atomos
targetability and the full failure-to-retry cycle need checks.

- The [source note](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/zones/Ruhotz_Silvermines/instances/distorter_of_time.lua#L6) names `wotg-distorter-outcome-v1` and gives
  only the prefix `6d7fb117` for the mission-24 source.

### 25. [The Will of the World](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/missions/wotg/25_The_Will_of_the_World.lua#L31)

Observations 1221-1223 place event 149 before the mission update.
[Tests](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/tests/missions/wotg.lua#L605) check advancement and repeat finish handling. The
source of work1 remains unclear. Title 616 comes from wiki descriptions
and needs a post-event status refresh.

- Packet `20cf1a054b1e807c4d4c4de1d0e6b7970581167aa9139c8dc7c4cd6a9b6fcd59`
- Normalized `0d13c54f745e21347eaf48190f47531adbebebf8f200a47184220aa990fa5d98`

### 26-27. [Fate in Haze](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/missions/wotg/26_Fate_in_Haze.lua#L31) and [The Scent of Battle](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/missions/wotg/27_The_Scent_of_Battle.lua#L34)

Observations 91 and 1350-1474 trace the handoff through event 154.
Event 155 updates at 1605-1609 and resyncs at 2099-2106. Gate event
9 advances at start (8595-8597). [Handoff tests](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/tests/missions/wotg.lua#L669) include
reconnect recovery. [Gate tests](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/tests/missions/wotg.lua#L864) cover update timing.
The recovery policy and alternate allegiance messages need retail checks.

- Shared packet `2ddfe1d00ba5e492edc85e78c4bfed7fc3f2812b4519713d8d9f3a54f75728ed`
- Shared normalized stream `1117c97107d0110eab7bb4d50832667c069164d6958356d1ff52f6f7f7c8b74d`

### 29. [A Hawk in Repose](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/missions/wotg/29_A_Hawk_in_Repose.lua#L34)

Observations 40 and 304 describe the gravestone events. Observations
1276-1277 give current-before-completed order. The [trade test](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/tests/missions/wotg.lua#L914)
checks both events and completion. Repeat event 503 with another
race and allegiance to isolate variable fields.

- Packet `556c2c469e77396b73ca82187f0e7ce3251539cd4fdc367f004b382e71a61ead`
- Normalized `ba343c899453fe47929401478e61938c128a271b2679534cfae568003fb481bd`

### 30. [The Battle of Xarcabard](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/missions/wotg/30_The_Battle_of_Xarcabard.lua#L29)

Observation 3784 covers the eight Rally Point event 18 parameters.
The [test](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/tests/missions/wotg.lua#L1009) checks the preceding event 17 and completion.
Its two-scene description cites [BG Wiki](https://www.bg-wiki.com/ffxi/The_Battle_of_Xarcabard_%28Mission%29) revision 667260. Independent evidence
for the full sequence remains open.

- Packet `566b3c56480bc9bbb4f82e29d2ee54a49da9ab8b2d01173abb8c78e77df45b61`
- Normalized `aa87a3a4cadb6ed9ff6a51deff9457cf38755997cb5da97e079b0fe7a7b17abc`

## Bastok quests

### 6. [Fire in the Hole](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/quests/crystalWar/WOTG_BAS_6_Fire_in_the_Hole.lua#L117)

The [escort](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/zones/Ruhotz_Silvermines/instances/fire_in_the_hole.lua#L6) starts on speaking to [Adelheid](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/zones/Ruhotz_Silvermines/mobs/Adelheid.lua#L15).
The route and reused wave actors come from 0x00E updates. Both
outcomes use event 10000 and the zone-88 return comes from 0x00A.
[Tests](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/tests/systems/instances.lua#L126) check escort start, wave reuse and both outcomes.
The wiki references lack revision IDs. Turret targeting, message
7511 and the distribution of delays need more runs.

- Generated report from audit commit `e65d42b` `fd3fa91c86b5d1a25051a0dd8a53ab8d8c80a4095bef0ef24428d59ebe7da17f`

### 10-11. [What Price Loyalty](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/quests/crystalWar/WOTG_BAS_10_What_Price_Loyalty.lua#L214) and [The Truth Lies Hid](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/quests/crystalWar/WOTG_BAS_11_The_Truth_Lies_Hid.lua#L89)

[BG Wiki](https://www.bg-wiki.com/ffxi/The_Truth_Lies_Hid) revision 729040 supplies the day and rezone requirements after a
successful reward. Observations 38823, 44446, 52468 and 60108 give
the imp selectors. Sequence 60101 supports retaining the Elixir.
[Tests](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/tests/missions/wotg.lua#L1051) cover inventory failure, prerequisites, both trade
outcomes and day rollover. Imp cutscene hate loss remains unsettled.
The [predecessor instance](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/quests/crystalWar/WOTG_BAS_10_What_Price_Loyalty.lua#L170) is still marked unimplemented.

- Packet `78205153f210a54c976ab85c9be08a07e8117b340743f7717d12c5f2dff79ecd`
- Normalized `c125a8e81f8ce02ac25a4bec4f70e8fa463054f9d40b3833a981bd6841bb1d34`

### 12. [Bonds of Mythril](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/quests/crystalWar/WOTG_BAS_12_Bonds_of_Mythril.lua#L148)

[Battlefield 354](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/battlefields/Throne_Room_%5BS%5D/bonds_of_mythril.lua#L5) runs for up to 30 minutes. Sequences 18016,
18520 and 18538 place event 32004 between Klara's defeat and Amon's
activation. Sequences 25893-26714 tie quest advancement to victory
event 32001 finishing. [Zeid](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/zones/Throne_Room_%5BS%5D/mobs/Zeid.lua#L8) acted against Klara only.
[FFXIclopedia](https://ffxiclopedia.fandom.com/wiki/Bonds_of_Mythril) revision 1792399 supplies the ally death rule. [Tests](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/tests/missions/wotg.lua#L1224)
check actor identity, phases and advancement. Opening positions,
Rosary and Doom mechanics need fresh evidence.

- Report `wotg-bonds-of-mythril-playable-scaffold-v1-20260719.json` `1fdbed92a6955f0e1266a18e6e7849e45f012bfc88655276c7ee03297e6aab68`
- Normalized `7ad4363aa546db5c03f100fea6d5b6fc8b0b3efddb82db11c6c55242c82d4729`
- Capture `f19d279d7baec073e015cb512cfdb5199d961f4e142c59716eeadca7ac56cf82`
- [Client dialogue table 156](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/zones/Throne_Room_%5BS%5D/IDs.lua#L19) `71bb0d45a6b6acf99c7e268cfe5b1eb7fa81cf709ccb281df8174c568afd3f34`

## Walk of Echoes epilogue

### [Champion of the Dawn](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/quests/crystalWar/Champion_of_the_Dawn.lua#L10)

The log starts during event 15 and covers events 16-18, three key
items, [Cait Sith in battlefield 388](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/battlefields/Walk_of_Echoes/champion_of_the_dawn.lua#L5), the 15-minute limit
and option 2 granting Nesanica Ring. [BG Wiki](https://www.bg-wiki.com/ffxi/Champion_of_the_Dawn) revision 759846 and the quest
list give A Token of Troth as the prerequisite and Light of Dawn as the title. [Tests](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/tests/missions/wotg.lua#L1261) check
option 1 leaves progress intact and option 2 completes the quest.
The start trigger, failure costs and rewards for 1 and 3 remain open.

- Packet log `0442113ab947fcf6cd36de78bb20dc441e64a17f87157d2ef78c897fc3fbc5fa`
- [Cait Sith actor record](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/zones/Walk_of_Echoes/IDs.lua#L40) `49829dc8c2b7d5fa90608817f763935acc3b6e1ff79ee5be3a430acc36f923ac`
- Community quest list `300f507d09081f2de67ac0e3c34a016605a35a640957c14d0fabe750ccc40e7e`

### [A Forbidden Reunion](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/quests/crystalWar/A_Forbidden_Reunion.lua#L7)

Events 123 and 124 lead to the key and [battle](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/battlefields/Walk_of_Echoes/a_forbidden_reunion.lua#L5). Entry consumes
the key and removes Shell and Protect. The log places victory after
both enemies fall, followed by event 127, Atomos and Cipher Lilisette. The
[SQL mapping](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/sql/bcnm_info.sql#L158) infers 389 from menu index 3 beside 388. [BG Wiki](https://www.bg-wiki.com/ffxi/A_Forbidden_Reunion) revision 748994 supplies prerequisites, retries, helper eligibility and the
ally loss rule. The listed prerequisites include Champion of the Dawn
and a Trust permit. The listed title is Heir of Eternity. [Tests](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/tests/missions/wotg.lua#L1340) include victory and Lilisette's death.
Her transformation and Gloomscale's aura need further evidence.

Recheck the [unlock message](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/zones/Walk_of_Echoes/IDs.lua#L32) against the current client.
The comment maps historical message 8233 to 8257. The [quest](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/quests/crystalWar/A_Forbidden_Reunion.lua#L120)
uses `ATOMOS_UNLOCKED`, set to 8258.

- Packet log `b1e5c840fe3320df78a32431bfba07e9102b02a8353b2fe87f912155371824d4`
- Actions `44d663717428e9bbeb4f07c0b40c0ced7f9ccbde09917aaee9ce6ee4cea7607d`
- Actors `2a0bdd9b50670ab57a0f973c6f3b2efc0f0e5c7a60435d3b1e31fa256485508c`
- Client zone 182 entities `b2e60733f6a4d3c89c082b310e4dc382b785b08b59de8af6a3da34c8ca24e985`
- [Client dialogue table 182](https://github.com/Hokuten85/lsb-server/blob/f8880c15b90ac5bf3eb8836fbe58c7b5b1f19b6b/scripts/zones/Walk_of_Echoes/IDs.lua#L21) `800e17baa10dd03691f0888e1509b5f5ad77a645bfc818776c3207054fb9abee`
