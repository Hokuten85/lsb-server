-----------------------------------
-- Area: Ilrusi Atoll
--  NPC: Rune of Release
-- !pos 412 -9 54 55
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    local instance = npc:getInstance()

    if instance and instance:completed() then
        if instance:getID() == xi.assault.instance.SAVING_PRIVATE_RYAAF then
            -- Exact packet EventView tuple from complete Saving Private Ryaaf run;
            -- artifact SHA-256 0d2ee8444efd6448c1d81dc01204d056a2fb3ce262ccdc961682e8737f64ece4.
            player:startEvent(100, 3, 7, 2964, 0, 0, 0, 0, 0)
        else
            player:startEvent(100, 3)
        end
    end
end

entity.onEventFinish = function(player, csid, option, npc)
    xi.assault.instanceOnEventFinish(player, csid, xi.zone.CAEDARVA_MIRE)
    xi.assault.runeReleaseFinish(player, csid, option, npc)
end

return entity
