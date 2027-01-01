describe('Saving Private Ryaaf packet-backed instance', function()
    local assaultId = xi.assault.mission.SAVING_PRIVATE_RYAAF

    local function near(actual, expected)
        return math.abs(actual - expected) < 0.001
    end

    local function createAttempt(completedBefore)
        -- A non-entrance source zone lets the instance helper bypass a synthetic
        -- Runic Seal event target while still exercising the real instance code.
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.BATALLIA_DOWNS })
        player:setLevel(99)
        player:addAssault(assaultId)
        if completedBefore then
            player:completeAssault(assaultId)
            player:addAssault(assaultId)
        end

        player:createInstance(xi.zone.PERIQIA, 'saving_private_ryaaf')
        xi.test.world:tick(xi.tick.TIME)

        local instance = player:getInstance()
        assert(instance and instance:getZone():getID() == xi.zone.PERIQIA and instance:getName() == 'saving_private_ryaaf')
        xi.test.world:skipTime(5)
        assert(player:getZoneID() == xi.zone.PERIQIA)

        return player, instance
    end

    local function readInt32(packet, offset)
        local value =
            packet.data[offset] +
            packet.data[offset + 1] * 0x100 +
            packet.data[offset + 2] * 0x10000 +
            packet.data[offset + 3] * 0x1000000

        return value >= 0x80000000 and value - 0x100000000 or value
    end

    local function itemQuantity(player, itemId)
        local quantity = 0
        for _, item in ipairs(player:findItems(itemId, xi.inv.INVENTORY)) do
            quantity = quantity + item:getQuantity()
        end

        return quantity
    end

    it('registers the complete actor envelope without replacing roaming homes', function()
        local player, instance = createAttempt()
        assert(instance:getTimeLimit() == 1800)
        assert(#instance:getMobs() == 23)

        for mobId = 17006635, 17006657 do
            assert(GetMobByID(mobId, instance), string.format('missing instance mob %u', mobId))
        end

        for npcId = 17006809, 17006817 do
            assert(GetNPCByID(npcId, instance), string.format('missing instance NPC %u', npcId))
        end

        local expectedDoors =
        {
            { id = 17006840, name = '_1k1', x = -199.863, y = -18.901, z = 380.079 },
            { id = 17006841, name = '_1k2', x = 80.136,   y = -18.757, z = 380.079 },
            { id = 17006842, name = '_1k3', x = -140.080, y = -18.660, z = 320.136 },
            { id = 17006843, name = '_1k4', x = -79.863,  y = -18.675, z = 300.080 },
        }

        for _, expected in ipairs(expectedDoors) do
            local npcId = expected.id
            local door = GetNPCByID(npcId, instance)
            assert(door and door:getAnimation() == xi.animation.CLOSE_DOOR)
            assert(door:getName() == expected.name)
            assert(door:getStatus() == xi.status.NORMAL)
            assert(near(door:getXPos(), expected.x))
            assert(near(door:getYPos(), expected.y))
            assert(near(door:getZPos(), expected.z))
        end

        local expectedLevels = { 81, 81, 82, 81, 81, 82 }
        local expectedHomes =
        {
            { -40.990,  -16.070, 458.704 },
            { -20.010,  -16.220, 456.817 },
            { -24.360,  -16.230, 347.897 },
            { -141.900, -16.210, 339.234 },
            { -94.140,  -16.170, 502.050 },
            { -26.400,  -15.920, 455.917 },
        }

        for offset, expectedLevel in ipairs(expectedLevels) do
            local mob  = GetMobByID(17006649 + offset, instance)
            local home = mob:getSpawnPos()
            assert(mob:getMainLvl() == expectedLevel)
            assert(near(home.x, expectedHomes[offset][1]))
            assert(near(home.y, expectedHomes[offset][2]))
            assert(near(home.z, expectedHomes[offset][3]))
        end

        local chigoe = GetMobByID(17006635, instance)
        assert(chigoe:getMobMod(xi.mobMod.ADD_EFFECT) == 1)
        assert(bit.band(chigoe:getMobMod(xi.mobMod.DETECTION), xi.detects.SIGHT) ~= 0)
        assert(bit.band(chigoe:getMobMod(xi.mobMod.DETECTION), xi.detects.HEARING) ~= 0)

        local undead = GetMobByID(17006650, instance)
        assert(bit.band(undead:getMobMod(xi.mobMod.DETECTION), xi.detects.HEARING) ~= 0)
        assert(bit.band(undead:getMobMod(xi.mobMod.DETECTION), xi.detects.ABILITY) ~= 0)
    end)

    it('maps all five community patterns and preserves captured pattern 5 IDs', function()
        local player, instance = createAttempt()
        local system           = xi.assault.savingPrivateRyaaf
        local captiveIds =
        {
            ryaaf     = 17006811,
            balarahb  = 17006812,
            rhagmakah = 17006813,
        }

        for layoutIndex, layout in ipairs(system.layouts) do
            assert(system.applyLayout(instance, layoutIndex))
            local falseIndex = 1
            for roomIndex, occupant in ipairs(layout) do
                local expectedId = captiveIds[occupant]
                if occupant == 'undead' then
                    expectedId = ({ 17006657, 17006656 })[falseIndex]
                    falseIndex = falseIndex + 1
                end

                local room    = system.rooms[roomIndex]
                local actorId = instance:getLocalVar(string.format('SavingRyaafRoom%d', roomIndex))
                local actor   = captiveIds[occupant] and GetNPCByID(actorId, instance) or GetMobByID(actorId, instance)
                assert(actorId == expectedId and actor)
                assert(near(actor:getXPos(), room.x) and near(actor:getYPos(), room.y) and near(actor:getZPos(), room.z))
                assert(actor:getAnimation() == xi.animation.HEALING)

                local expectedRot = captiveIds[occupant] and room.captiveRot or room.disguisedRot
                assert(actor:getRotPos() == expectedRot)
            end
        end

        assert(instance:getLocalVar('SavingRyaafRoom1') == 17006657)
        assert(instance:getLocalVar('SavingRyaafRoom2') == 17006811)
        assert(instance:getLocalVar('SavingRyaafRoom3') == 17006812)
        assert(instance:getLocalVar('SavingRyaafRoom4') == 17006813)
        assert(instance:getLocalVar('SavingRyaafRoom5') == 17006656)
    end)

    it('activates a false captive once when a player reaches its room', function()
        local player, instance = createAttempt()
        local system           = xi.assault.savingPrivateRyaaf
        system.applyLayout(instance, 5)

        local falseCaptive = GetMobByID(17006657, instance)
        local room         = system.rooms[1]
        player:setPos(room.x, room.y, room.z)
        assert(falseCaptive:getUntargetable())
        assert(falseCaptive:getMobMod(xi.mobMod.NO_AGGRO) == 1)
        assert(falseCaptive:getMobMod(xi.mobMod.NO_MOVE) == 1)

        assert(system.revealRoom(player, 1))
        assert(not system.revealRoom(player, 1))
        assert(not falseCaptive:getUntargetable())
        assert(falseCaptive:getMobMod(xi.mobMod.NO_AGGRO) == 0)
        assert(falseCaptive:getMobMod(xi.mobMod.NO_MOVE) == 0)
        assert(falseCaptive:getAnimation() == xi.animation.ATTACK)
        xi.test.world:tickEntity(falseCaptive)
        local target = falseCaptive:getTarget()
        assert(target and target:getID() == player:getID())
    end)

    it('emits each survivor message once and gates completion on all three', function()
        local player, instance = createAttempt()
        local system           = xi.assault.savingPrivateRyaaf
        system.applyLayout(instance, 3) -- north Ryaaf, east Balarahb, south Rhagmakah
        player.packets:clear()

        for roomIndex = 1, 3 do
            assert(system.revealRoom(player, roomIndex))
            assert(not system.revealRoom(player, roomIndex))
            xi.test.world:skipTime(11)
            local captiveId = instance:getLocalVar(string.format('SavingRyaafRoom%d', roomIndex))
            xi.test.world:tickEntity(GetNPCByID(captiveId, instance))

            if roomIndex < 3 then
                assert(not instance:completed())
            end
        end

        assert(instance:completed())
        assert(instance:getProgress() == 3)
        assert(GetNPCByID(17006809, instance):getStatus() == xi.status.NORMAL)
        assert(GetNPCByID(17006810, instance):getStatus() == xi.status.NORMAL)

        local messageCounts = {}
        local seenMessages  = {}
        for _, packet in ipairs(player.packets:getIncoming()) do
            if packet.type == 0x036 then
                local messageId = packet.data[10] + packet.data[11] * 0x100
                messageId = bit.band(messageId, 0x7FFF)
                table.insert(seenMessages, messageId)
                if messageId >= 7543 and messageId <= 7555 then
                    messageCounts[messageId] = (messageCounts[messageId] or 0) + 1
                end
            end
        end

        for messageId = 7543, 7555 do
            assert(messageCounts[messageId] == 1, string.format(
                'message %u count was %s; seen: %s',
                messageId,
                tostring(messageCounts[messageId]),
                table.concat(seenMessages, ',')))
        end
    end)

    it('uses the exact Rune tuple and awards the leader once', function()
        local player, instance = createAttempt(true)
        player:setCharVar('Assault_Armband', 1)
        instance:complete()

        local rune       = GetNPCByID(17006810, instance)
        local runeScript = require('scripts/zones/Periqia/npcs/Rune_of_Release')
        player.packets:clear()
        runeScript.onTrigger(player, rune)

        local eventPacket
        for _, packet in ipairs(player.packets:getIncoming()) do
            if packet.type == 0x034 then
                eventPacket = packet
            end
        end

        assert(eventPacket, 'expected Rune event 100 packet')
        local expectedParams = { 3, 7, 2964, 0, 0, 0, 0, 0 }
        for index, expected in ipairs(expectedParams) do
            assert(readInt32(eventPacket, 8 + (index - 1) * 4) == expected)
        end

        local pointsBefore = player:getAssaultPoint(xi.assault.assaultArea.PERIQIA)
        runeScript.onEventFinish(player, 100, 1, rune)
        local pointsAfter = player:getAssaultPoint(xi.assault.assaultArea.PERIQIA)
        -- Entry already credited 100 AP.  Rune completion adds the remainder of
        -- the displayed 1,210-point leader award.
        assert(pointsAfter - pointsBefore == 1110)

        runeScript.onEventFinish(player, 100, 1, rune)
        assert(player:getAssaultPoint(xi.assault.assaultArea.PERIQIA) == pointsAfter)
    end)

    it('opens the lockbox once with an allowed appraisal and Hi-Potion +3', function()
        local player, instance = createAttempt()
        instance:complete()

        local content = xi.assault.contents[assaultId]
        local lockbox = GetNPCByID(17006809, instance)
        content:onLockboxOpen(player, lockbox)

        local appraisalCount =
            itemQuantity(player, xi.item.UNAPPRAISED_AXE) +
            itemQuantity(player, xi.item.UNAPPRAISED_POLEARM) +
            itemQuantity(player, xi.item.UNAPPRAISED_SHIELD) +
            itemQuantity(player, xi.item.UNAPPRAISED_BOX)

        assert(appraisalCount == 1)
        assert(itemQuantity(player, xi.item.HI_POTION_P3) == 1)

        content:onLockboxOpen(player, lockbox)
        local repeatedAppraisalCount =
            itemQuantity(player, xi.item.UNAPPRAISED_AXE) +
            itemQuantity(player, xi.item.UNAPPRAISED_POLEARM) +
            itemQuantity(player, xi.item.UNAPPRAISED_SHIELD) +
            itemQuantity(player, xi.item.UNAPPRAISED_BOX)

        assert(repeatedAppraisalCount == 1)
        assert(itemQuantity(player, xi.item.HI_POTION_P3) == 1)
    end)

    it('fails at the time limit and exits event 102 to Caedarva Mire', function()
        local player, instance = createAttempt()
        local pointsBefore     = player:getAssaultPoint(xi.assault.assaultArea.PERIQIA)
        GetCachedInstanceScript(xi.zone.PERIQIA, 'saving_private_ryaaf').onInstanceTimeUpdate(instance, 1801)

        assert(instance:failed())
        assert(player:getCharVar('AssaultFailed') == 1)
        assert(player:getAssaultPoint(xi.assault.assaultArea.PERIQIA) - pointsBefore == 0)

        player.events:expect({ eventId = 102, finishOption = 0 })
        assert(player:isPendingZone())
    end)
end)
