-----------------------------------
-- Area: Lebros Cavern (Wamoura Farm Raid)
--  Mob: Ranch Wamoura
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobSpawn = function(mob)
    mob:setLocalVar('objectiveCredited', 0)
end

entity.onMobDeath = function(mob, player, optParams)
    -- Eclosion children substitute for their Campa parent; they do not add a
    -- new objective.  Death-only credit prevents instance cleanup from winning.
    if mob:getLocalVar('objectiveCredited') ~= 0 then
        return
    end

    local instance = mob:getInstance()
    if not instance then
        return
    end

    mob:setLocalVar('objectiveCredited', 1)
    instance:setProgress(instance:getProgress() + 1)
end

return entity
