-- Packet evidence artifact SHA256:
-- 605D7D5CD603C6B5FA660A8F881F4125FF302243019553380625762BDD303963
-- This test pins the observed Armored Chariot -> event 211 -> event 1 route.
describe('Arrapago Remnants packet-backed completion route', function()
    local armoredChariot = require('scripts/zones/Arrapago_Remnants/mobs/Armored_Chariot')

    local function createRemnants()
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.BATALLIA_DOWNS_S })
        player:setLevel(99)
        player:createInstance(xi.zone.ARRAPAGO_REMNANTS, 'arrapago_remnants')
        xi.test.world:tick(xi.tick.TIME)

        local instance = player:getInstance()
        assert(instance and instance:getZone():getID() == xi.zone.ARRAPAGO_REMNANTS and instance:getName() == 'arrapago_remnants')
        xi.test.world:skipTime(5)
        assert(player:getZoneID() == xi.zone.ARRAPAGO_REMNANTS)
        player.events:expect({ eventId = 101, finishOption = 0 })

        return player, instance
    end

    local function exitTrigger()
        return
        {
            getTriggerAreaID = function()
                return 12
            end,
        }
    end

    it('keeps the final telepad dormant until Armored Chariot is defeated', function()
        local player, instance = createRemnants()
        local script           = GetCachedInstanceScript(xi.zone.ARRAPAGO_REMNANTS, 'arrapago_remnants')
        local trigger          = exitTrigger()

        script.onTriggerAreaEnter(player, trigger, instance)
        assert(player:getLocalVar('arrapagoExitPrompt') == 0)

        local boss = GetMobByID(17080585, instance)
        assert(boss)
        SpawnMob(boss:getID(), instance)
        assert(boss:isSpawned())
        boss:takeDamage(999999, player)
        assert(boss:isDead())
        -- Direct damage does not dispatch Lua onMobDeath in xi_test, so invoke
        -- the real mob callback with the normal killer outcome.
        armoredChariot.onMobDeath(boss, player, { isKiller = true, noKiller = false })

        assert(instance:completed())
        assert(player:hasTitle(xi.title.SUN_CHARIOTEER))

        script.onTriggerAreaEnter(player, trigger, instance)
        assert(player:getLocalVar('arrapagoExitPrompt') == 1)
        player.events:expect({ eventId = 211, finishOption = 1 })
        player.events:expect({ eventId = 1, finishOption = 0 })
        assert(player:isPendingZone())
    end)

    it('re-arms the completion prompt only after leaving its trigger', function()
        local player, instance = createRemnants()
        local script           = GetCachedInstanceScript(xi.zone.ARRAPAGO_REMNANTS, 'arrapago_remnants')
        local trigger          = exitTrigger()

        instance:complete()
        script.onTriggerAreaEnter(player, trigger, instance)
        assert(player:getLocalVar('arrapagoExitPrompt') == 1)
        player.events:expect({ eventId = 211, finishOption = 0 })

        script.onTriggerAreaLeave(player, trigger, instance)
        assert(player:getLocalVar('arrapagoExitPrompt') == 0)
    end)
end)
