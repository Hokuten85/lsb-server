-- Packet evidence artifact SHA256:
-- 0B8F4BE2A13E5A5CA64803CE6091480AE76D0793EE3F3766C9EB795279CB960B
-- These tests pin only the observed event-2 storage and selection contract.
-- Enemy eligibility, drop rate, floor policy, and content weights remain leads.
describe('Arrapago Remnants temporary-item crates', function()
    local initialCrateID = 17080598
    local tempCrateIDs   =
    {
        17080586,
        17080587,
        17080588,
        17080589,
        17080590,
        17080591,
        17080592,
        17080593,
        17080594,
        17080595,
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
            -- 0x034 has a four-byte header and actor ID before its eight params.
            assert(readInt32(eventPacket, 8 + (index - 1) * 4) == value)
        end
    end

    local function createRemnants()
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.BATALLIA_DOWNS_S })
        player:createInstance(xi.zone.ARRAPAGO_REMNANTS, 'arrapago_remnants')
        xi.test.world:tick(xi.tick.TIME)

        local instance = player:getInstance()
        assert(instance and instance:getZone():getID() == xi.zone.ARRAPAGO_REMNANTS and instance:getName() == 'arrapago_remnants')
        xi.test.world:skipTime(5)
        assert(player:getZoneID() == xi.zone.ARRAPAGO_REMNANTS)
        player.events:expect({ eventId = 101, finishOption = 0 })

        return player, instance
    end

    local function createSilverSeaRemnants()
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.BATALLIA_DOWNS_S })
        player:createInstance(xi.zone.SILVER_SEA_REMNANTS, 'silver_sea_remnants')
        xi.test.world:tick(xi.tick.TIME)

        local instance = player:getInstance()
        assert(instance and instance:getZone():getID() == xi.zone.SILVER_SEA_REMNANTS and instance:getName() == 'silver_sea_remnants')
        xi.test.world:skipTime(5)
        assert(player:getZoneID() == xi.zone.SILVER_SEA_REMNANTS)
        player.events:expect({ eventId = 101, finishOption = 0 })

        return player, instance
    end

    local function getCrate(instance, crateID)
        local crate = GetNPCByID(crateID, instance)
        assert(crate, string.format('instance-local crate %u is not registered', crateID))

        return crate
    end

    local function setSlot(crate, slot, itemID, quantity)
        crate:setLocalVar('itemID_' .. slot, itemID)
        crate:setLocalVar('itemAmount_' .. slot, quantity)
    end

    it('separates the entrance crate from the hidden reusable pool', function()
        local player, instance = createRemnants()
        local initial          = getCrate(instance, initialCrateID)

        assert(initial:getStatus() == xi.status.NORMAL)
        assert(initial:getAnimationSub() == 8)
        for _, crateID in ipairs(tempCrateIDs) do
            local crate = getCrate(instance, crateID)
            assert(crate:getStatus() == xi.status.DISAPPEAR)
            assert(crate:getLocalVar('itemsPicked') == 0)
        end

        local pos = initial:getPos()
        player:setPos(pos.x, pos.y, pos.z, pos.rot)
        player.actions:trigger(initial)
        player.events:expectNotInEvent()
        assert(initial:getLocalVar('open') == 1)
    end)

    it('sends all eight event parameters with sentinels, duplicates, and depleted IDs', function()
        local player, instance = createRemnants()
        local crate            = getCrate(instance, tempCrateIDs[1])

        crate:setStatus(xi.status.NORMAL)
        crate:setLocalVar('itemsPicked', 1)
        setSlot(crate, 1, xi.item.DUSTY_ETHER, 2)
        setSlot(crate, 2, xi.item.DUSTY_SCROLL_OF_RERAISE, 1)
        setSlot(crate, 3, xi.item.DUSTY_ETHER, 1)
        setSlot(crate, 4, xi.item.HERMES_QUENCHER, 0)
        setSlot(crate, 5, xi.item.BOTTLE_OF_BODY_BOOST, 1)

        local expected =
        {
            xi.item.DUSTY_ETHER + 2 * 65536,
            xi.item.DUSTY_SCROLL_OF_RERAISE + 65536,
            xi.item.DUSTY_ETHER + 65536,
            xi.item.HERMES_QUENCHER,
            xi.item.BOTTLE_OF_BODY_BOOST + 65536,
            xi.item.CAGE_OF_A_REMNANTS_FIREFLIES,
            xi.item.CAGE_OF_A_REMNANTS_FIREFLIES,
            xi.item.CAGE_OF_A_REMNANTS_FIREFLIES,
        }

        local pos = crate:getPos()
        player:setPos(pos.x, pos.y, pos.z, pos.rot)
        player.packets:clear()
        player.actions:trigger(crate, { eventId = 2, finishOption = 0x40000000 })
        assertEventParams(player, expected)

        -- The raw cancel option is not a slot choice and mutates no state.
        assert(crate:getLocalVar('itemAmount_1') == 2)
        assert(crate:getLocalVar('itemAmount_2') == 1)
        assert(crate:getLocalVar('itemAmount_3') == 1)
        assert(crate:getLocalVar('itemID_4') == xi.item.HERMES_QUENCHER)
        assert(crate:getStatus() == xi.status.NORMAL)
    end)

    it('resamples the observed Arrapago count and can generate five duplicate slots', function()
        local _, instance = createRemnants()
        local crate       = getCrate(instance, tempCrateIDs[1])

        crate:resetLocalVars()
        stub('xi.salvage.getArrapagoTempBoxSlotCount', 5)
        stub('math.randomInt', function(minimum, _)
            return minimum
        end)

        xi.salvage.tempBoxPickItems(crate)

        for slot = 1, 5 do
            assert(crate:getLocalVar('itemID_' .. slot) == xi.item.BOTTLE_OF_BARBARIANS_DRINK)
            assert(crate:getLocalVar('itemAmount_' .. slot) == 1)
        end

        for slot = 6, 8 do
            assert(crate:getLocalVar('itemID_' .. slot) == 0)
            assert(crate:getLocalVar('itemAmount_' .. slot) == 0)
        end
    end)

    it('preserves the non-Arrapago maximum of three unique slots', function()
        local _, instance = createSilverSeaRemnants()
        local crate       = getCrate(instance, 17088806)

        crate:resetLocalVars()
        stub('math.randomInt', function(minimum, maximum)
            -- Force both optional legacy slots while selecting the first
            -- remaining candidate after each removal.
            return maximum == 10 and maximum or minimum
        end)

        xi.salvage.tempBoxPickItems(crate)

        local generatedItems = {}
        for slot = 1, 3 do
            local itemID = crate:getLocalVar('itemID_' .. slot)
            assert(itemID > 0)
            assert(not generatedItems[itemID], string.format('duplicate non-Arrapago item %u', itemID))
            generatedItems[itemID] = true
        end

        for slot = 4, 8 do
            assert(crate:getLocalVar('itemID_' .. slot) == 0)
            assert(crate:getLocalVar('itemAmount_' .. slot) == 0)
        end
    end)

    it('decrements only the selected quantity and retains its item ID', function()
        local player, instance = createRemnants()
        local crate            = getCrate(instance, tempCrateIDs[3])

        crate:setStatus(xi.status.NORMAL)
        crate:setLocalVar('itemsPicked', 1)
        setSlot(crate, 1, xi.item.DUSTY_ETHER, 2)
        setSlot(crate, 2, xi.item.DUSTY_SCROLL_OF_RERAISE, 1)
        setSlot(crate, 3, xi.item.DUSTY_POTION, 1)
        for slot = 4, 8 do
            setSlot(crate, slot, xi.item.CAGE_OF_A_REMNANTS_FIREFLIES, 0)
        end

        xi.salvage.tempBoxFinish(player, 2, 1, crate)
        assert(player:hasItem(xi.item.DUSTY_ETHER, xi.inv.TEMP_ITEMS))
        assert(crate:getLocalVar('itemID_1') == xi.item.DUSTY_ETHER)
        assert(crate:getLocalVar('itemAmount_1') == 1)
        assert(crate:getLocalVar('itemAmount_2') == 1)
        assert(crate:getLocalVar('itemAmount_3') == 1)
        assert(crate:getStatus() == xi.status.NORMAL)

        xi.salvage.tempBoxFinish(player, 2, 2, crate)
        assert(player:hasItem(xi.item.DUSTY_SCROLL_OF_RERAISE, xi.inv.TEMP_ITEMS))
        assert(crate:getLocalVar('itemID_2') == xi.item.DUSTY_SCROLL_OF_RERAISE)
        assert(crate:getLocalVar('itemAmount_2') == 0)
        assert(crate:getLocalVar('itemAmount_1') == 1)
        assert(crate:getLocalVar('itemAmount_3') == 1)
        assert(crate:getStatus() == xi.status.NORMAL)
    end)

    it('resets only the selected instance and permits clean crate reuse', function()
        local playerOne, instanceOne = createRemnants()
        local _, instanceTwo         = createRemnants()
        local crateOne              = getCrate(instanceOne, tempCrateIDs[1])
        local crateTwo              = getCrate(instanceTwo, tempCrateIDs[1])

        assert(crateOne ~= crateTwo)
        crateOne:setStatus(xi.status.NORMAL)
        crateTwo:setStatus(xi.status.NORMAL)
        setSlot(crateOne, 1, xi.item.DUSTY_ETHER, 2)
        setSlot(crateTwo, 1, xi.item.DUSTY_POTION, 4)

        xi.salvage.resetTempBoxes(playerOne)
        assert(crateOne:getStatus() == xi.status.DISAPPEAR)
        assert(crateOne:getLocalVar('itemID_1') == 0)
        assert(crateOne:getLocalVar('itemAmount_1') == 0)
        assert(crateTwo:getStatus() == xi.status.NORMAL)
        assert(crateTwo:getLocalVar('itemID_1') == xi.item.DUSTY_POTION)
        assert(crateTwo:getLocalVar('itemAmount_1') == 4)

        crateOne:setStatus(xi.status.NORMAL)
        setSlot(crateOne, 1, xi.item.DUSTY_ELIXIR, 1)
        assert(crateOne:getLocalVar('itemID_1') == xi.item.DUSTY_ELIXIR)
        assert(crateTwo:getLocalVar('itemID_1') == xi.item.DUSTY_POTION)
    end)
end)
