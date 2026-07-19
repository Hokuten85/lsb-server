-----------------------------------
-- Area: The Ashu Talif
--  NPC: Gate: Lifeboat
-----------------------------------
local entity = {}

entity.onTrigger = function(player, npc)
    -- Historical actor 17023059 shifted to current actor 17023066 in the DAT.
    -- Retail event 3 tuple and option contract are exact packet observations.
    -- Raw-zone SHA-256:
    -- 25feda775a30ef3260543f73e103c67bd358daaa2d09b1bf712a208938e5fbd4
    player:startEvent(3, 1, 23, 2964, 0, 0, 0, 0, 0)
end

entity.onEventFinish = function(player, csid, option, npc)
    if
        csid == 3 and
        option == 1 and
        player:getLocalVar('targetingCaptainGateExit') == 0
    then
        -- One capture contains a byte-identical retransmission of the option-0
        -- packet.  A local one-shot guard also makes an option-1 retransmission
        -- harmless while event 102 performs the existing zone-54 return.
        player:setLocalVar('targetingCaptainGateExit', 1)
        player:startEvent(102)
    end
end

return entity
