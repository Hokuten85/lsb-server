-----------------------------------
-- Area: Arrapago Remnants
--  NPC: Armoury Crate (Arrapago)
-----------------------------------
local ID = zones[xi.zone.ARRAPAGO_REMNANTS]
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    -- Packet evidence artifact SHA256:
    -- 0B8F4BE2A13E5A5CA64803CE6091480AE76D0793EE3F3766C9EB795279CB960B
    -- Entity 17080598 is the direct cell crate.  The reusable 17080586-95
    -- entities instead open event 2 and retain their shared per-instance slots.
    if npc:getID() == ID.npc.INITIAL_ARMOURY_CRATE then
        xi.salvage.onTriggerCrate(player, npc)
    else
        xi.salvage.tempBoxTrigger(player, npc)
    end
end

entity.onEventFinish = function(player, csid, option, npc)
    if npc:getID() ~= ID.npc.INITIAL_ARMOURY_CRATE then
        xi.salvage.tempBoxFinish(player, csid, option, npc)
    end
end

return entity
