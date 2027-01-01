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

    describe('12 - Affairs of State', function()
        local function eventParameters()
            local eventPacket
            for _, packet in ipairs(player.packets:getIncoming()) do
                if packet.type == 0x034 then
                    eventPacket = packet
                end
            end

            assert(eventPacket, 'expected an incoming 0x034 event packet')
            local parameters = {}
            for index = 1, 8 do
                local offset = 8 + (index - 1) * 4
                local value =
                    eventPacket.data[offset] +
                    eventPacket.data[offset + 1] * 0x100 +
                    eventPacket.data[offset + 2] * 0x10000 +
                    eventPacket.data[offset + 3] * 0x1000000

                parameters[index] = value >= 0x80000000 and value - 0x100000000 or value
            end

            return parameters
        end

        it('runs the captured Bastok-first route and reward flow', function()
            player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.AFFAIRS_OF_STATE)
            player:setCampaignAllegiance(2)
            player:gotoZone(xi.zone.BASTOK_MARKETS_S)
            player.packets:clear()

            player.entities:gotoAndTrigger('Radford', { eventId = 175, finishOption = 0 })
            local first = eventParameters()
            -- Retail observation 349 in normalized SHA
            -- 317b6f6123f02b6667bb4c275283d45c68c4e351488ebb1d934790bbd18d779a.
            assert(first[1] == 2)
            assert(first[2] == 27)
            assert(first[3] == 0)
            assert(first[7] == 1)
            assert(first[8] == 4095)
            assert(player:getMissionStatus(xi.mission.log_id.WOTG) == 1)

            player.packets:clear()
            player.entities:gotoAndTrigger('Radford', { eventId = 177, finishOption = 0 })
            local reminder = eventParameters()
            assert(reminder[1] == 87)
            assert(reminder[2] == 55)
            assert(reminder[3] == 0)
            assert(reminder[7] == 1)
            assert(reminder[8] == 4095)

            player:gotoZone(xi.zone.WINDURST_WATERS_S)
            player.entities:gotoAndTrigger('Velda-Galda', { eventId = 179, finishOption = 0 })
            player.assert
                :hasCompletedMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.AFFAIRS_OF_STATE)
                :hasMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.BORNE_BY_THE_WIND)
                :hasKI(xi.keyItem.COUNT_BORELS_LETTER)
        end)

        it('uses the current Campaign allegiance in captured event 175', function()
            player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.AFFAIRS_OF_STATE)
            player:setCampaignAllegiance(1)
            player:gotoZone(xi.zone.BASTOK_MARKETS_S)
            player.packets:clear()

            player.entities:gotoAndTrigger('Radford', { eventId = 175, finishOption = 0 })

            -- Two retail event-175 observations contain leading values 1 and 2; a constant 2
            -- cannot reproduce both packets.  The captured dialogue identifies value 2 as Bastok.
            assert(eventParameters()[1] == 1)
        end)

        it('keeps the wiki-supported Windurst-first route playable', function()
            player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.AFFAIRS_OF_STATE)
            player:setCampaignAllegiance(1)
            player:gotoZone(xi.zone.WINDURST_WATERS_S)
            player.packets:clear()

            player.entities:gotoAndTrigger('Velda-Galda', { eventId = 178, finishOption = 0 })
            assert(eventParameters()[1] == 1)
            assert(player:getMissionStatus(xi.mission.log_id.WOTG) == 1)
            player.entities:gotoAndTrigger('Velda-Galda', { eventId = 180, finishOption = 0 })

            player:gotoZone(xi.zone.BASTOK_MARKETS_S)
            player.entities:gotoAndTrigger('Radford', { eventId = 176, finishOption = 0 })
            player.assert
                :hasCompletedMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.AFFAIRS_OF_STATE)
                :hasMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.BORNE_BY_THE_WIND)
                :hasKI(xi.keyItem.COUNT_BORELS_LETTER)
        end)
    end)

    -- A Nation on the Brink: 0x034 observations 268/4085/18491/18500 from packet
    -- SHA c33ef97da0f8fc30ca7a10af8f3cd60d0044cc8d080df3d73be13b719e826d9b;
    -- normalized SHA fb0b512b692dfbca81324b3cdd99b66deca2313fa12e929afd7b370114d33286;
    -- post-win event 4/20/21/22 chain from EventView SHA
    -- d38ac3ab248a97555ae7819291a6712b6eb62d49e5a50cd88ce72e802bbcc8c1.
    describe('14 - A Nation on the Brink', function()
        it('runs the captured introduction and four-cutscene reward chain', function()
            player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.A_NATION_ON_THE_BRINK)
            player:addKeyItem(xi.keyItem.UNDERPASS_HATCH_KEY)
            player:setCampaignAllegiance(2)
            player:gotoZone(xi.zone.BATALLIA_DOWNS_S)

            player.entities:gotoAndTrigger('Underpass_Hatch', { eventId = 3, finishOption = 0 })
            assert(player:getMissionStatus(xi.mission.log_id.WOTG) == 1)

            -- Instance completion owns this transition.  The system-instance tests
            -- exercise the packet-derived battle and exact event10000 parameters.
            player:setMissionStatus(xi.mission.log_id.WOTG, 2)
            player:delKeyItem(xi.keyItem.UNDERPASS_HATCH_KEY)
            player:gotoZone(xi.zone.MHAURA)
            player:gotoZone(xi.zone.BATALLIA_DOWNS_S)

            player.events:expect({ eventId = 4, finishOption = 1 })
            player.events:expect({ eventId = 20, finishOption = 0 })
            player.events:expect({ eventId = 21, finishOption = 0 })
            player.events:expect({ eventId = 22, finishOption = 0 })

            player.assert
                :hasCompletedMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.A_NATION_ON_THE_BRINK)
                :hasMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.CROSSROADS_OF_TIME)
                :hasItem(xi.item.JEUNOAN_FLAG)

            assert(player:hasTitle(xi.title.BATTLE_OF_JEUNO_VETERAN))
        end)
    end)

    -- Traitor in the Midst normalized retail packet sources:
    -- Raguza SHA ac495557db8eb428318f297333664d0e45fbb4cb55421b9e8b2c9954f52aad15;
    -- Damisha SHA fec14e360c18ea79f5b6013fc07cd0d9384fe6aca4299866fcf230c90f5ef3c6.
    describe('18 - Traitor in the Midst', function()
        local function eventParameters()
            local eventPacket
            for _, packet in ipairs(player.packets:getIncoming()) do
                if packet.type == 0x034 then
                    eventPacket = packet
                end
            end

            assert(eventPacket, 'expected an incoming 0x034 event packet')
            local parameters = {}
            for index = 1, 8 do
                local offset = 8 + (index - 1) * 4
                local value =
                    eventPacket.data[offset] +
                    eventPacket.data[offset + 1] * 0x100 +
                    eventPacket.data[offset + 2] * 0x10000 +
                    eventPacket.data[offset + 3] * 0x1000000

                parameters[index] = value >= 0x80000000 and value - 0x100000000 or value
            end

            return parameters
        end

        local function prepareMission()
            player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.TRAITOR_IN_THE_MIDST)
            player:gotoZone(xi.zone.BEAUCEDINE_GLACIER_S)
        end

        it('sends each captured minigame event input, including Coig work0=1', function()
            prepareMission()

            local games =
            {
                { name = 'Regal_Pawprints_3', eventId =  8, work0 = 0 },
                { name = 'Regal_Pawprints_4', eventId =  9, work0 = 0 },
                { name = 'Regal_Pawprints_5', eventId = 10, work0 = 0 },
                { name = 'Regal_Pawprints_6', eventId = 11, work0 = 1 },
                { name = 'Regal_Pawprints_7', eventId = 12, work0 = 0 },
            }

            for _, game in ipairs(games) do
                player.packets:clear()
                player.entities:gotoAndTrigger(game.name, { eventId = game.eventId, finishOption = 0 })
                assert(eventParameters()[1] == game.work0)
            end
        end)

        it('permits immediate retries and records only successful minigames', function()
            prepareMission()

            player.entities:gotoAndTrigger('Regal_Pawprints_3')
            player.events:update(8, 1)
            player.events:finish(8, 2)
            assert(player:getCharVar('Mission[5][17]Status') == 0)

            -- Retail option 2 is a failed attempt and option 0 is a cancel.  Both
            -- packet traces return immediately to a state where the actor can restart.
            player.entities:gotoAndTrigger('Regal_Pawprints_3', { eventId = 8, finishOption = 0 })
            assert(player:getCharVar('Mission[5][17]Status') == 0)

            local games =
            {
                { name = 'Regal_Pawprints_3', eventId =  8, wait = true  },
                { name = 'Regal_Pawprints_4', eventId =  9, wait = true  },
                { name = 'Regal_Pawprints_5', eventId = 10, wait = true  },
                { name = 'Regal_Pawprints_6', eventId = 11, wait = false },
                { name = 'Regal_Pawprints_7', eventId = 12, wait = false },
            }

            for _, game in ipairs(games) do
                player.entities:gotoAndTrigger(game.name)
                player.events:update(game.eventId, 1)
                if game.wait then
                    -- The production guard uses wall-clock GetSystemTime rather than
                    -- simulation time, so place its private start time 21 seconds ago.
                    player:setLocalVar('Mission[5][17]Timer', GetSystemTime() - 21)
                end

                player.events:finish(game.eventId, 1)
            end

            assert(player:getCharVar('Mission[5][17]Status') == 31)
        end)

        it('uses the player race for the DAT-dependent finale and advances the mission', function()
            prepareMission()
            player:setCharVar('Mission[5][17]Status', 31)
            player.packets:clear()

            player.entities:gotoAndTrigger('Regal_Pawprints_1')
            local parameters = eventParameters()
            assert(parameters[1] == 136)
            assert(parameters[2] == 300)
            assert(parameters[3] == player:getRace())
            assert(parameters[4] == 100)
            assert(parameters[6] == 9306117)
            player.events:finish(14, 0)

            player.assert
                :hasCompletedMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.TRAITOR_IN_THE_MIDST)
                :hasMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.BETRAYAL_AT_BEAUCEDINE)
        end)
    end)

    -- Betrayal at Beaucedine packet source SHA-256:
    -- 0a64ed1883a617fbf6c0a3018bf247bd344d825abac5e21228c84cbba636f604;
    -- canonical state-rich activity report SHA-256:
    -- 427d60948ab145c6a3e83e6fca09044d35b26eea7b3af71aeb1062fb381ea62b.
    describe('19 - Betrayal at Beaucedine', function()
        it('runs the retail encounter and kills surviving adds instead of fading them', function()
            player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.BETRAYAL_AT_BEAUCEDINE)
            player:gotoZone(xi.zone.BEAUCEDINE_GLACIER_S)
            player.entities:gotoAndTrigger('Regal_Pawprints_2', { eventId = 15, finishOption = 0 })
            assert(player:getCharVar('Mission[5][18]Status') == 1)

            player.entities:gotoAndTrigger('Regal_Pawprints_2')

            local countId = 17334540
            local count   = player.entities:get(countId)
            local mobs    = { count }
            local expected =
            {
                { -20.187, -41.398, -213.457,  32, 11000, 573 },
                { -18.810, -40.673, -217.777, 187,  2700, 574 },
                { -16.591, -40.861, -215.976,  50,  2700, 575 },
                { -18.039, -40.550, -215.431,  31,  2700, 576 },
                { -18.041, -41.726, -216.919, 101,  2700, 577 },
            }

            for offset = 1, 4 do
                mobs[offset + 1] = player.entities:get(countId + offset)
            end

            -- Hidden/spawn 0x00E states in the packet source establish these spawn anchors,
            -- rotations, level, speed, and five distinct spell capabilities.
            for index, mob in ipairs(mobs) do
                local values = expected[index]
                local spawn  = mob:getSpawnPos()
                mob.assert:isSpawned()
                assert(mob:getMainLvl() == 75)
                assert(mob:getMainJob() == xi.job.BLM)
                assert(mob:getMaxHP() == values[5], fmt('{} max HP {} != {}', mob:getName(), mob:getMaxHP(), values[5]))
                assert(mob:getSpellListId() == values[6])
                assert(mob:getBaseSpeed() == 70)
                assert(mob:getSpeed() == 70)
                assert(math.abs(spawn.x - values[1]) < 0.001,
                    fmt('{} spawn X {} != {}', mob:getName(), spawn.x, values[1]))
                assert(math.abs(spawn.y - values[2]) < 0.001,
                    fmt('{} spawn Y {} != {}', mob:getName(), spawn.y, values[2]))
                assert(math.abs(spawn.z - values[3]) < 0.001,
                    fmt('{} spawn Z {} != {}', mob:getName(), spawn.z, values[3]))
                assert(spawn.rot == values[4],
                    fmt('{} spawn rotation {} != {}', mob:getName(), spawn.rot, values[4]))
            end

            -- Count-only sleep immunity is permanent BG Wiki revision 729101 baseline.
            assert(count:hasImmunity(xi.immunity.DARK_SLEEP))
            assert(count:hasImmunity(xi.immunity.LIGHT_SLEEP))
            for index = 2, 5 do
                assert(not mobs[index]:hasImmunity(xi.immunity.DARK_SLEEP))
                assert(not mobs[index]:hasImmunity(xi.immunity.LIGHT_SLEEP))
            end

            player:claimAndKillMob(mobs[2])
            assert(player:getCharVar('Mission[5][18]Status') == 1)

            player:claimAndKillMob(count)
            assert(player:getCharVar('Mission[5][18]Status') == 2)

            -- Retail observations 39939/39940 retain both survivors with despawn=false,
            -- server status 3, and HPP 0.  Direct DespawnMob would fail this boundary.
            for index = 3, 5 do
                assert(mobs[index]:getHP() == 0)
                assert(mobs[index]:getMobMod(xi.mobMod.EXP_BONUS) == -100)
                assert(mobs[index]:getMobMod(xi.mobMod.NO_DROPS) == 1)
                mobs[index].assert:isSpawned()
            end
        end)

        it('completes through the captured event 16, same-zone reset, and event 30 shape', function()
            player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.BETRAYAL_AT_BEAUCEDINE)
            player:setCharVar('Mission[5][18]Status', 2)
            player:gotoZone(xi.zone.BEAUCEDINE_GLACIER_S)

            -- The one-run event-16 tuple is intentionally not asserted: installed DAT tracing
            -- proves its dynamic slot takes the same default branch as the current parameters.
            player.entities:gotoAndTrigger('Regal_Pawprints_2', { eventId = 16, finishOption = 0 })
            assert(player:getCharVar('Mission[5][18]Status') == 3)

            player.events:expect({ eventId = 30, finishOption = 0 })
            player.assert
                :hasCompletedMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.BETRAYAL_AT_BEAUCEDINE)
                :hasMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.ON_THIN_ICE)
        end)
    end)

    -- On Thin Ice packet source SHA-256:
    -- 80eb7c5fc6a0f849568a44c0aa69a90ddf3cf22c5c7a4e5a30090df9d5f57338;
    -- normalized observation SHA-256:
    -- 0a0bfde42bab826ec15370ee4659534a1ce3396c123ce6d1b5c4be47c6cfda57.
    describe('20 - On Thin Ice', function()
        local function eventParameters()
            local eventPacket
            for _, packet in ipairs(player.packets:getIncoming()) do
                if packet.type == 0x034 then
                    eventPacket = packet
                end
            end

            assert(eventPacket, 'expected an incoming 0x034 event packet')
            local parameters = {}
            for index = 1, 8 do
                local offset = 8 + (index - 1) * 4
                local value =
                    eventPacket.data[offset] +
                    eventPacket.data[offset + 1] * 0x100 +
                    eventPacket.data[offset + 2] * 0x10000 +
                    eventPacket.data[offset + 3] * 0x1000000

                parameters[index] = value >= 0x80000000 and value - 0x100000000 or value
            end

            return parameters
        end

        it('matches the captured Bastok event tuple and advances without an item reward', function()
            player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.ON_THIN_ICE)
            player:setCampaignAllegiance(2)
            player:gotoZone(xi.zone.SOUTHERN_SAN_DORIA_S)
            player.packets:clear()

            player.entities:gotoAndTrigger('Raustigne', { eventId = 147, finishOption = 0 })

            local parameters = eventParameters()
            assert(parameters[1] == 2)
            assert(parameters[2] == 56)
            for index = 3, 8 do
                assert(parameters[index] == 0)
            end

            player.assert
                :hasCompletedMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.ON_THIN_ICE)
                :hasMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.PROOF_OF_VALOR)
        end)
    end)

    -- Proof of Valor packet source SHA-256:
    -- 6cb13efd78f0cd5d5a1e11d7892c136c3046b49ae24ede51af78209165b4e823;
    -- normalized observation SHA-256:
    -- 970ab56dff4339d4d198c8db2854c72843a057c91c9b3a0cdcc6b1ea8ff35c73.
    describe('21 - Proof of Valor', function()
        local function eventParameters()
            local eventPacket
            for _, packet in ipairs(player.packets:getIncoming()) do
                if packet.type == 0x034 then
                    eventPacket = packet
                end
            end

            assert(eventPacket, 'expected an incoming 0x034 event packet')
            local parameters = {}
            for index = 1, 8 do
                local offset = 8 + (index - 1) * 4
                local value =
                    eventPacket.data[offset] +
                    eventPacket.data[offset + 1] * 0x100 +
                    eventPacket.data[offset + 2] * 0x10000 +
                    eventPacket.data[offset + 3] * 0x1000000

                parameters[index] = value >= 0x80000000 and value - 0x100000000 or value
            end

            return parameters
        end

        it('uses the three captured free-signature event tuples', function()
            player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.PROOF_OF_VALOR)
            player:setCampaignAllegiance(3)
            player:gotoZone(xi.zone.SOUTHERN_SAN_DORIA_S)

            local interactions =
            {
                { name = 'Illeuse',       eventId = 115, second = 5, statusBit = 1 },
                { name = 'Daigraffeaux',  eventId = 118, second = 9, statusBit = 3 },
                { name = 'Elnonde',       eventId = 116, second = 7, statusBit = 6 },
            }

            for count, interaction in ipairs(interactions) do
                player.packets:clear()
                player.entities:gotoAndTrigger(interaction.name, { eventId = interaction.eventId, finishOption = 0 })

                local parameters = eventParameters()
                assert(parameters[1] == 3)
                assert(parameters[2] == interaction.second)
                assert(parameters[3] == 1)
                for index = 4, 8 do
                    assert(parameters[index] == 0)
                end

                assert(bit.band(player:getCharVar('Mission[5][20]Status'), bit.lshift(1, interaction.statusBit)) ~= 0)
                assert(player:getCharVar('Mission[5][20]Option') == count)
            end
        end)
    end)

    -- A Sanguinary Prelude packet source SHA-256:
    -- 9897eb7be99882c29536107f3550e86693e78dc8c6f748472596d1fbcaed4626;
    -- normalized observation SHA-256:
    -- a7ff3f8279fe1b259b1a26558b4b625e003ce552734522bbc7b6e0f3656a331a.
    describe('22 - A Sanguinary Prelude', function()
        local function readUInt16(packet, offset)
            return packet.data[offset] + packet.data[offset + 1] * 0x100
        end

        local function readUInt32(packet, offset)
            return
                packet.data[offset] +
                packet.data[offset + 1] * 0x100 +
                packet.data[offset + 2] * 0x10000 +
                packet.data[offset + 3] * 0x1000000
        end

        it('atomically emits only final-current then completed mission packets', function()
            player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.A_SANGUINARY_PRELUDE)
            player.packets:clear()

            assert(player:advanceMission(
                xi.mission.log_id.WOTG,
                xi.mission.id.wotg.A_SANGUINARY_PRELUDE,
                xi.mission.id.wotg.DUNGEONS_AND_DANCERS))

            local missionPackets = {}
            for _, packet in ipairs(player.packets:getIncoming()) do
                if packet.type == 0x056 then
                    table.insert(missionPackets, packet)
                end
            end

            assert(#missionPackets == 2)
            -- WOTG 22 observations 304 then 316 establish current-before-completed order.
            assert(readUInt16(missionPackets[1], 36) == 0x0080)
            assert(readUInt32(missionPackets[1], 28) == xi.mission.id.wotg.DUNGEONS_AND_DANCERS)
            assert(readUInt16(missionPackets[2], 36) == 0x00D8)
            assert(bit.band(readUInt32(missionPackets[2], 12), bit.lshift(1, 21)) ~= 0)

            player.assert
                :hasCompletedMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.A_SANGUINARY_PRELUDE)
                :hasMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.DUNGEONS_AND_DANCERS)

            -- Validation is fail-closed: a stale caller cannot mutate state or emit
            -- another mission-log transition after the current mission has changed.
            player.packets:clear()
            assert(not player:advanceMission(
                xi.mission.log_id.WOTG,
                xi.mission.id.wotg.A_SANGUINARY_PRELUDE,
                xi.mission.id.wotg.DUNGEONS_AND_DANCERS))
            assert(#player.packets:getIncoming() == 0)
            player.assert
                :hasCompletedMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.A_SANGUINARY_PRELUDE)
                :hasMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.DUNGEONS_AND_DANCERS)
        end)

        it('advances at event start and grants Aroma bug only after successful finish', function()
            player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.A_SANGUINARY_PRELUDE)
            player:gotoZone(xi.zone.BEAUCEDINE_GLACIER_S)

            player.assert
                :hasCompletedMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.A_SANGUINARY_PRELUDE)
                :hasMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.DUNGEONS_AND_DANCERS)
                .no:hasKI(xi.keyItem.AROMA_BUG)
            assert(player:getCharVar('Mission[5][21]RewardPending') == 1)

            player.packets:clear()
            player.events:finish(17, 0)

            local missionPacketCount = 0
            local obtainedKeyItemMessage
            for _, packet in ipairs(player.packets:getIncoming()) do
                if packet.type == 0x056 then
                    missionPacketCount = missionPacketCount + 1
                elseif packet.type == 0x02A and readUInt32(packet, 8) == xi.keyItem.AROMA_BUG then
                    obtainedKeyItemMessage = packet
                end
            end

            assert(missionPacketCount == 0)
            assert(obtainedKeyItemMessage, 'expected the Aroma bug obtained-key-item message')
            assert(player:getCharVar('Mission[5][21]RewardPending') == 0)
            player.assert
                :hasCompletedMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.A_SANGUINARY_PRELUDE)
                :hasMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.DUNGEONS_AND_DANCERS)
                :hasKI(xi.keyItem.AROMA_BUG)
        end)
    end)

    -- Dungeons and Dancers packet source SHA-256:
    -- 974ccf94637d0fb4975796a311fdf3530eac361d807b77be4530088975dfac44;
    -- normalized observation SHA-256:
    -- 4e193ae057ef1474873f97cb58936aef93566b60a570fe32762ce6665c5a326e.
    describe('23 - Dungeons and Dancers', function()
        local function readInt32(packet, offset)
            local value =
                packet.data[offset] +
                packet.data[offset + 1] * 0x100 +
                packet.data[offset + 2] * 0x10000 +
                packet.data[offset + 3] * 0x1000000

            return value >= 0x80000000 and value - 0x100000000 or value
        end

        it('uses the captured introduction, retry item, and completion flow', function()
            player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.DUNGEONS_AND_DANCERS)
            player:gotoZone(xi.zone.BEAUCEDINE_GLACIER_S)
            player.packets:clear()

            player.entities:gotoAndTrigger('Regal_Pawprints_8', { eventId = 20, finishOption = 0 })

            local eventPacket
            for _, packet in ipairs(player.packets:getIncoming()) do
                if packet.type == 0x034 then
                    eventPacket = packet
                end
            end

            assert(eventPacket, 'expected the packet-observed introduction event')
            local expected = { 36, 2290392, 2963, -1342750770, -1073741957, -570462209, 3, 0 }
            for index, value in ipairs(expected) do
                assert(readInt32(eventPacket, 8 + (index - 1) * 4) == value)
            end

            assert(player:getCharVar('Mission[5][22]Status') == 1)
            player.entities:gotoAndTrigger('Regal_Pawprints_1', { eventId = 25, finishOption = 0 })
            player.assert:hasKI(xi.keyItem.AROMA_BUG)

            -- Instance success owns this state transition; the systems test
            -- below exercises the exit and exact event-10000 tuple.
            player:setCharVar('Mission[5][22]Status', 2)
            player:gotoZone(xi.zone.BATALLIA_DOWNS_S)
            player:gotoZone(xi.zone.BEAUCEDINE_GLACIER_S)
            player.events:expect({ eventId = 18, finishOption = 0 })

            player.assert
                :hasCompletedMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.DUNGEONS_AND_DANCERS)
                :hasMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.DISTORTER_OF_TIME)
                :hasKI(xi.keyItem.UMBRA_BUG)
        end)
    end)

    -- The Will of the World packet source SHA-256:
    -- 20cf1a054b1e807c4d4c4de1d0e6b7970581167aa9139c8dc7c4cd6a9b6fcd59;
    -- normalized observation SHA-256:
    -- 0d13c54f745e21347eaf48190f47531adbebebf8f200a47184220aa990fa5d98.
    describe('25 - The Will of the World', function()
        local function readUInt16(packet, offset)
            return packet.data[offset] + packet.data[offset + 1] * 0x100
        end

        local function readUInt32(packet, offset)
            return
                packet.data[offset] +
                packet.data[offset + 1] * 0x100 +
                packet.data[offset + 2] * 0x10000 +
                packet.data[offset + 3] * 0x1000000
        end

        it('starts event 149 before advancing and leaves finish idempotent', function()
            player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.THE_WILL_OF_THE_WORLD)
            player:setCampaignAllegiance(2)
            player:gotoZone(xi.zone.SOUTHERN_SAN_DORIA_S)
            player.packets:clear()

            player.entities:gotoAndTrigger('Raustigne')

            local relevant = {}
            local titlePackets = 0
            for _, packet in ipairs(player.packets:getIncoming()) do
                if packet.type == 0x034 or packet.type == 0x056 then
                    table.insert(relevant, packet)
                elseif packet.type == 0x061 then
                    titlePackets = titlePackets + 1
                end
            end

            assert(#relevant == 3)
            assert(relevant[1].type == 0x034)
            local expected = { 2, 0, 1, 5, 0, 0, 0, 0 }
            for index, value in ipairs(expected) do
                assert(readUInt32(relevant[1], 8 + (index - 1) * 4) == value)
            end

            assert(readUInt16(relevant[2], 36) == 0x0080)
            assert(readUInt32(relevant[2], 28) == xi.mission.id.wotg.FATE_IN_HAZE)
            assert(readUInt16(relevant[3], 36) == 0x00D8)
            assert(bit.band(readUInt32(relevant[3], 12), bit.lshift(1, 24)) ~= 0)
            assert(titlePackets == 0)
            player.assert
                :hasCompletedMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.THE_WILL_OF_THE_WORLD)
                :hasMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.FATE_IN_HAZE)

            player.packets:clear()
            player.events:finish(149, 0)
            for _, packet in ipairs(player.packets:getIncoming()) do
                assert(packet.type ~= 0x056)
                assert(packet.type ~= 0x061)
            end
        end)
    end)

    -- Fate in Haze packet source SHA-256:
    -- 2ddfe1d00ba5e492edc85e78c4bfed7fc3f2812b4519713d8d9f3a54f75728ed;
    -- normalized observation SHA-256:
    -- 1117c97107d0110eab7bb4d50832667c069164d6958356d1ff52f6f7f7c8b74d.
    describe('26 - Fate in Haze', function()
        local function readUInt16(packet, offset)
            return packet.data[offset] + packet.data[offset + 1] * 0x100
        end

        local function readUInt32(packet, offset)
            return
                packet.data[offset] +
                packet.data[offset + 1] * 0x100 +
                packet.data[offset + 2] * 0x10000 +
                packet.data[offset + 3] * 0x1000000
        end

        local function readInt32(packet, offset)
            local value = readUInt32(packet, offset)
            return value >= 0x80000000 and value - 0x100000000 or value
        end

        local function latestPacket(packetType)
            local result
            for _, packet in ipairs(player.packets:getIncoming()) do
                if packet.type == packetType then
                    result = packet
                end
            end

            assert(result, 'expected incoming packet type ' .. tostring(packetType))
            return result
        end

        local function assertTuple(packet, offset, expected)
            for index, value in ipairs(expected) do
                assert(readInt32(packet, offset + (index - 1) * 4) == value)
            end
        end

        local function prepareMission()
            player:addQuest(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.WHAT_PRICE_LOYALTY)
            player:completeQuest(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.WHAT_PRICE_LOYALTY)
            player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.FATE_IN_HAZE)
            player:setCampaignAllegiance(2)
        end

        it('supports silent atomic advancement and validated current-completed resync', function()
            player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.FATE_IN_HAZE)
            player.packets:clear()

            assert(player:advanceMission(
                xi.mission.log_id.WOTG,
                xi.mission.id.wotg.FATE_IN_HAZE,
                xi.mission.id.wotg.THE_SCENT_OF_BATTLE,
                false))
            assert(#player.packets:getIncoming() == 0)
            player.assert
                :hasCompletedMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.FATE_IN_HAZE)
                :hasMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.THE_SCENT_OF_BATTLE)

            -- A stale transition and mismatched synchronization both fail closed.
            assert(not player:advanceMission(
                xi.mission.log_id.WOTG,
                xi.mission.id.wotg.FATE_IN_HAZE,
                xi.mission.id.wotg.THE_SCENT_OF_BATTLE,
                false))
            assert(not player:syncMission(
                xi.mission.log_id.WOTG,
                xi.mission.id.wotg.FATE_IN_HAZE,
                xi.mission.id.wotg.FATE_IN_HAZE))
            assert(not player:syncMission(
                xi.mission.log_id.WOTG,
                xi.mission.id.wotg.THE_SCENT_OF_BATTLE,
                xi.mission.id.wotg.THE_WILL_OF_THE_WORLD))
            assert(#player.packets:getIncoming() == 0)

            assert(player:syncMission(
                xi.mission.log_id.WOTG,
                xi.mission.id.wotg.THE_SCENT_OF_BATTLE,
                xi.mission.id.wotg.FATE_IN_HAZE))

            local missionPackets = {}
            for _, packet in ipairs(player.packets:getIncoming()) do
                if packet.type == 0x056 then
                    table.insert(missionPackets, packet)
                end
            end

            assert(#missionPackets == 2)
            assert(readUInt16(missionPackets[1], 36) == 0x0080)
            assert(readUInt32(missionPackets[1], 28) == xi.mission.id.wotg.THE_SCENT_OF_BATTLE)
            assert(readUInt16(missionPackets[2], 36) == 0x00D8)
            assert(bit.band(readUInt32(missionPackets[2], 12), bit.lshift(1, 25)) ~= 0)
        end)

        it('runs the captured three-event handoff without rewards or an early partial log', function()
            prepareMission()
            player:gotoZone(xi.zone.SOUTHERN_SAN_DORIA_S)
            player.packets:clear()

            player.entities:gotoAndTrigger('Lion_Springs')
            assertTuple(latestPacket(0x034), 8, { 2, 0, 1757, 0, 0, 0, 0, 0 })
            player.events:finish(151, 0)
            assert(player:getCharVar('Mission[5][25]Status') == 1)

            -- setPos requests a same-zone reload on a real client.  The simulation
            -- does not reconnect to an unchanged zone, so emulate that boundary.
            player:gotoZone(xi.zone.BASTOK_MARKETS_S)
            player:gotoZone(xi.zone.SOUTHERN_SAN_DORIA_S)
            player.packets:clear()
            player.events:update(154, 1)
            assertTuple(latestPacket(0x05C), 4, { 2, 0, 2963, 0, 0, 0, 0, 0 })

            player.packets:clear()
            player.events:finish(154, 1)
            player.assert
                :hasCompletedMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.FATE_IN_HAZE)
                :hasMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.THE_SCENT_OF_BATTLE)
            assert(player:getCharVar('Mission[5][25]Status') == 0)
            assert(player:getCharVar('Mission[5][26]Status') == 1)
            for _, packet in ipairs(player.packets:getIncoming()) do
                assert(packet.type ~= 0x056)
                assert(packet.type ~= 0x061)
                assert(packet.type ~= 0x02A)
                assert(packet.type ~= 0x01E)
                assert(packet.type ~= 0x01F)
                assert(packet.type ~= 0x055)
            end

            player:gotoZone(xi.zone.BASTOK_MARKETS_S)
            player:gotoZone(xi.zone.SOUTHERN_SAN_DORIA_S)
            player.packets:clear()
            player.events:update(155, 1)
            assertTuple(latestPacket(0x05C), 4, { 2, 0, 2963, 83, 0, 74430215, 12, 0 })

            player.packets:clear()
            player.events:finish(155, 1)
            local missionPackets = {}
            for _, packet in ipairs(player.packets:getIncoming()) do
                if packet.type == 0x056 then
                    table.insert(missionPackets, packet)
                else
                    assert(packet.type ~= 0x061)
                    assert(packet.type ~= 0x02A)
                    assert(packet.type ~= 0x01E)
                    assert(packet.type ~= 0x01F)
                    assert(packet.type ~= 0x055)
                end
            end

            assert(#missionPackets == 2)
            assert(readUInt16(missionPackets[1], 36) == 0x0080)
            assert(readUInt32(missionPackets[1], 28) == xi.mission.id.wotg.THE_SCENT_OF_BATTLE)
            assert(readUInt16(missionPackets[2], 36) == 0x00D8)
            assert(bit.band(readUInt32(missionPackets[2], 12), bit.lshift(1, 25)) ~= 0)
            assert(player:getCharVar('Mission[5][26]Status') == 0)

            -- Re-entering the zone cannot replay the completion after its durable
            -- pending marker is cleared.
            player:gotoZone(xi.zone.BASTOK_MARKETS_S)
            player:gotoZone(xi.zone.SOUTHERN_SAN_DORIA_S)
            player.events:expectNotInEvent()
        end)

        it('replays event 155 after reconnect and withholds the gate until it finishes', function()
            player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.FATE_IN_HAZE)
            assert(player:advanceMission(
                xi.mission.log_id.WOTG,
                xi.mission.id.wotg.FATE_IN_HAZE,
                xi.mission.id.wotg.THE_SCENT_OF_BATTLE,
                false))
            player:setCharVar('Mission[5][26]Status', 1)

            player:gotoZone(xi.zone.SAUROMUGUE_CHAMPAIGN_S)
            player.packets:clear()
            player.entities:gotoAndTrigger('Bulwark_Gate')
            for _, packet in ipairs(player.packets:getIncoming()) do
                assert(packet.type ~= 0x034)
            end

            player.assert:hasMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.THE_SCENT_OF_BATTLE)

            player:gotoZone(xi.zone.SOUTHERN_SAN_DORIA_S)
            player.events:expect({ eventId = 155, finishOption = 1 })
            assert(player:getCharVar('Mission[5][26]Status') == 0)

            player:gotoZone(xi.zone.SAUROMUGUE_CHAMPAIGN_S)
            player.entities:gotoAndTrigger('Bulwark_Gate')
            player.assert
                :hasCompletedMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.THE_SCENT_OF_BATTLE)
                :hasMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.ANOTHER_WORLD)
        end)
    end)

    -- The Scent of Battle packet source SHA-256:
    -- 2ddfe1d00ba5e492edc85e78c4bfed7fc3f2812b4519713d8d9f3a54f75728ed;
    -- normalized observation SHA-256:
    -- 1117c97107d0110eab7bb4d50832667c069164d6958356d1ff52f6f7f7c8b74d.
    describe('27 - The Scent of Battle', function()
        local function readUInt16(packet, offset)
            return packet.data[offset] + packet.data[offset + 1] * 0x100
        end

        local function readUInt32(packet, offset)
            return
                packet.data[offset] +
                packet.data[offset + 1] * 0x100 +
                packet.data[offset + 2] * 0x10000 +
                packet.data[offset + 3] * 0x1000000
        end

        it('uses the captured gate tuple and advances before event finish', function()
            player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.THE_SCENT_OF_BATTLE)
            player:gotoZone(xi.zone.SAUROMUGUE_CHAMPAIGN_S)
            player.packets:clear()

            player.entities:gotoAndTrigger('Bulwark_Gate')

            local relevant = {}
            for _, packet in ipairs(player.packets:getIncoming()) do
                if packet.type == 0x034 or packet.type == 0x056 then
                    table.insert(relevant, packet)
                end
            end

            assert(#relevant == 3)
            assert(relevant[1].type == 0x034)
            local expected = { 98, 23, 2963, 0, 0, 0, 0, 0 }
            for index, value in ipairs(expected) do
                assert(readUInt32(relevant[1], 8 + (index - 1) * 4) == value)
            end

            assert(readUInt16(relevant[2], 36) == 0x0080)
            assert(readUInt32(relevant[2], 28) == xi.mission.id.wotg.ANOTHER_WORLD)
            assert(readUInt16(relevant[3], 36) == 0x00D8)
            assert(bit.band(readUInt32(relevant[3], 12), bit.lshift(1, 26)) ~= 0)
            player.assert
                :hasCompletedMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.THE_SCENT_OF_BATTLE)
                :hasMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.ANOTHER_WORLD)

            player.packets:clear()
            player.events:finish(9, 0)
            for _, packet in ipairs(player.packets:getIncoming()) do
                assert(packet.type ~= 0x056)
            end
        end)
    end)

    -- A Hawk in Repose packet source SHA-256:
    -- 556c2c469e77396b73ca82187f0e7ce3251539cd4fdc367f004b382e71a61ead;
    -- normalized observation SHA-256:
    -- ba343c899453fe47929401478e61938c128a271b2679534cfae568003fb481bd.
    describe('29 - A Hawk in Repose', function()
        local function readUInt16(packet, offset)
            return packet.data[offset] + packet.data[offset + 1] * 0x100
        end

        local function readUInt32(packet, offset)
            return
                packet.data[offset] +
                packet.data[offset + 1] * 0x100 +
                packet.data[offset + 2] * 0x10000 +
                packet.data[offset + 3] * 0x1000000
        end

        local function readInt32(packet, offset)
            local value = readUInt32(packet, offset)
            return value >= 0x80000000 and value - 0x100000000 or value
        end

        local function latestEventPacket()
            local result
            for _, packet in ipairs(player.packets:getIncoming()) do
                if packet.type == 0x034 then
                    result = packet
                end
            end

            assert(result, 'expected incoming 0x034 event packet')
            return result
        end

        it('uses both captured gravestone tuples and an atomic trade completion', function()
            player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.A_HAWK_IN_REPOSE)
            player:gotoZone(xi.zone.BATALLIA_DOWNS)
            player.packets:clear()

            player.entities:gotoAndTrigger('Weathered_Gravestone')
            local event502 = latestEventPacket()
            local expected502 = { 105, 0, 0, 0, 0, 0, 0, 0 }
            for index, value in ipairs(expected502) do
                assert(readInt32(event502, 8 + (index - 1) * 4) == value)
            end

            assert(player:getCharVar('Mission[5][28]Status') == 0)
            player.events:finish(502, 0)
            assert(player:getCharVar('Mission[5][28]Status') == 1)

            player:addItem(xi.item.LILAC, 2)
            player.packets:clear()
            player.actions:tradeNpc('Weathered_Gravestone',
            {
                {
                    itemId = xi.item.LILAC,
                    quantity = 2,
                },
            })
            for _, packet in ipairs(player.packets:getIncoming()) do
                assert(packet.type ~= 0x034)
            end

            assert(player:getItemCount(xi.item.LILAC) == 2)

            player.actions:tradeNpc('Weathered_Gravestone', { xi.item.LILAC })
            local event503 = latestEventPacket()
            local expected503 = { 0, 23, 357819, 8398, -184493, 776, 181221, 0 }
            for index, value in ipairs(expected503) do
                assert(readInt32(event503, 8 + (index - 1) * 4) == value)
            end

            player.packets:clear()
            player.events:finish(503, 0)

            local missionPackets = {}
            for _, packet in ipairs(player.packets:getIncoming()) do
                if packet.type == 0x056 then
                    table.insert(missionPackets, packet)
                end
            end

            assert(#missionPackets == 2)
            assert(readUInt16(missionPackets[1], 36) == 0x0080)
            assert(readUInt32(missionPackets[1], 28) == xi.mission.id.wotg.THE_BATTLE_OF_XARCABARD)
            assert(readUInt16(missionPackets[2], 36) == 0x00D8)
            assert(bit.band(readUInt32(missionPackets[2], 12), bit.lshift(1, 28)) ~= 0)
            assert(player:getItemCount(xi.item.LILAC) == 1)
            assert(player:getCharVar('Mission[5][28]Status') == 0)
            player.assert
                :hasCompletedMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.A_HAWK_IN_REPOSE)
                :hasMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.THE_BATTLE_OF_XARCABARD)
        end)
    end)

    -- The Battle of Xarcabard is a two-cutscene mission per permanent BG Wiki
    -- revision 667260.  Retail 0x034 observation 3784 in normalized packet SHA
    -- aa87a3a4cadb6ed9ff6a51deff9457cf38755997cb5da97e079b0fe7a7b17abc
    -- supplies the exact Rally Point event parameters asserted below.
    describe('30 - The Battle of Xarcabard', function()
        local function readInt32(packet, offset)
            local value =
                packet.data[offset] +
                packet.data[offset + 1] * 0x100 +
                packet.data[offset + 2] * 0x10000 +
                packet.data[offset + 3] * 0x1000000

            return value >= 0x80000000 and value - 0x100000000 or value
        end

        it('uses the captured Rally Point cutscene parameters and completes', function()
            player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.THE_BATTLE_OF_XARCABARD)
            player:gotoZone(xi.zone.XARCABARD_S)
            player.events:expect({ eventId = 17, finishOption = 0 })
            player.packets:clear()

            player.entities:gotoAndTrigger('Rally_Point_Red', { eventId = 18, finishOption = 0 })

            local eventPacket
            for _, packet in ipairs(player.packets:getIncoming()) do
                if packet.type == 0x034 then
                    eventPacket = packet
                end
            end

            assert(eventPacket, 'expected incoming Rally Point 0x034 event')
            local expected = { 0, 23, 2963, 0, 67108863, 42243105, 4095, 0 }
            for index, value in ipairs(expected) do
                assert(readInt32(eventPacket, 8 + (index - 1) * 4) == value)
            end

            player.assert
                :hasCompletedMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.THE_BATTLE_OF_XARCABARD)
                :hasMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.PRELUDE_TO_A_STORM)
        end)
    end)

    -- The Truth Lies Hid packet source SHA-256:
    -- 78205153f210a54c976ab85c9be08a07e8117b340743f7717d12c5f2dff79ecd;
    -- normalized observation SHA-256:
    -- c125a8e81f8ce02ac25a4bec4f70e8fa463054f9d40b3833a981bd6841bb1d34.
    -- The predecessor wait/rezone baseline is permanent BG Wiki revision 729040.
    describe('Bastok quest - The Truth Lies Hid', function()
        local function readInt32(packet, offset)
            local value =
                packet.data[offset] +
                packet.data[offset + 1] * 0x100 +
                packet.data[offset + 2] * 0x10000 +
                packet.data[offset + 3] * 0x1000000

            return value >= 0x80000000 and value - 0x100000000 or value
        end

        local function advanceToScenarioA()
            while VanadielUniqueDay() % 3 ~= 0 do
                xi.test.world:skipVanaDays(1)
            end
        end

        local function prepareTruthQuest(progress)
            player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.ADIEU_LILISETTE)
            player:addQuest(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.THE_TRUTH_LIES_HID)
            player:setCharVar('Quest[7][58]Prog', progress)
        end

        it('requires the packet-independent wiki day and rezone gates after its predecessor', function()
            player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.ADIEU_LILISETTE)
            player:addQuest(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.WHAT_PRICE_LOYALTY)
            player:setCharVar('Quest[7][50]Prog', 6)
            player:gotoZone(xi.zone.BASTOK_MARKETS_S)

            local completionDay = VanadielUniqueDay()
            player.entities:gotoAndTrigger('Gentle_Tiger', { eventId = 350, finishOption = 0 })

            player.assert:hasCompletedQuest(
                xi.questLog.CRYSTAL_WAR,
                xi.quest.id.crystalWar.WHAT_PRICE_LOYALTY)
            assert(player:getCharVar('Quest[7][58]Timer') == completionDay + 1)
            assert(player:getCharVar('Quest[7][58]mustZone') == xi.zone.BASTOK_MARKETS_S)

            -- Neither requirement alone starts the successor.  The completed predecessor's
            -- event 356 remains the active Gentle Tiger interaction until both gates clear.
            player.entities:gotoAndTrigger('Gentle_Tiger', { eventId = 356, finishOption = 0 })
            xi.test.world:skipVanaDays(1)
            player.entities:gotoAndTrigger('Gentle_Tiger', { eventId = 356, finishOption = 0 })

            player:gotoZone(xi.zone.NORTH_GUSTABERG_S)
            player:gotoZone(xi.zone.BASTOK_MARKETS_S)
            player.entities:gotoAndTrigger('Gentle_Tiger', { eventId = 211, finishOption = 0 })
            player.assert:hasQuest(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.THE_TRUTH_LIES_HID)
        end)

        it('does not install successor gates when a full inventory blocks predecessor completion', function()
            player:addQuest(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.WHAT_PRICE_LOYALTY)
            player:setCharVar('Quest[7][50]Prog', 6)
            player:addItem(xi.item.PILE_OF_CHOCOBO_BEDDING, 80)
            assert(player:getFreeSlotsCount() == 0)
            player:gotoZone(xi.zone.BASTOK_MARKETS_S)

            player.entities:gotoAndTrigger('Gentle_Tiger', { eventId = 350, finishOption = 0 })

            player.assert.no:hasCompletedQuest(
                xi.questLog.CRYSTAL_WAR,
                xi.quest.id.crystalWar.WHAT_PRICE_LOYALTY)
            assert(player:getCharVar('Quest[7][58]Timer') == 0)
            assert(player:getCharVar('Quest[7][58]mustZone') == 0)
        end)

        it('uses captured imp parameters, retains the Elixir, and completes the puzzle', function()
            advanceToScenarioA()
            prepareTruthQuest(1)
            player:gotoZone(xi.zone.CASTLE_ZVAHL_KEEP_S)
            player.packets:clear()

            player.entities:gotoAndTrigger('Rikke', { eventId = 9, finishOption = 0 })

            local eventPacket
            for _, packet in ipairs(player.packets:getIncoming()) do
                if packet.type == 0x034 then
                    eventPacket = packet
                end
            end

            assert(eventPacket, 'expected incoming imp 0x034 event')
            local expected = { 155, 23, 1 }
            for index, value in ipairs(expected) do
                assert(readInt32(eventPacket, 8 + (index - 1) * 4) == value)
            end

            player:addItem(xi.item.ELIXIR)
            player.actions:tradeNpc('Rakke', { xi.item.ELIXIR }, { eventId = 13 })
            player.assert:hasItem(xi.item.ELIXIR)
            assert(player:getCharVar('Quest[7][58]Prog') == 2)

            -- Current npc_list has another zero-position actor named `qm`; pin the quest
            -- actor's current ID so the test exercises the Displaced Block route.
            player.entities:gotoAndTrigger(17412778, { eventId = 15, finishOption = 0 })
            assert(player:getCharVar('Quest[7][58]Prog') == 3)
            player.entities:gotoAndTrigger('Displaced_Block', { eventId = 16, finishOption = 0 })

            player.assert
                :hasCompletedQuest(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.THE_TRUTH_LIES_HID)
                :hasItem(xi.item.SANCTUS_ROSARY)
                :hasItem(xi.item.ELIXIR)
        end)

        it('retains and unreserves a failed Elixir and remembers the solved imp across days', function()
            advanceToScenarioA()
            prepareTruthQuest(1)
            player:gotoZone(xi.zone.CASTLE_ZVAHL_KEEP_S)
            player:addItem(xi.item.ELIXIR)

            -- Rikke lies in scenario A.  Same-day retries are rejected without consuming or
            -- reserving the item; scenario B on the next day makes Rikke the honest imp.
            player.actions:tradeNpc('Rikke', { xi.item.ELIXIR }, { eventId = 12 })
            player.assert:hasItem(xi.item.ELIXIR)
            assert(player:getCharVar('Quest[7][58]Prog') == 1)
            player.actions:tradeNpc('Rikke', { xi.item.ELIXIR })
            player.events:expectNotInEvent()

            xi.test.world:skipVanaDays(1)
            player.actions:tradeNpc('Rikke', { xi.item.ELIXIR }, { eventId = 12 })
            player.assert:hasItem(xi.item.ELIXIR)
            assert(player:getCharVar('Quest[7][58]Prog') == 2)

            -- Scenario C is now active, but the already solved Rikke result must remain stable.
            xi.test.world:skipVanaDays(1)
            player.entities:gotoAndTrigger('Rikke', { eventId = 22, finishOption = 0 })
            player.entities:gotoAndTrigger('Rakke', { eventId = 26, finishOption = 0 })
        end)
    end)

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
            player.assert:hasKI(xi.keyItem.PURE_WHITE_FEATHER)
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
            assert(throneText.MEMBERS_OF_YOUR_PARTY == 7906)
            assert(throneText.TIME_LIMIT_FOR_THIS_BATTLE_IS == 7909)
            assert(throneText.ENTERING_THE_BATTLEFIELD_FOR == 7971)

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
            player.assert:hasKI(xi.keyItem.BREATH_OF_DAWN1)

            player:gotoZone(xi.zone.JUGNER_FOREST_S)
            player.entities:gotoAndTrigger('blank_fork')
            player.assert:hasKI(xi.keyItem.BREATH_OF_DAWN2)

            player:gotoZone(xi.zone.BEAUCEDINE_GLACIER_S)
            player.entities:gotoAndTrigger('blank_fork')
            player.assert:hasKI(xi.keyItem.BREATH_OF_DAWN3)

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
            assert(caitSith:getSpellListId() == 571)
            assert(caitSith:getMobMod(xi.mobMod.SKILL_LIST) == 2117)

            -- The unobserved failure-consumption rule must not make this scaffold
            -- one-shot: all three KIs survive entry and are removed only on success.
            player.assert
                :hasKI(xi.keyItem.BREATH_OF_DAWN1)
                :hasKI(xi.keyItem.BREATH_OF_DAWN2)
                :hasKI(xi.keyItem.BREATH_OF_DAWN3)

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

            player.assert.no:hasKI(xi.keyItem.BREATH_OF_DAWN1)
            player.assert.no:hasKI(xi.keyItem.BREATH_OF_DAWN2)
            player.assert.no:hasKI(xi.keyItem.BREATH_OF_DAWN3)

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
            player:addKeyItem(xi.keyItem.SAN_DORIA_TRUST_PERMIT)

            player:gotoZone(xi.zone.WALK_OF_ECHOES)
            player.events:expect({ eventId = 123, finishOption = 0 })
            player.assert:hasQuest(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.A_FORBIDDEN_REUNION)

            player.entities:gotoAndTrigger('_521', { eventId = 124, finishOption = 0 })
            player.assert:hasKI(xi.keyItem.BUTTERFLY_SHAPED_KEY)
            assert(player:getCharVar('Quest[7][75]Prog') == 1)

            player:addStatusEffect(xi.effect.PROTECT, { power = 20, duration = 300, origin = player })
            player.assert:hasEffect(xi.effect.PROTECT)
            player.bcnm:enter('_521', xi.battlefield.id.A_FORBIDDEN_REUNION)

            local battlefield = player:getBattlefield()
            local allies      = battlefield:getAllies()
            local lilisette   = player.entities:get(zones[xi.zone.WALK_OF_ECHOES].mob.LILISETTE_FORBIDDEN)
            local gloomtalon  = player.entities:get(zones[xi.zone.WALK_OF_ECHOES].mob.GLOOMTALON)
            local gloomscale  = player.entities:get(zones[xi.zone.WALK_OF_ECHOES].mob.GLOOMSCALE)
            local lilisetteSpawn  = lilisette:getSpawnPos()
            local gloomtalonSpawn = gloomtalon:getSpawnPos()
            local gloomscaleSpawn = gloomscale:getSpawnPos()

            assert(battlefield:getTimeLimit() == 1800)
            assert(#allies == 1)
            assert(allies[1]:getID() == lilisette:getID())
            lilisette.assert:isSpawned()
            gloomtalon.assert:isSpawned()
            gloomscale.assert:isSpawned()

            player.assert.no:hasKI(xi.keyItem.BUTTERFLY_SHAPED_KEY)
            player.assert.no:hasEffect(xi.effect.PROTECT)

            assert(lilisette:getMainLvl() == 99)
            assert(lilisette:getModelId() == 0x088F)
            assert(math.abs(lilisetteSpawn.x + 698.380) < 0.001)
            assert(math.abs(lilisetteSpawn.y + 13.849) < 0.001)
            assert(math.abs(lilisetteSpawn.z + 159.276) < 0.001)
            assert(lilisetteSpawn.rot == 197)

            assert(gloomtalon:getMainLvl() == 99)
            assert(gloomtalon:getMaxHP() == 50078)
            assert(gloomtalon:getModelId() == 0x080B)
            assert(gloomtalon:getMobMod(xi.mobMod.SKILL_LIST) == 467)
            assert(math.abs(gloomtalonSpawn.x + 698.777) < 0.001)
            assert(math.abs(gloomtalonSpawn.y + 13.270) < 0.001)
            assert(math.abs(gloomtalonSpawn.z + 155.432) < 0.001)
            assert(gloomtalonSpawn.rot == 139)

            assert(gloomscale:getMainLvl() == 99)
            assert(gloomscale:getMaxHP() == 65270)
            assert(gloomscale:getModelId() == 0x087E)
            assert(gloomscale:getMobMod(xi.mobMod.SKILL_LIST) == 470)
            assert(math.abs(gloomscaleSpawn.x + 697.382) < 0.001)
            assert(math.abs(gloomscaleSpawn.y + 13.270) < 0.001)
            assert(math.abs(gloomscaleSpawn.z + 152.388) < 0.001)
            assert(gloomscaleSpawn.rot == 253)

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
            player:addKeyItem(xi.keyItem.BUTTERFLY_SHAPED_KEY)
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
