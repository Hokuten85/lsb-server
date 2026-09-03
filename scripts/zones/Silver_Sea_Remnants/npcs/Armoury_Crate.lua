-----------------------------------
-- Area: Silver Sea Remnants
--  NPC: Armoury Crate
-----------------------------------
local ID = zones[xi.zone.SILVER_SEA_REMNANTS]
-----------------------------------

---@type TNpcEntity
local entity = {}

local function isObservedTempCrate(npcID)
    for _, crateID in ipairs(ID.npc.PACKET_OBSERVED_EVENT2_CRATES) do
        if npcID == crateID then
            return true
        end
    end

    return false
end

entity.onTrigger = function(player, npc)
    -- Packet artifact SHA256:
    -- FC2C96E47728E5A32221C262953B41BCBD733D709DD9485373881B37AD7AA27C
    -- Companion caplog SHA256:
    -- A3520F4B4788FF1C15EDD75EB7695A575AAEB43B4B3CE47185A7647477913862
    -- The central C1 actor deposits ten cells directly into the treasure pool;
    -- the nine separately observed actors open event 2 temporary-item menus.
    if npc:getID() == ID.npc.PACKET_OBSERVED_C1_CRATE then
        xi.salvage.onTriggerCrate(player, npc)
    elseif isObservedTempCrate(npc:getID()) then
        -- TODO: Determine the packet/video-backed mob, floor, and route predicates that expose captured event-2 crates.
        -- The packet stream proves these actors were visible and usable, but not the lifecycle
        -- that exposed them; require a replay-aware 0x00E/status timeline or marked video.
        xi.salvage.tempBoxTrigger(player, npc)
    end
end

entity.onEventFinish = function(player, csid, option, npc)
    if isObservedTempCrate(npc:getID()) then
        xi.salvage.tempBoxFinish(player, csid, option, npc)
    end
end

return entity
