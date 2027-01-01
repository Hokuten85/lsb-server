-- Retail packet source SHA-256:
-- 974ccf94637d0fb4975796a311fdf3530eac361d807b77be4530088975dfac44
-- Normalized observation SHA-256:
-- 4e193ae057ef1474873f97cb58936aef93566b60a570fe32762ce6665c5a326e
-- Community baseline: BG Wiki permanent revision 732849.
local dungeons = require('scripts/zones/Everbloom_Hollow/dungeons_and_dancers')

describe('Dungeons and Dancers packet-backed instance', function()
    local wallCases =
    {
        { npc = 17129742, door = 17129695, event = 25, params = { 0, 2147483647, 6, 3, 0, 0, 0, 0 } },
        { npc = 17129728, door = 17129682, event = 12, params = { 0, 2147483647, 6, 3, 0, 0, 0, 0 } },
        { npc = 17129744, door = 17129696, event = 27, params = { 2760, 1, 6, 3, 0, 0, 0, 0 } },
        { npc = 17129735, door = 17129685, event = 19, params = { 1, 947, 6, 3, 0, 0, 0, 0 } },
        { npc = 17129733, door = 17129684, event = 17, params = { 1, 947, 6, 3, 0, 0, 0, 0 } },
        { npc = 17129737, door = 17129687, event = 20, params = { 2, 1, 6, 3, 0, 0, 0, 0 } },
        { npc = 17129741, door = 17129689, event = 24, params = { 2, 1, 6, 3, 0, 0, 0, 0 } },
    }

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

    local function tempRatstails(player)
        local count = 0
        for _, item in ipairs(player:findItems(xi.item.RATSTAIL_EXPLOSIVE, xi.inv.TEMP_ITEMS)) do
            count = count + item:getQuantity()
        end

        return count
    end

    local function getNpc(instance, npcId)
        local npc = GetNPCByID(npcId, instance)
        assert(npc, string.format('instance NPC %u is not registered', npcId))

        return npc
    end

    local function trigger(player, npc, expected)
        local pos = npc:getPos()
        player:setPos(pos.x, pos.y, pos.z, pos.rot)
        player.packets:clear()
        player.actions:trigger(npc, expected)
    end

    local function createMissionAttempt()
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.BATALLIA_DOWNS_S })
        player:setLevel(99)
        player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.DUNGEONS_AND_DANCERS)
        player:setCharVar('Mission[5][22]Status', 1)
        player:addKeyItem(xi.keyItem.AROMA_BUG)
        player:addStatusEffect(xi.effect.HASTE, { power = 1000, duration = 300, origin = player })
        player:createInstance(xi.zone.EVERBLOOM_HOLLOW, 'dungeons_and_dancers')
        xi.test.world:tick(xi.tick.TIME)

        local instance = player:getInstance()
        assert(instance and instance:getZone():getID() == xi.zone.EVERBLOOM_HOLLOW and instance:getName() == 'dungeons_and_dancers')
        xi.test.world:skipTime(5)
        assert(player:getZoneID() == xi.zone.EVERBLOOM_HOLLOW)

        return player, instance
    end

    it('registers the observed actors and grants two separate temporary explosives', function()
        local player, instance = createMissionAttempt()

        assert(instance:getTimeLimit() == 1800)
        assert(#instance:getMobs() == 4)
        player.assert.no:hasKI(xi.keyItem.AROMA_BUG)
        assert(tempRatstails(player) == 2)
        assert(player:hasStatusEffect(xi.effect.HASTE))

        local initialRatstails = player:findItems(xi.item.RATSTAIL_EXPLOSIVE, xi.inv.TEMP_ITEMS)
        assert(#initialRatstails == 2)
        assert(initialRatstails[1]:getQuantity() == 1 and initialRatstails[2]:getQuantity() == 1)

        for _, wall in ipairs(wallCases) do
            assert(getNpc(instance, wall.door):getAnimation() == 9)
        end

        local mobs = {}
        for _, mob in ipairs(instance:getMobs()) do
            mobs[mob:getID()] = mob
            assert(mob:getMainLvl() == 75)
            assert(mob:isSpawned())
        end

        -- The capture and nonzero SQL rows establish exactly these four.  The
        -- unused 17129606/10 rows have neither an observation nor a valid home.
        assert(mobs[17129607] and mobs[17129608] and mobs[17129609] and mobs[17129611])
        assert(not mobs[17129606] and not mobs[17129610])
        assert(math.abs(mobs[17129607]:getXPos() - 85.146) < 0.001)
        assert(math.abs(mobs[17129611]:getZPos() - 10.825) < 0.001)
    end)

    it('opens all seven packet-observed walls once and consumes one slot each', function()
        local player, instance = createMissionAttempt()

        for index, wall in ipairs(wallCases) do
            if tempRatstails(player) == 0 then
                assert(player:addTempItem(xi.item.RATSTAIL_EXPLOSIVE))
            end

            local before = tempRatstails(player)
            local npc    = getNpc(instance, wall.npc)
            trigger(player, npc, { eventId = wall.event, finishOption = 1 })
            assertEventParams(player, wall.params)
            assert(tempRatstails(player) == before - 1)
            assert(getNpc(instance, wall.door):getAnimation() == 8)

            -- A duplicate finish packet cannot consume another temporary slot.
            local after = tempRatstails(player)
            dungeons.onDirectWallEventFinish(player, wall.event, 1, npc)
            assert(tempRatstails(player) == after, string.format('wall case %u was not idempotent', index))
        end
    end)

    it('arms and detonates the observed virtual-firesand green route', function()
        local player, instance = createMissionAttempt()
        local detonator        = getNpc(instance, 17129736)
        local greenSwitch      = getNpc(instance, 17129750)
        local redSwitch        = getNpc(instance, 17129749)

        trigger(player, redSwitch)
        player.events:expectNotInEvent()
        assert(instance:getLocalVar('dungeonsGreenActivated') == 0)

        trigger(player, detonator, { eventId = 31, finishOption = 0 })
        trigger(player, detonator, { eventId = 33, finishOption = 1 })
        assert(instance:getLocalVar('dungeonsGreenArmed') == 1)
        player.assert.no:hasItem(xi.item.JAR_OF_FIRESAND)

        trigger(player, greenSwitch, { eventId = 36, finishOption = 1 })
        assert(instance:getLocalVar('dungeonsGreenActivated') == 1)
        assert(getNpc(instance, 17129686):getAnimation() == 8)
    end)

    it('places a fixed three-ratstail actor and enforces the personal cap', function()
        local player, instance = createMissionAttempt()
        local goblin           = GetMobByID(17129611, instance)
        local drop             = getNpc(instance, 17129635)

        assert(goblin and goblin:isSpawned())
        goblin:takeDamage(999999, player)
        assert(goblin:isDead())
        -- Direct takeDamage bypasses the combat action's Lua onMobDeath hook in
        -- the test harness, so dispatch the same shared callback explicitly.
        dungeons.onGoblinDeath(goblin)
        assert(instance:getLocalVar('dungeonsDrop1') == 3)
        assert(drop:getStatus() == xi.status.NORMAL)
        assert(math.abs(drop:getXPos() - goblin:getXPos()) < 0.001)

        trigger(player, drop, { eventId = 100, finishOption = 999 })
        assert(instance:getLocalVar('dungeonsDrop1') == 3)
        assert(tempRatstails(player) == 2)

        trigger(player, drop, { eventId = 100, finishOption = 101 })
        assertEventParams(player, { 3, 3, 6, 3, 0, 0, 0, 0 })
        assert(instance:getLocalVar('dungeonsDrop1') == 2)
        assert(tempRatstails(player) == 3)

        trigger(player, drop, { eventId = 100, finishOption = 101 })
        assert(instance:getLocalVar('dungeonsDrop1') == 2)
        assert(tempRatstails(player) == 3)

        -- Spend one slot between pickups, then prove the fixed actor depletes
        -- from 3 -> 2 -> 1 -> 0 and disappears exactly at zero.
        trigger(player, getNpc(instance, 17129742), { eventId = 25, finishOption = 1 })
        assert(tempRatstails(player) == 2)
        trigger(player, drop, { eventId = 100, finishOption = 101 })
        assert(instance:getLocalVar('dungeonsDrop1') == 1)
        assert(tempRatstails(player) == 3)

        trigger(player, getNpc(instance, 17129728), { eventId = 12, finishOption = 1 })
        assert(tempRatstails(player) == 2)
        trigger(player, drop, { eventId = 100, finishOption = 101 })
        assert(instance:getLocalVar('dungeonsDrop1') == 0)
        assert(tempRatstails(player) == 3)
        assert(drop:getStatus() == xi.status.DISAPPEAR)
    end)

    it('completes the party through the exit with the exact success tuple', function()
        local player, instance = createMissionAttempt()
        local exit             = getNpc(instance, 17129768)

        trigger(player, exit, { eventId = 38, finishOption = 1 })
        assert(instance:completed())
        assert(player:getCharVar('Mission[5][22]Status') == 2)
        assertEventParams(player, { 300, 1, 6, 3, 0, 0, 0, 0 })
        player.events:expect({ eventId = 10000, finishOption = 0 })
        assert(player:isPendingZone())
    end)

    it('preserves retry progress and does not emit success on failure', function()
        local player, instance = createMissionAttempt()
        player.packets:clear()
        instance:fail()

        assert(instance:failed())
        assert(player:getCharVar('Mission[5][22]Status') == 1)
        player.events:expectNotInEvent()
        assert(player:isPendingZone())
    end)
end)
