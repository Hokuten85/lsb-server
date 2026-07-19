-----------------------------------
-- Area: Arrapago Remnants
--   NM: Armored Chariot
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobDeath = function(mob, player, optParams)
    if player then
        player:addTitle(xi.title.SUN_CHARIOTEER)
    end

    -- Packet evidence artifact SHA256:
    -- 605D7D5CD603C6B5FA660A8F881F4125FF302243019553380625762BDD303963
    -- Retail records Armored Chariot's defeat before the final event-211
    -- telepad is accepted.  Completing here gates that exit while retaining
    -- the established Salvage behavior used by the other remnants bosses.
    if optParams.isKiller or optParams.noKiller then
        mob:getInstance():complete()
    end
end

return entity
