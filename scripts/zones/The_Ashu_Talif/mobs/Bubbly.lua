-----------------------------------
-- Area: The Ashu Talif
--   NM: Bubbly
-----------------------------------
local entity = {}

entity.onMobDeath = function(mob, player, optParams)
    local instance = mob:getInstance()
    if instance then
        instance:setLocalVar('targetCaptainBubblyDefeated', 1)
    end
end

return entity
