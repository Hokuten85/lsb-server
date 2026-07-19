-----------------------------------
-- Area: Apollyon
--  NPC: Sentinel_Column
-- !pos 643 0 -609 38
-----------------------------------
---@type TNpcEntity
local entity = {}

local function getBattlefieldState()
    return
        GetServerVariable('[SW_APOLLYON]Time'),      -- SW Apollyon
        GetServerVariable('[NW_APOLLYON]Time'),      -- NW Apollyon
        GetServerVariable('[SE_APOLLYON]Time'),      -- SE Apollyon
        GetServerVariable('[NE_APOLLYON]Time'),      -- NE Apollyon
        GetServerVariable('[CENTRAL_APOLLYON]Time'), -- Central Apollyon
        GetServerVariable('[CS_Apollyon]Time')       -- CS Apollyon
end

local function startEntryEvent(player, entryMask)
    -- packet-observed: legacy_limbus/README.md "Pinned evidence index"; event 221
    -- begins with the entry mask followed by all six Apollyon occupancy values.
    player:startEvent(221, entryMask, getBattlefieldState())
end

entity.onTrade = function(player, npc, trade)
    if not xi.limbus.isEnabled() then
        return
    end

    if npcUtil.tradeHas(trade, xi.item.METAL_CHIP) then
        startEntryEvent(player, 65)
    elseif npcUtil.tradeHas(trade, { xi.item.SMALT_CHIP, xi.item.SMOKY_CHIP, xi.item.CHARCOAL_CHIP, xi.item.MAGENTA_CHIP }) then
        startEntryEvent(player, 33)
    end
end

entity.onTrigger = function(player, npc)
    if not xi.limbus.isEnabled() then
        return
    end

    startEntryEvent(player, 31)
end

entity.onEventUpdate = function(player, csid, option, npc)
    if not xi.limbus.isEnabled() then
        return
    end

    -- packet-observed: legacy_limbus/README.md "Pinned evidence index"; the first
    -- event-update work word is the Apollyon zone ID, not the inherited zero.
    player:updateEvent(
        player:getZoneID(),
        getBattlefieldState()
    )
end

return entity
