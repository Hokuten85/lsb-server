-----------------------------------
-- Area: Everbloom Hollow
-- NPC: qm1
-- Dungeons and Dancers ground drop
-----------------------------------
local dungeons = require('scripts/zones/Everbloom_Hollow/dungeons_and_dancers')
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    dungeons.onDropTrigger(player, npc)
end

entity.onEventFinish = function(player, csid, option, npc)
    dungeons.onDropEventFinish(player, csid, option, npc)
end

return entity
