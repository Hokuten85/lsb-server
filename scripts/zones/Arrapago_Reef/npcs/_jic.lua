-----------------------------------
-- Area: Arrapago Reef
-- Door: Runic Seal
-- !pos 36 -10 620 54
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    -- Lamia No.13 captures enter through this seal with zone-54 event 222.  Route
    -- through the Assault registry so active instance 5501 can supply that packet-
    -- bound entry event; the legacy lookup has no Ilrusi Assault registrations.
    xi.assault.onRunicTrigger(player, npc, xi.zone.ILRUSI_ATOLL)
end

entity.onEventUpdate = function(player, csid, option, npc)
    xi.assault.onAssaultUpdate(player, csid, option, npc)
end

entity.onEventFinish = function(player, csid, option, npc)
    xi.assault.onEventFinish(player, csid, option, npc)
end

return entity
