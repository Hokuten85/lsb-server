-- Complete Siegrune PacketViewer source SHA-256:
-- 4fcade5fbf856aa7889e8139562fd4b59a8f7c1bbc0a1b709cc6fcbab24e79e9
-- CaptureLogger transcript SHA-256:
-- bb48ca02da8d9296abb57f0e171b76a12cb3ff087b430350a543a1bb5b06b993
-- These tests pin the packet-proven Entry Gate re-entry value and event-2 zone
-- parameter.  Unknown event slots, chamber HP, composition odds, and loot rates
-- remain leads in toau-einherjar-siegrune-entry-audit-v1.md.
describe('Einherjar Siegrune entry packet fidelity', function()
    local originalEnabled
    local originalReentryTime

    local function readInt32(packet, offset)
        local value =
            packet.data[offset] +
            packet.data[offset + 1] * 0x100 +
            packet.data[offset + 2] * 0x10000 +
            packet.data[offset + 3] * 0x1000000

        return value >= 0x80000000 and value - 0x100000000 or value
    end

    local function packetParams(player, packetType, offset)
        local eventPacket
        for _, packet in ipairs(player.packets:getIncoming()) do
            if packet.type == packetType then
                eventPacket = packet
            end
        end

        assert(eventPacket, string.format('expected an incoming 0x%03X packet', packetType))

        local params = {}
        for index = 1, 8 do
            params[index] = readInt32(eventPacket, offset + (index - 1) * 4)
        end

        return params
    end

    local function eventParams(player)
        return packetParams(player, 0x034, 8)
    end

    local function makeEligiblePlayer(zoneId, rhapsody)
        local player = xi.test.world:spawnPlayer({ zone = zoneId })
        player:setLevel(99)
        player:addMission(xi.mission.log_id.TOAU, xi.mission.id.toau.IMMORTAL_SENTRIES)
        player:completeMission(xi.mission.log_id.TOAU, xi.mission.id.toau.IMMORTAL_SENTRIES)
        player:setCharVar('[ein]lockout', 0)
        player:addKeyItem(xi.keyItem.FL_WILDCAT_BADGE) -- Captured event rank parameter: 10.

        if rhapsody then
            player:addKeyItem(xi.keyItem.RHAPSODY_IN_AZURE)
        end

        -- The first Hazhalm spawn lazily loads settings.lua, so enable the
        -- content after zone initialization as well as in before_each.
        xi.einherjar.settings.EINHERJAR_ENABLED = true

        return player
    end

    before_each(function()
        originalEnabled     = xi.einherjar.settings.EINHERJAR_ENABLED
        originalReentryTime = xi.einherjar.settings.EINHERJAR_REENTRY_TIME
        xi.einherjar.settings.EINHERJAR_ENABLED = true
    end)

    after_each(function()
        xi.einherjar.settings.EINHERJAR_ENABLED      = originalEnabled
        xi.einherjar.settings.EINHERJAR_REENTRY_TIME = originalReentryTime
    end)

    it('uses one shared effective re-entry rule for display and persistence', function()
        xi.einherjar.settings.EINHERJAR_REENTRY_TIME = 9
        local normalPlayer   = makeEligiblePlayer(xi.zone.HAZHALM_TESTING_GROUNDS, false)
        local rhapsodyPlayer = makeEligiblePlayer(xi.zone.HAZHALM_TESTING_GROUNDS, true)

        assert(xi.einherjar.getReentryTime(normalPlayer) == 9)
        assert(xi.einherjar.getReentryTime(rhapsodyPlayer) == 1)

        local beforeNormal = GetSystemTime()
        xi.einherjar.recordLockout(normalPlayer)
        local normalExpiry = normalPlayer:getCharVar('[ein]lockout')
        assert(normalExpiry >= beforeNormal + 9 * 60 * 60)
        assert(normalExpiry <= GetSystemTime() + 9 * 60 * 60)

        local beforeRhapsody = GetSystemTime()
        xi.einherjar.recordLockout(rhapsodyPlayer)
        local rhapsodyExpiry = rhapsodyPlayer:getCharVar('[ein]lockout')
        assert(rhapsodyExpiry >= beforeRhapsody + 60 * 60)
        assert(rhapsodyExpiry <= GetSystemTime() + 60 * 60)
    end)

    it('sends the captured event-2 zone and Rhapsody re-entry parameters', function()
        local player = makeEligiblePlayer(xi.zone.HAZHALM_TESTING_GROUNDS, true)
        local expectedActors =
        {
            { 17097342, '_260' },
            { 17097343, nil },
            { 17097344, '_261' },
            { 17097345, '_262' },
            { 17097346, '_263' },
            { 17097347, '_264' },
            { 17097348, '_265' },
            { 17097349, '_266' },
            { 17097350, '_267' },
            { 17097351, '_268' },
            { 17097352, '_269' },
            { 17097353, 'Ramblix' },
        }

        -- The captured gate replaces the former Moogle at 17097342; historical
        -- DAT-derived IDs leave 17097343 vacant and retain every later actor ID.
        for _, expected in ipairs(expectedActors) do
            local actor = GetNPCByID(expected[1])
            if expected[2] then
                assert(actor and actor:getName() == expected[2],
                    fmt('Hazhalm actor {} was not {}', expected[1], expected[2]))
            else
                assert(not actor, fmt('Hazhalm actor {} should be vacant', expected[1]))
            end
        end

        local gate = GetNPCByID(17097342)
        assert(gate and gate:getName() == '_260')
        assert(gate:getRotPos() == 0)
        assert(gate:getAnimation() == 9)
        assert(gate:getStatus() == xi.status.NORMAL)
        assert(math.abs(gate:getXPos() - 486.000) < 0.001)
        assert(math.abs(gate:getYPos() - -227.600) < 0.001)
        assert(math.abs(gate:getZPos() - -20.000) < 0.001)

        player:addItem(xi.item.SMOLDERING_LAMP)
        player.packets:clear()
        player.actions:tradeNpc(17097342, { xi.item.SMOLDERING_LAMP }, { eventId = 2, finishOption = 0 })

        local params = eventParams(player)
        assert(params[1] == 78) -- Hazhalm zone ID, raw capture offset 8.
        assert(params[2] == 10)
        assert(params[3] == 3)
        assert(params[4] == 1)
        assert(params[7] == xi.item.SMOLDERING_LAMP)
        assert(params[8] == xi.item.GLOWING_LAMP)
    end)

    it('preserves the captured values from reservation update through Siegrune event 3', function()
        local player = makeEligiblePlayer(xi.zone.HAZHALM_TESTING_GROUNDS, true)
        player:addItem(xi.item.SMOLDERING_LAMP)

        player.packets:clear()
        player.actions:tradeNpc(17097342, { xi.item.SMOLDERING_LAMP },
            { eventId = 2, updates = { 3 }, finishOption = 67 })

        local updateParams = packetParams(player, 0x05C, 4)
        assert(updateParams[1] == 0)
        assert(updateParams[2] == 10)
        assert(updateParams[3] == 3)
        assert(updateParams[4] == 1)
        assert(updateParams[7] == xi.item.SMOLDERING_LAMP)
        assert(updateParams[8] == xi.item.GLOWING_LAMP)
        player.assert:hasItem(xi.item.GLOWING_LAMP)

        player.packets:clear()
        player.actions:tradeNpc(17097342, { xi.item.GLOWING_LAMP }, { eventId = 3, finishOption = 0 })

        local params = eventParams(player)
        assert(params[1] == 32) -- 0x1D + Siegrune chamber 3.
        assert(params[2] == 10)
        assert(params[3] == 3)
        assert(params[4] == 1)
        assert(params[7] == xi.item.SMOLDERING_LAMP)
        assert(params[8] == xi.item.GLOWING_LAMP)
    end)

    it('keeps Kilusha synchronized with the shared Rhapsody re-entry rule', function()
        local player = makeEligiblePlayer(xi.zone.NASHMAU, true)
        player:setCharVar('EinherjarIntro', 0)
        player.packets:clear()
        player.entities:gotoAndTrigger('Kilusha', { eventId = 24, finishOption = 0 })

        local params = eventParams(player)
        assert(params[4] == 1)
    end)
end)
