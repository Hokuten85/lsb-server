describe('Instances', function()
    it('Waking the Colossus spawns Alexander', function()
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.ALZADAAL_UNDERSEA_RUINS })

        player:createInstance(7702)
        xi.test.world:tick(xi.tick.TIME)

        local instance = player:getInstance()
        assert(instance and instance:getID() == 7702)

        for _, mob in pairs(instance:getMobs()) do
            if mob:getName() == 'Alexander_WTC' then
                return
            end
        end

        assert(false, 'Alexander_WTC not spawned')
    end)

    it('respawns an instanced mob after its timer expires', function()
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.ALZADAAL_UNDERSEA_RUINS })

        player:createInstance(7702)
        xi.test.world:tick(xi.tick.TIME)

        local alexander
        for _, mob in pairs(player:getInstance():getMobs()) do
            if mob:getName() == 'Alexander_WTC' then
                alexander = player.entities:get(mob)
                break
            end
        end

        assert(alexander, 'Alexander_WTC not spawned')

        alexander:setRespawnTime(300)
        alexander:despawn()
        alexander.assert.no:isSpawned()

        xi.test.world:skipTime(305)
        xi.test.world:tick(xi.tick.SPAWN)

        alexander.assert:isSpawned()
    end)

    it('Distorter of Time creates its packet-observed encounter actors', function()
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.BATALLIA_DOWNS_S })

        player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.DISTORTER_OF_TIME)
        player:addKeyItem(xi.ki.UMBRA_BUG)
        player:createInstance(9302)
        xi.test.world:tick(xi.tick.TIME)

        local instance = player:getInstance()
        assert(instance and instance:getID() == 9302)

        local mobs = {}
        for _, mob in pairs(instance:getMobs()) do
            mobs[mob:getName()] = mob
        end

        local lilisette = mobs.Lilisette
        local caitSith  = mobs.Cait_Sith_Ceithir
        local atomos    = mobs.Atomos

        assert(lilisette and lilisette:isSpawned())
        assert(caitSith and caitSith:isSpawned())
        assert(atomos and not atomos:isSpawned())

        -- Retail mission-24 0x00E observations pin these entity positions, while
        -- Cait Sith's nine-spell list is deliberately scoped to this instance.
        assert(lilisette:getXPos() == 80 and lilisette:getYPos() == 0.5 and lilisette:getZPos() == 434)
        assert(caitSith:getXPos() == 72 and caitSith:getYPos() == 0.5 and caitSith:getZPos() == 448)
        assert(lilisette:getRotPos() == 176 and caitSith:getRotPos() == 32)
        assert(caitSith:getSpellListId() == 568)

        -- Instance registration zones the character on a four-second test timer.
        -- Let that transition finish before driving the encounter's elapsed clock.
        xi.test.world:skipTime(5)
        assert(player:getZoneID() == xi.zone.RUHOTZ_SILVERMINES)

        -- Force the packet-derived Atomos cycle without waiting for its provisional
        -- random interval.  It must act while untargetable, infuse Cait Sith, then
        -- remain spawned with retail's low 0x06 state bits asserted.
        SpawnMob(atomos:getID(), instance)
        atomos:setAllegiance(xi.allegiance.MOB)
        atomos:setUntargetable(true)
        atomos:setLocalVar('soulVacuumLilisetteId', lilisette:getID())
        atomos:setLocalVar('soulInfusionCaitSithId', caitSith:getID())
        assert(atomos:isSpawned())
        assert(atomos:getUntargetable())
        atomos:useMobAbility(xi.mobSkill.SOUL_VACUUM, player, 0)
        xi.test.world:tickEntity(atomos)
        xi.test.world:skipTime(3)
        assert(player:hasStatusEffect(xi.effect.STR_DOWN))

        -- Exercise the target-finder exception which permits an untargetable actor's
        -- own self-centered action while continuing to reject external targeting.
        atomos:clearActionQueue()
        atomos:resetAI()
        assert(caitSith:isAlive(), 'Cait Sith must be alive before Soul Infusion')
        assert(atomos:getLocalVar('soulVacuumStr') > 0,
            fmt('Soul Vacuum accumulated no STR (value {})', atomos:getLocalVar('soulVacuumStr')))
        assert(atomos:getLocalVar('soulInfusionCaitSithId') == caitSith:getID(),
            fmt('Soul Infusion target {} != Cait Sith {}', atomos:getLocalVar('soulInfusionCaitSithId'), caitSith:getID()))
        assert(atomos:checkDistance(caitSith) <= 25,
            fmt('Cait Sith is {} yalms from Atomos before Soul Infusion', atomos:checkDistance(caitSith)))

        -- Untargetability only permits Atomos's captured true-self infusion. It
        -- must still reject an enemy-targeted attacker AoE submitted against self.
        atomos:useMobAbility(xi.mobSkill.SOUL_VACUUM, atomos, 0)
        xi.test.world:tickEntity(atomos)
        assert(not atomos:hasStatusEffect(xi.effect.STR_DOWN),
            'untargetable Atomos incorrectly used enemy-targeted Soul Vacuum on itself')

        atomos:useMobAbility(xi.mobSkill.SOUL_INFUSION, atomos, 0)
        xi.test.world:tickEntity(atomos)
        xi.test.world:skipTime(3)
        assert(caitSith:hasStatusEffect(xi.effect.STR_BOOST), 'Soul Infusion did not grant Cait Sith STR Boost')
        assert(atomos:isSpawned())
        assert(atomos:getUntargetable())
    end)

    describe('Fire in the Hole packet-backed escort', function()
        local function readInt32(packet, offset)
            local value =
                packet.data[offset] +
                packet.data[offset + 1] * 0x100 +
                packet.data[offset + 2] * 0x10000 +
                packet.data[offset + 3] * 0x1000000

            return value >= 0x80000000 and value - 0x100000000 or value
        end

        local function assertEventParams(player, expected)
            local eventPacket
            for _, packet in ipairs(player.packets:getIncoming()) do
                if packet.type == 0x034 then
                    eventPacket = packet
                end
            end

            assert(eventPacket, 'expected an incoming 0x034 event packet')
            for index, value in ipairs(expected) do
                -- 0x034 begins with a four-byte packet header and four-byte actor
                -- ID; its eight signed event parameters begin at byte offset 8.
                assert(readInt32(eventPacket, 8 + (index - 1) * 4) == value)
            end
        end

        local function createQuestAttempt()
            -- Use a non-entrance source zone, as the instance test helper has no
            -- Stonehoused Adit event target with which to complete entry event 203.
            local player = xi.test.world:spawnPlayer({ zone = xi.zone.BATALLIA_DOWNS_S })
            player:setLevel(99)
            player:addQuest(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.FIRE_IN_THE_HOLE)
            player:setCharVar('Quest[7][36]Prog', 1)
            player:addKeyItem(xi.ki.SILVERMINE_KEY)
            player:createInstance(9301)
            xi.test.world:tick(xi.tick.TIME)

            local instance = player:getInstance()
            assert(instance and instance:getID() == 9301)
            return player, instance
        end

        local function mobsById(instance)
            local mobs = {}
            for _, mob in pairs(instance:getMobs()) do
                mobs[mob:getID()] = mob
            end

            return mobs
        end

        it('creates exact actors and starts only after Adelheid requests the escort', function()
            local player, instance = createQuestAttempt()
            local mobs             = mobsById(instance)
            local mobBase          = zones[xi.zone.RUHOTZ_SILVERMINES].mob.FIRE_QUADAV_OFFSET
            local adelheid         = mobs[zones[xi.zone.RUHOTZ_SILVERMINES].mob.FIRE_ADELHEID]
            local turret           = mobs[zones[xi.zone.RUHOTZ_SILVERMINES].mob.FIRE_QUADAV_TURRET]
            local adelheidSpawn    = adelheid:getSpawnPos()
            local turretSpawn      = turret:getSpawnPos()

            -- Instance API exposes the runtime time limit in seconds.
            assert(instance:getTimeLimit() == 1800)
            assert(adelheid and adelheid:isSpawned() and adelheid:getMainLvl() == 70)
            assert(turret and turret:isSpawned() and turret:getMainLvl() == 70)
            assert(adelheidSpawn.x == 166 and adelheidSpawn.y == -0.5 and adelheidSpawn.z == -60,
                fmt('Adelheid spawn [{}, {}, {}] != [166, -0.5, -60]',
                    adelheidSpawn.x, adelheidSpawn.y, adelheidSpawn.z))
            assert(adelheidSpawn.rot == 128)
            assert(math.abs(turretSpawn.x - 220.464) < 0.001)
            assert(math.abs(turretSpawn.y - -15.808) < 0.001)
            assert(math.abs(turretSpawn.z - -178.445) < 0.001)
            assert(turretSpawn.rot == 199)
            assert(instance:getLocalVar('fireMode') == 0)

            -- Every combat entity is instance-bound but dormant before the escort.
            for offset = 0, 14 do
                if offset ~= 9 then
                    local combatant = mobs[mobBase + offset]
                    assert(combatant, fmt('missing Fire in the Hole actor {}', mobBase + offset))
                    assert(not combatant:isSpawned(), fmt('Fire in the Hole actor {} spawned before escort', mobBase + offset))
                end
            end

            xi.test.world:skipTime(5)
            assert(player:getZoneID() == xi.zone.RUHOTZ_SILVERMINES)
            assert(player:getCharVar('Quest[7][36]Prog') == 2)
            player.assert.no:hasKI(xi.ki.SILVERMINE_KEY)
            -- The packet test helper resolves a zone-global mob rather than an
            -- instance clone for Talk actions.  Drive the one-bit state written by
            -- Adelheid.lua's onTrigger and exercise the instance controller itself.
            instance:setLocalVar('fireEscortRequested', 1)
            GetCachedInstanceScript(9301).onInstanceTimeUpdate(instance, 1)
            assert(instance:getLocalVar('fireMode') == 1)
            assert(adelheid:isFollowingPath())

            -- Drive the first arrival synchronously and verify the exact captured
            -- ID/level/position mapping rather than waiting for the full walk.
            adelheid:clearPath()
            instance:setProgress(1)
            assert(instance:getLocalVar('fireMode') == 2)
            assert(mobs[mobBase + 0]:isSpawned() and mobs[mobBase + 0]:getMainLvl() == 67)
            assert(mobs[mobBase + 1]:isSpawned() and mobs[mobBase + 1]:getMainLvl() == 67)
            assert(mobs[mobBase + 2]:isSpawned() and mobs[mobBase + 2]:getMainLvl() == 67)
            assert(mobs[mobBase + 3]:isSpawned() and mobs[mobBase + 3]:getMainLvl() == 66)
            assert(mobs[mobBase + 4]:isSpawned() and mobs[mobBase + 4]:getMainLvl() == 68)
            local firstWaveSpawn = mobs[mobBase + 4]:getSpawnPos()
            assert(math.abs(firstWaveSpawn.x - 288.47) < 0.001)
            assert(math.abs(firstWaveSpawn.z - -61.98) < 0.001)
            assert(firstWaveSpawn.rot == 124)
        end)

        it('recycles entity IDs into the packet-observed delayed subwaves', function()
            local player, instance = createQuestAttempt()
            xi.test.world:skipTime(5)
            instance:setLocalVar('fireEscortRequested', 1)
            local fireScript = GetCachedInstanceScript(9301)
            fireScript.onInstanceTimeUpdate(instance, 1)

            local mobs    = mobsById(instance)
            local mobBase = zones[xi.zone.RUHOTZ_SILVERMINES].mob.FIRE_QUADAV_OFFSET
            instance:setProgress(4)

            for offset = 0, 3 do
                assert(mobs[mobBase + offset]:isSpawned())
                mobs[mobBase + offset]:takeDamage(999999, player)
                assert(mobs[mobBase + offset]:isDead())
            end

            -- The single capture places the next subwave 3-4 seconds after clear;
            -- the implementation intentionally takes the observed upper bound.
            fireScript.onInstanceTimeUpdate(instance, 10)
            fireScript.onInstanceTimeUpdate(instance, 13)
            assert(not mobs[mobBase + 5]:isSpawned())
            fireScript.onInstanceTimeUpdate(instance, 14)
            for offset = 5, 8 do
                assert(mobs[mobBase + offset]:isSpawned())
            end

            local secondWaveSpawn = mobs[mobBase + 8]:getSpawnPos()
            assert(math.abs(secondWaveSpawn.x - 227.97) < 0.001)
            assert(secondWaveSpawn.rot == 94)
        end)

        it('advances only the packet-proven success outcome', function()
            local player, instance = createQuestAttempt()
            xi.test.world:skipTime(5)
            player.packets:clear()
            instance:setProgress(6)

            assert(instance:completed())
            assert(player:getCharVar('Quest[7][36]Prog') == 3)
            assertEventParams(player, { 300, -24498, 18895, 650, 0, 0, 0, 0 })
            player.events:expect({ eventId = 10000, finishOption = 0 })
            assert(player:getLocalVar('fireInTheHoleExit') == 2)
            assert(player:isPendingZone())
        end)

        it('preserves retry progress on Adelheid failure', function()
            local player, instance = createQuestAttempt()
            xi.test.world:skipTime(5)
            player.packets:clear()
            instance:fail()

            assert(instance:failed())
            assert(player:getCharVar('Quest[7][36]Prog') == 2)
            assertEventParams(player, { 500, -24375, 19974, 1675, 0, 0, 0, 0 })
            player.events:expect({ eventId = 10000, finishOption = 0 })
            assert(player:getLocalVar('fireInTheHoleExit') == 2)
            assert(player:isPendingZone())
        end)
    end)

    describe('A Nation on the Brink packet-backed allied battle', function()
        local function readInt32(packet, offset)
            local value =
                packet.data[offset] +
                packet.data[offset + 1] * 0x100 +
                packet.data[offset + 2] * 0x10000 +
                packet.data[offset + 3] * 0x1000000

            return value >= 0x80000000 and value - 0x100000000 or value
        end

        local function assertEventParams(player, expected)
            local eventPacket
            for _, packet in ipairs(player.packets:getIncoming()) do
                if packet.type == 0x034 then
                    eventPacket = packet
                end
            end

            assert(eventPacket, 'expected an incoming 0x034 event packet')
            for index, value in ipairs(expected) do
                assert(readInt32(eventPacket, 8 + (index - 1) * 4) == value)
            end
        end

        local function createMissionAttempt()
            -- A non-entrance source zone makes direct instance construction avoid
            -- requiring a synthetic Underpass Hatch event target in this system test.
            local player = xi.test.world:spawnPlayer({ zone = xi.zone.SAUROMUGUE_CHAMPAIGN_S })
            player:setLevel(99)
            player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.A_NATION_ON_THE_BRINK)
            player:setMissionStatus(xi.mission.log_id.WOTG, 1)
            player:addKeyItem(xi.ki.UNDERPASS_HATCH_KEY)
            player:createInstance(8603)
            xi.test.world:tick(xi.tick.TIME)

            local instance = player:getInstance()
            assert(instance and instance:getID() == 8603)
            -- Registration zones the entrant on a four-second test timer.  Finish
            -- that transition so completion callbacks see the current player.
            xi.test.world:skipTime(5)
            assert(player:getZoneID() == xi.zone.EVERBLOOM_HOLLOW)
            return player, instance, GetCachedInstanceScript(8603)
        end

        local function mobsById(instance)
            local mobs = {}
            for _, mob in pairs(instance:getMobs()) do
                mobs[mob:getID()] = mob
            end

            return mobs
        end

        it('creates the exact forty actors and keeps the boss staged', function()
            local player, instance = createMissionAttempt()
            local mobs             = mobsById(instance)
            local ID               = zones[xi.zone.EVERBLOOM_HOLLOW]
            local rongelouts       = mobs[ID.mob.NATION_ALLY_OFFSET]
            local boss             = mobs[ID.mob.NATION_BOSS]
            local nickel           = mobs[ID.mob.NATION_ENEMY_OFFSET + 5]
            local missionary       = mobs[ID.mob.NATION_ENEMY_OFFSET + 25]
            local rongeloutsSpawn  = rongelouts:getSpawnPos()

            assert(instance:getTimeLimit() == 1800)
            assert(#instance:getMobs() == 40)
            assert(rongelouts and rongelouts:isSpawned() and rongelouts:getMainLvl() == 70)
            assert(math.abs(rongeloutsSpawn.x - -154.876) < 0.001,
                fmt('Rongelouts spawn X {} != -154.876', rongeloutsSpawn.x))
            assert(math.abs(rongeloutsSpawn.y - 19.799) < 0.001,
                fmt('Rongelouts spawn Y {} != 19.799', rongeloutsSpawn.y))
            assert(math.abs(rongeloutsSpawn.z - -154.559) < 0.001,
                fmt('Rongelouts spawn Z {} != -154.559', rongeloutsSpawn.z))
            assert(rongelouts:getMobMod(xi.mobMod.SKILL_LIST) == 2113)
            assert(boss, 'expected packet actor One-eyed Gwajboj')
            assert(not boss:isSpawned(), 'Gwajboj must remain staged until all thirty troops fall')
            assert(boss:getModelId() == 0x081B)
            assert(boss:getSpellListId() == 570)
            assert(boss:getMobMod(xi.mobMod.SKILL_LIST) == 2119)
            assert(nickel, 'expected packet actor Nickel Quadav')
            assert(nickel:isSpawned(), 'Nickel Quadav should be active at entry')
            assert(nickel:getMaxHP() == 2628, 'Nickel Quadav HP was ' .. nickel:getMaxHP())
            assert(nickel:getMobMod(xi.mobMod.SKILL_LIST) == 2120)
            assert(nickel:hasImmunity(xi.immunity.LIGHT_SLEEP))
            assert(nickel:hasImmunity(xi.immunity.DARK_SLEEP))
            assert(missionary, 'expected packet actor Yagudo Missionary')
            assert(missionary:isSpawned(), 'Yagudo Missionary should be active at entry')
            assert(missionary:getMaxHP() == 2601, 'Yagudo Missionary HP was ' .. missionary:getMaxHP())
            local missionarySpawn = missionary:getSpawnPos()
            assert(math.abs(missionarySpawn.x - -172.356) < 0.001)
            assert(missionarySpawn.rot == 157)

            xi.test.world:skipTime(5)
            player.assert.no:hasKI(xi.ki.UNDERPASS_HATCH_KEY)
        end)

        it('gates each allied trio from its first wing to its second', function()
            local player, instance, nationScript = createMissionAttempt()
            local mobs       = mobsById(instance)
            local enemyBase  = zones[xi.zone.EVERBLOOM_HOLLOW].mob.NATION_ENEMY_OFFSET

            nationScript.onInstanceTimeUpdate(instance, 131)
            assert(instance:getLocalVar('nationMarchStarted') == 0)

            for offset = 0, 4 do
                mobs[enemyBase + offset]:takeDamage(999999, player)
            end

            nationScript.onInstanceTimeUpdate(instance, 132)
            assert(instance:getLocalVar('nationMarchStarted') == 1)
            assert(instance:getLocalVar('nationWing1Stage') == 2)
            assert(instance:getLocalVar('nationWing2Stage') == 1)
            assert(instance:getLocalVar('nationWing3Stage') == 1)
            assert(not instance:failed())
        end)

        it('allows surviving allies to win after the player falls', function()
            local player, instance, nationScript = createMissionAttempt()
            local mobs      = mobsById(instance)
            local ID        = zones[xi.zone.EVERBLOOM_HOLLOW]
            local enemyBase = ID.mob.NATION_ENEMY_OFFSET

            for offset = 0, 29 do
                mobs[enemyBase + offset]:takeDamage(999999, player)
            end

            nationScript.onInstanceTimeUpdate(instance, 132)
            local boss = mobs[ID.mob.NATION_BOSS]
            assert(boss:isSpawned())
            -- Level-derived battle stats are initialized only when the staged mob
            -- spawns, so validate them at the observed boss transition.
            assert(boss:getMainLvl() == 78)
            assert(boss:getMaxHP() == 16646, 'Gwajboj HP was ' .. boss:getMaxHP())
            assert(instance:getLocalVar('nationBossSpawned') == 1)

            local romaa = mobs[ID.mob.NATION_ALLY_OFFSET + 2]
            player:setHP(0)
            boss:takeDamage(999999, romaa)
            player.packets:clear()
            nationScript.onInstanceTimeUpdate(instance, 133)

            assert(instance:completed())
            assert(player:getMissionStatus(xi.mission.log_id.WOTG) == 2)
            assertEventParams(player, { 300, 1726187, 2963, 0, 0, 0, 0, 0 })
        end)

        it('does not advance mission state on the uncaptured failure path', function()
            local player, instance = createMissionAttempt()
            xi.test.world:skipTime(5)
            instance:fail()

            assert(instance:failed())
            assert(player:getMissionStatus(xi.mission.log_id.WOTG) == 1)
            player.assert.no:hasKI(xi.ki.UNDERPASS_HATCH_KEY)
        end)
    end)
end)
