-----------------------------------
-- Area: The Ashu Talif
--  NPC: Door: Great Cabin
-----------------------------------
local entity = {}

entity.onTrigger = function(player, npc)
    -- FFXIclopedia permanent community baseline places Kabsalah and Bubbly
    -- behind this door; no 0x034 event is present in either retail run.
    npc:openDoor()
end

return entity
