-----------------------------------
-- Area: Mamool Ja Training Grounds
-- NPC: Supplies Crate (Breaking Morale)
-----------------------------------
local breakingMorale = require('scripts/zones/Mamool_Ja_Training_Grounds/globals/breaking_morale')
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    -- PacketViewer outgoing 0x01A followed directly by TEMPITEMS 0x020 and
    -- message 0x02A proves this is an immediate interaction, not a cutscene.
    breakingMorale.acquireSupply(player, npc)
end

return entity
