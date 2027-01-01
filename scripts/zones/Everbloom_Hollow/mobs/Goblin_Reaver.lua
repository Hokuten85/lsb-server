-----------------------------------
-- Area: Everbloom Hollow
-- Mob: Goblin Reaver
-- Dungeons and Dancers
-----------------------------------
local dungeons = require('scripts/zones/Everbloom_Hollow/dungeons_and_dancers')
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobSpawn = function(mob)
    -- NPC-logger 0x00E observations prove level 75.  Ratstails are a fixed
    -- three-item objective actor, not a TH-sensitive normal drop.
    mob:setMobLevel(75)
    mob:setMobMod(xi.mobMod.EXP_BONUS, -100)
    mob:setMobMod(xi.mobMod.NO_DROPS, 1)
end

entity.onMobDeath = function(mob, player, optParams)
    dungeons.onGoblinDeath(mob)
end

return entity
