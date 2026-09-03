-----------------------------------
-- Area: Lebros Cavern (Troll Fugitives)
--  Mob: Broken Troll Soldier
-----------------------------------
mixins = { require('scripts/mixins/job_special') }
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobSpawn = function(mob)
    mob:setLocalVar('objectiveCredited', 0)

    -- Retail 0x00E reports five-point-spaced wounded bands across the captured
    -- run (29, 35, 39, 44 ... 74 after integer HP flooring).  BG Wiki supplies
    -- the 25-75% endpoints.  Equal bucket probability is provisional pending
    -- aggregation of more runs; importantly, HP is assigned once and is not
    -- healed/reset by disengaging and engaging again.
    local woundedHPP = math.randomInt(5, 15) * 5
    mob:setHP(math.max(1, math.floor(mob:getMaxHP() * woundedHPP / 100)))
end

entity.onMobDeath = function(mob, player, optParams)
    -- Cleanup despawns are not objective kills, and duplicate callbacks must
    -- not advance the 15-target completion counter twice.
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
