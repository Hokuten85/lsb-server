-- Packet evidence report SHA256:
-- 99875FDF769E9E3CAF7C4263411CB447672D54284C746EA133E3B2FFF965BD7D
-- These tests pin entity metadata, executable role routing, and manually
-- populated event-2 transport.  Random contents, spawning, lifecycle, and
-- floor policy remain leads.
describe('Silver Sea Remnants packet-observed temporary-item crates', function()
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
        player:createInstance(xi.zone.SILVER_SEA_REMNANTS, 'silver_sea_remnants')
        xi.test.world:tick(xi.tick.TIME)

        local instance = player:getInstance()
        assert(instance and instance:getZone():getID() == xi.zone.SILVER_SEA_REMNANTS and instance:getName() == 'silver_sea_remnants')
        xi.test.world:skipTime(5)
        assert(player:getZoneID() == xi.zone.SILVER_SEA_REMNANTS)
        player.events:expect({ eventId = 101, finishOption = 0 })

        return player, instance, zones[xi.zone.SILVER_SEA_REMNANTS]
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

    it('loads only packet-proven identity mappings and entity metadata', function()
        local _, instance, ID = createRemnants()

        assert(ID.text.TEMP_ITEM == 7066)
        assert(ID.text.HAVE_TEMP_ITEM == 7254)
        assert(ID.npc.TEMP_BOX_EMPTY_ITEM == xi.item.CAGE_OF_S_REMNANTS_FIREFLIES)
        for _, crateID in ipairs(ID.npc.PACKET_OBSERVED_EVENT2_CRATES) do
            getCrate(instance, crateID)
        end

        local eventCrate = getCrate(instance, ID.npc.PACKET_OBSERVED_EVENT2_CRATES[1])
        local eventPos   = eventCrate:getPos()
        assert(eventPos.x == -352.5)
        assert(eventPos.y == -1)
        assert(eventPos.z == -287.5)
        assert(eventPos.rot == 32)
        assert(eventCrate:getModelId() == 0x03C5)
        assert(eventCrate:getSpeed() == 40)
        assert(eventCrate:getAnimationSub() == 12)
        assert(eventCrate:getStatus() == xi.status.NORMAL)

        local c1Crate = getCrate(instance, ID.npc.PACKET_OBSERVED_C1_CRATE)
        local c1Pos   = c1Crate:getPos()
        assert(c1Pos.x == 340)
        assert(c1Pos.y == 15.5)
        assert(c1Pos.z == -220)
        assert(c1Pos.rot == 192)
        assert(c1Crate:getModelId() == 0x03C1)
        assert(c1Crate:getSpeed() == 40)
        assert(c1Crate:getAnimationSub() == 8)
        assert(c1Crate:getStatus() == xi.status.NORMAL)
    end)

    it('loads packet-proven route-door identities without the former one-ID displacement', function()
        local _, instance = createRemnants()

        -- Retail 0x00E rows in artifact
        -- fc2c96e47728e5a32221c262953b41bcbd733d709dd9485373881b37ad7aa27c
        -- bind these actor IDs, packet names, and positions directly.  The omitted rows were
        -- not encountered and are covered only by the contiguous SQL correction, not by this test.
        local observedDoors =
        {
            { 17089385, '_240',  340.000, 13.987, -200.000 },
            { 17089386, '_241',  320.000, 13.987, -220.000 },
            { 17089387, '_242',  360.000, 13.987, -220.000 },
            { 17089390, '_245',  320.000,  1.987, -500.000 },
            { 17089391, '_246',  360.000,  1.987, -500.000 },
            { 17089392, '_247',  460.000,  1.987, -440.000 },
            { 17089393, '_248',  460.000,  9.987, -360.000 },
            { 17089394, '_249',  339.899, -2.012, -440.000 },
            { 17089395, '_24a',  340.000, -2.012, -320.000 },
            { 17089398, '_24d',  280.000, -6.012,  420.000 },
            { 17089399, '_24e',  260.000, -2.012,  480.000 },
            { 17089401, '_24g',  420.000, -2.012,  600.000 },
            { 17089402, '_24h',  420.000, -2.012,  480.000 },
            { 17089403, '_24i',  400.000, -6.012,  420.000 },
            { 17089408, '_24n', -400.000, -2.012, -300.000 },
            { 17089409, '_24o', -280.000, -2.012, -300.000 },
            { 17089410, '_24p', -219.999, -6.012, -320.000 },
            { 17089413, '_24s', -340.000, -2.012, -360.000 },
            { 17089414, '_24t', -360.000, -2.012,   20.000 },
            { 17089415, '_24u', -320.000, -2.012,   20.000 },
            { 17089416, '_24v', -340.000, -2.012,  640.000 },
            { 17089417, '_24w', -340.000, -6.000,  600.000 },
            { 17089418, '_24x', -340.000, -6.000,  600.000 },
        }

        for _, expected in ipairs(observedDoors) do
            local door = GetNPCByID(expected[1], instance)
            assert(door, string.format('missing instance door %u', expected[1]))
            assert(door:getName() == expected[2])

            local pos = door:getPos()
            assert(math.abs(pos.x - expected[3]) < 0.002)
            assert(math.abs(pos.y - expected[4]) < 0.002)
            assert(math.abs(pos.z - expected[5]) < 0.002)
        end

        assert(GetNPCByID(17089419, instance) == nil)
    end)

    it('replays exact eight-parameter packing, selection, and cancellation', function()
        local player, instance = createRemnants()
        local crate            = getCrate(instance, 17088806)

        crate:resetLocalVars()
        crate:setStatus(xi.status.NORMAL)
        crate:setLocalVar('itemsPicked', 1)
        setSlot(crate, 1, xi.item.FLASK_OF_HEALING_POWDER, 1)
        setSlot(crate, 2, xi.item.DUSTY_ELIXIR, 1)
        setSlot(crate, 3, xi.item.BOTTLE_OF_VICARS_DRINK, 2)
        setSlot(crate, 4, xi.item.HI_POTION, 1)

        local expectedBefore =
        {
            70858,
            70969,
            136511,
            69652,
            5401,
            5401,
            5401,
            5401,
        }

        player.packets:clear()
        local pos = crate:getPos()
        player:setPos(pos.x, pos.y, pos.z, pos.rot)
        player.actions:trigger(crate, { eventId = 2, finishOption = 0x40000000 })
        assertEventParams(player, expectedBefore)

        xi.salvage.tempBoxFinish(player, 2, 1, crate)
        assert(player:hasItem(xi.item.FLASK_OF_HEALING_POWDER, xi.inv.TEMP_ITEMS))
        assert(crate:getLocalVar('itemID_1') == xi.item.FLASK_OF_HEALING_POWDER)
        assert(crate:getLocalVar('itemAmount_1') == 0)
        assert(crate:getLocalVar('itemAmount_2') == 1)
        assert(crate:getLocalVar('itemAmount_3') == 2)
        assert(crate:getLocalVar('itemAmount_4') == 1)

        local expectedAfter =
        {
            5322,
            70969,
            136511,
            69652,
            5401,
            5401,
            5401,
            5401,
        }

        player.packets:clear()
        player.actions:trigger(crate, { eventId = 2, finishOption = 0x40000000 })
        assertEventParams(player, expectedAfter)
        assert(crate:getLocalVar('itemID_1') == xi.item.FLASK_OF_HEALING_POWDER)
        assert(crate:getLocalVar('itemAmount_1') == 0)
        assert(crate:getLocalVar('itemAmount_2') == 1)
        assert(crate:getLocalVar('itemAmount_3') == 2)
        assert(crate:getLocalVar('itemAmount_4') == 1)
        for slot = 5, 8 do
            assert(crate:getLocalVar('itemID_' .. slot) == xi.item.CAGE_OF_S_REMNANTS_FIREFLIES)
            assert(crate:getLocalVar('itemAmount_' .. slot) == 0)
        end
    end)

    it('routes the central C1 actor to the direct cell crate behavior', function()
        local player, instance, ID = createRemnants()
        local crate                = getCrate(instance, ID.npc.PACKET_OBSERVED_C1_CRATE)
        local pos                  = crate:getPos()

        player:setPos(pos.x, pos.y, pos.z, pos.rot)
        player.actions:trigger(crate)
        player.events:expectNotInEvent()
        assert(crate:getLocalVar('open') == 1)

        -- The retail caplog observed ten cell-pool additions.  The shared
        -- handler owns their fixed/random composition; this routing test pins
        -- that the Silver Sea actor reaches it exactly once.
        player.actions:trigger(crate)
        assert(crate:getLocalVar('open') == 1)
    end)
end)
