-----------------------------------
-- Area: Everbloom Hollow
-- NPC: qm17
-- Dungeons and Dancers green detonator
-----------------------------------
local dungeons = require('scripts/zones/Everbloom_Hollow/dungeons_and_dancers')
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    dungeons.onDetonatorTrigger(player, npc)
end

entity.onEventFinish = function(player, csid, option, npc)
    dungeons.onDetonatorEventFinish(player, csid, option, npc)
end

return entity
