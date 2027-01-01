-----------------------------------
-- Area: The Ashu Talif
--  NPC: Door: Cargo Hold
-----------------------------------
local entity = {}

entity.onTrigger = function(player, npc)
    -- The captured run traverses the ship without a door event.  Door actors use
    -- their normal client animation rather than a cutscene transaction.
    npc:openDoor()
end

return entity
