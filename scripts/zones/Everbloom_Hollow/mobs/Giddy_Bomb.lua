-----------------------------------
-- Area: Everbloom Hollow
-- Mob: Giddy Bomb
-- Dungeons and Dancers
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobSpawn = function(mob)
    -- NPC-logger 0x00E observations prove level 75.  The capture observed only
    -- normal melee; BG Wiki oldid 732849 calls the bombs weak and uneventful.
    mob:setMobLevel(75)
    mob:setMobMod(xi.mobMod.EXP_BONUS, -100)
    mob:setMobMod(xi.mobMod.NO_DROPS, 1)
end

return entity
