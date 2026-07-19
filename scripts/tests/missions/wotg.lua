describe('Wings of the Goddess', function()
    ---@type CClientEntityPair
    local player

    --
    -- Setup
    --

    before_each(function()
        player = xi.test.world:spawnPlayer()
        player:setLevel(99)

        -- Mission conflicts
        player:addMission(xi.mission.log_id.ASA, xi.mission.id.asa.BURGEONING_DREAD)
        player:addMission(xi.mission.log_id.ACP, xi.mission.id.acp.A_CRYSTALLINE_PROPHECY_FIN)
        player:addMission(xi.mission.log_id.ROV, xi.mission.id.rov.A_RHAPSODY_FOR_THE_AGES)
        player:addMission(xi.mission.log_id.SOA, xi.mission.id.soa.ABOMINATION)
    end)

    --
    -- Missions
    --

    describe('01 - Cavernous Maws', function()
        local presentMawZones = {
            ['Batallia Downs']       = xi.zone.BATALLIA_DOWNS,
            ['Rolanberry Fields']    = xi.zone.ROLANBERRY_FIELDS,
            ['Sauromugue Champaign'] = xi.zone.SAUROMUGUE_CHAMPAIGN,
        }

        local pastMawZones = set{
            xi.zone.BATALLIA_DOWNS_S,
            xi.zone.ROLANBERRY_FIELDS_S,
            xi.zone.SAUROMUGUE_CHAMPAIGN_S,
        }

        local playerIsInPastMawZone = function()
            return pastMawZones[player:getZoneID()] ~= nil
        end

        local cavernousMawsMissionBody = function(zoneId)
            player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.CAVERNOUS_MAWS)

            player:gotoZone(zoneId)
            player.entities:gotoAndTrigger('Cavernous_Maw', { eventId = 500 })

            player.assert:hasMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.BACK_TO_THE_BEGINNING)
            player.assert:hasKI(xi.ki.PURE_WHITE_FEATHER)
            assert(playerIsInPastMawZone())
        end

        for zoneName, zoneId in pairs(presentMawZones) do
            it(fmt('should trigger the Maw in {}, get the CS, and be sent to a random Maw zone in the past', zoneName), function()
                cavernousMawsMissionBody(zoneId)
            end)
        end
    end)

    -- Phase ordering and event 32004 are asserted from the retail capture summarized in
    -- ffxi-evidence/analysis/wotg-bonds-of-mythril-playable-scaffold-v1-20260719.json
    -- (SHA-256 1fdbed92a6955f0e1266a18e6e7849e45f012bfc88655276c7ee03297e6aab68).
    describe('Bastok quest - Bonds of Mythril', function()
        it('should run Klara and Amon as packet-observed sequential phases', function()
            local throneText = zones[xi.zone.THRONE_ROOM_S].text
            assert(throneText.MEMBERS_OF_YOUR_PARTY == 7905)
            assert(throneText.TIME_LIMIT_FOR_THIS_BATTLE_IS == 7908)
            assert(throneText.ENTERING_THE_BATTLEFIELD_FOR == 7970)

            player:addQuest(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.BONDS_OF_MYTHRIL)
            player:setCharVar('Quest[7][59]Prog', 4)
            player:gotoZone(xi.zone.THRONE_ROOM_S)
            player.bcnm:enter('_4c1', xi.battlefield.id.BONDS_OF_MYTHRIL)

            local mobBase = zones[xi.zone.THRONE_ROOM_S].mob.BONDS_OF_MYTHRIL_KLARA
            local klara   = player.entities:get(mobBase)
            local amon    = player.entities:get(mobBase + 1)
            local zeid    = player.entities:get(mobBase + 2)
            local allies  = player:getBattlefield():getAllies()

            klara.assert:isSpawned()
            amon.assert.no:isSpawned()
            zeid.assert:isSpawned()
            assert(#allies == 1)
            assert(allies[1]:getID() == mobBase + 2)

            player:claimAndKillMob(klara)
            player.events:expect({ eventId = 32004 })
            amon.assert:isSpawned()

            player:claimAndKillMob(amon)
            player.bcnm:expectWin()

            assert(player:getCharVar('Quest[7][59]Prog') == 5)
        end)
    end)

    -- Champion of the Dawn packet log SHA-256:
    -- 0442113ab947fcf6cd36de78bb20dc441e64a17f87157d2ef78c897fc3fbc5fa.
    describe('Epilogue quest - Champion of the Dawn', function()
        it('should complete the packet-proven Nesanica Ring path and clean up its KIs', function()
            player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.A_TOKEN_OF_TROTH)
            player:completeMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.A_TOKEN_OF_TROTH)

            player:gotoZone(xi.zone.WALK_OF_ECHOES)
            player.events:expect({ eventId = 15, finishOption = 0 })
            player.assert:hasQuest(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.CHAMPION_OF_THE_DAWN)

            player:gotoZone(xi.zone.EAST_RONFAURE_S)
            player.entities:gotoAndTrigger('blank_cait')
            player.assert:hasKI(xi.ki.BREATH_OF_DAWN1)

            player:gotoZone(xi.zone.JUGNER_FOREST_S)
            player.entities:gotoAndTrigger('blank_fork')
            player.assert:hasKI(xi.ki.BREATH_OF_DAWN2)

            player:gotoZone(xi.zone.BEAUCEDINE_GLACIER_S)
            player.entities:gotoAndTrigger('blank_fork')
            player.assert:hasKI(xi.ki.BREATH_OF_DAWN3)

            player:gotoZone(xi.zone.WALK_OF_ECHOES)
            player.entities:gotoAndTrigger('_520', { eventId = 16, finishOption = 0 })
            player.entities:gotoAndTrigger('_520', { eventId = 17, finishOption = 0 })
            assert(player:getCharVar('Quest[7][73]Prog') == 2)

            player.bcnm:enter('_520', xi.battlefield.id.CHAMPION_OF_THE_DAWN)
            local caitSith = player.entities:get(zones[xi.zone.WALK_OF_ECHOES].mob.CAIT_SITH_CHAMPION)
            local battlefield = player:getBattlefield()

            caitSith.assert:isSpawned()
            assert(battlefield and battlefield:getTimeLimit() == 900)
            assert(caitSith:getMainLvl() == 80)
            assert(caitSith:getMaxHP() == 22472)
            assert(caitSith:getModelId() == 0x086F)
            assert(math.abs(caitSith:getXPos() + 701.063) < 0.001)
            assert(math.abs(caitSith:getYPos() + 13.270) < 0.001)
            assert(math.abs(caitSith:getZPos() + 141.693) < 0.001)
            assert(caitSith:getRotPos() == 98)
            assert(caitSith:getSpellListId() == 569)
            assert(caitSith:getMobMod(xi.mobMod.SKILL_LIST) == 2101)

            -- The unobserved failure-consumption rule must not make this scaffold
            -- one-shot: all three KIs survive entry and are removed only on success.
            player.assert
                :hasKI(xi.ki.BREATH_OF_DAWN1)
                :hasKI(xi.ki.BREATH_OF_DAWN2)
                :hasKI(xi.ki.BREATH_OF_DAWN3)

            player:claimAndKillMob(caitSith)
            player.bcnm:expectWin()
            assert(player:getCharVar('Quest[7][73]Prog') == 3)

            -- Option 1 is not mapped by this capture.  It must remain non-mutating
            -- rather than guessing an alternative reward.
            player.entities:gotoAndTrigger('_520', { eventId = 18, finishOption = 1 })
            player.assert.no:hasCompletedQuest(
                xi.questLog.CRYSTAL_WAR,
                xi.quest.id.crystalWar.CHAMPION_OF_THE_DAWN
            )
            player.assert.no:hasItem(xi.item.NESANICA_RING)
            assert(player:getCharVar('Quest[7][73]Prog') == 3)

            player.entities:gotoAndTrigger('_520', { eventId = 18, finishOption = 2 })
            player.assert
                :hasCompletedQuest(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.CHAMPION_OF_THE_DAWN)
                :hasItem(xi.item.NESANICA_RING)

            player.assert.no:hasKI(xi.ki.BREATH_OF_DAWN1)
            player.assert.no:hasKI(xi.ki.BREATH_OF_DAWN2)
            player.assert.no:hasKI(xi.ki.BREATH_OF_DAWN3)

            -- The completion title is community-wiki baseline, not packet proof.
            assert(player:hasTitle(xi.title.LIGHT_OF_DAWN))
        end)
    end)

    -- A Forbidden Reunion packet log SHA-256:
    -- b1e5c840fe3320df78a32431bfba07e9102b02a8353b2fe87f912155371824d4.
    describe('Epilogue quest - A Forbidden Reunion', function()
        it('should run the captured quest, ally, enemy pair, and reward flow', function()
            player:addQuest(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.CHAMPION_OF_THE_DAWN)
            player:completeQuest(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.CHAMPION_OF_THE_DAWN)
            player:addKeyItem(xi.ki.SAN_DORIA_TRUST_PERMIT)

            player:gotoZone(xi.zone.WALK_OF_ECHOES)
            player.events:expect({ eventId = 123, finishOption = 0 })
            player.assert:hasQuest(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.A_FORBIDDEN_REUNION)

            player.entities:gotoAndTrigger('_521', { eventId = 124, finishOption = 0 })
            player.assert:hasKI(xi.ki.BUTTERFLY_SHAPED_KEY)
            assert(player:getCharVar('Quest[7][75]Prog') == 1)

            player:addStatusEffect(xi.effect.PROTECT, { power = 20, duration = 300, origin = player })
            player.assert:hasEffect(xi.effect.PROTECT)
            player.bcnm:enter('_521', xi.battlefield.id.A_FORBIDDEN_REUNION)

            local battlefield = player:getBattlefield()
            local allies      = battlefield:getAllies()
            local lilisette   = player.entities:get(zones[xi.zone.WALK_OF_ECHOES].mob.LILISETTE_FORBIDDEN)
            local gloomtalon  = player.entities:get(zones[xi.zone.WALK_OF_ECHOES].mob.GLOOMTALON)
            local gloomscale  = player.entities:get(zones[xi.zone.WALK_OF_ECHOES].mob.GLOOMSCALE)

            assert(battlefield:getTimeLimit() == 1800)
            assert(#allies == 1)
            assert(allies[1]:getID() == lilisette:getID())
            lilisette.assert:isSpawned()
            gloomtalon.assert:isSpawned()
            gloomscale.assert:isSpawned()

            player.assert.no:hasKI(xi.ki.BUTTERFLY_SHAPED_KEY)
            player.assert.no:hasEffect(xi.effect.PROTECT)

            assert(lilisette:getMainLvl() == 99)
            assert(lilisette:getModelId() == 0x088F)
            assert(math.abs(lilisette:getXPos() + 698.380) < 0.001)
            assert(math.abs(lilisette:getYPos() + 13.849) < 0.001)
            assert(math.abs(lilisette:getZPos() + 159.276) < 0.001)
            assert(lilisette:getRotPos() == 197)

            assert(gloomtalon:getMainLvl() == 99)
            assert(gloomtalon:getMaxHP() == 50078)
            assert(gloomtalon:getModelId() == 0x080B)
            assert(gloomtalon:getMobMod(xi.mobMod.SKILL_LIST) == 467)
            assert(math.abs(gloomtalon:getXPos() + 698.777) < 0.001)
            assert(math.abs(gloomtalon:getYPos() + 13.270) < 0.001)
            assert(math.abs(gloomtalon:getZPos() + 155.432) < 0.001)
            assert(gloomtalon:getRotPos() == 139)

            assert(gloomscale:getMainLvl() == 99)
            assert(gloomscale:getMaxHP() == 65270)
            assert(gloomscale:getModelId() == 0x087E)
            assert(gloomscale:getMobMod(xi.mobMod.SKILL_LIST) == 470)
            assert(math.abs(gloomscale:getXPos() + 697.382) < 0.001)
            assert(math.abs(gloomscale:getYPos() + 13.270) < 0.001)
            assert(math.abs(gloomscale:getZPos() + 152.388) < 0.001)
            assert(gloomscale:getRotPos() == 253)

            player:claimAndKillMob(gloomtalon)
            assert(player:getBattlefield() ~= nil)
            player:claimAndKillMob(gloomscale)
            player.bcnm:expectWin()
            assert(player:getCharVar('Quest[7][75]Prog') == 2)

            player:gotoZone(xi.zone.GRAUBERG_S)
            player:gotoZone(xi.zone.WALK_OF_ECHOES)
            player.events:expect({ eventId = 127, finishOption = 0 })

            player.assert
                :hasCompletedQuest(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.A_FORBIDDEN_REUNION)
                :hasItem(xi.item.CIPHER_OF_LILISETTES_ALTER_EGO)

            assert(player:hasSpell(xi.magic.spell.ATOMOS))
            assert(player:hasTitle(xi.title.HEIR_OF_ETERNITY))
        end)

        it('should fail the battlefield if allied Lilisette is defeated', function()
            -- Lilisette's essential-ally rule is community baseline from permanent
            -- BG Wiki revision 748994; the one retail capture is a successful run.
            player:addQuest(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.A_FORBIDDEN_REUNION)
            player:setCharVar('Quest[7][75]Prog', 1)
            player:addKeyItem(xi.ki.BUTTERFLY_SHAPED_KEY)
            player:gotoZone(xi.zone.WALK_OF_ECHOES)
            player.bcnm:enter('_521', xi.battlefield.id.A_FORBIDDEN_REUNION)

            local battlefield = player:getBattlefield()
            local lilisette   = player.entities:get(zones[xi.zone.WALK_OF_ECHOES].mob.LILISETTE_FORBIDDEN)

            lilisette:setHP(0)
            xi.test.world:skipTime(1)
            xi.test.world:tick()
            assert(battlefield:getStatus() == xi.battlefield.status.LOST)
        end)
    end)
end)
