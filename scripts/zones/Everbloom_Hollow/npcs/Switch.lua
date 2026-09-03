-----------------------------------
-- Area: Everbloom Hollow
-- NPC: Switch
-- Dungeons and Dancers fuse switches
-----------------------------------
local dungeons = require('scripts/zones/Everbloom_Hollow/dungeons_and_dancers')
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    dungeons.onSwitchTrigger(player, npc)
end

entity.onEventFinish = function(player, csid, option, npc)
    dungeons.onSwitchEventFinish(player, csid, option, npc)
end

return entity
