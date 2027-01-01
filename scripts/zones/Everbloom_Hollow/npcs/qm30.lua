-----------------------------------
-- Area: Everbloom Hollow
-- NPC: qm30
-- Dungeons and Dancers exit
-----------------------------------
local dungeons = require('scripts/zones/Everbloom_Hollow/dungeons_and_dancers')
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    dungeons.onExitTrigger(player, npc)
end

entity.onEventFinish = function(player, csid, option, npc)
    dungeons.onExitEventFinish(player, csid, option, npc)
end

return entity
