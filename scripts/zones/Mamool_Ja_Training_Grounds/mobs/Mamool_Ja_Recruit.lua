-----------------------------------
-- Area: Mamool Ja Training Grounds
-- Mob: Mamool Ja Recruit (Breaking Morale)
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobSpawn = function(mob)
    xi.assault.adjustMobLevel(mob)

    -- FFXIclopedia documents true-sight detection while also documenting that
    -- Breaking Morale's Illusion costume suppresses aggro.  LSB core explicitly
    -- exempts Illusion from ordinary true detection, reproducing both rules.
    mob:setTrueDetection(true)
end

return entity
