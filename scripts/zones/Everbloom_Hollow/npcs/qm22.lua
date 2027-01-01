-----------------------------------
-- Area: Everbloom Hollow
-- NPC: qm22
-- Dungeons and Dancers direct wall
-----------------------------------
local dungeons = require('scripts/zones/Everbloom_Hollow/dungeons_and_dancers')
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    dungeons.onDirectWallTrigger(player, npc)
end

entity.onEventFinish = function(player, csid, option, npc)
    dungeons.onDirectWallEventFinish(player, csid, option, npc)
end

return entity
