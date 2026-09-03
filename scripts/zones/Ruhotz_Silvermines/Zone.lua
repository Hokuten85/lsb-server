-----------------------------------
-- Zone: Ruhotz_Silvermines
-----------------------------------
---@type TZone
local zoneObject = {}

zoneObject.onInitialize = function(zone)
end

zoneObject.onInstanceZoneIn = function(player, instance)
    if player:getInstance() == nil then
        player:setPos(0, 0, 0, 0, 90)
        return
    end

    local pos = player:getPos()
    if pos.x == 0 and pos.y == 0 and pos.z == 0 then
        local entrypos = instance:getEntryPos()
        player:setPos(entrypos.x, entrypos.y, entrypos.z, entrypos.rot)
    end
end

zoneObject.onTriggerAreaEnter = function(player, triggerArea)
end

zoneObject.onEventUpdate = function(player, csid, option, npc)
end

zoneObject.onEventFinish = function(player, csid, option, npc)
    if csid == 10000 then
        if player:getLocalVar('fireInTheHoleExit') > 0 then
            -- Fire in the Hole's exact zone-88 exit is decoded from retail 0x00A
            -- in audit artifact fd3fa91c86b5d1a25051a0dd8a53ab8d8c80a4095bef0ef24428d59ebe7da17f;
            -- marker 1 handles a detached/rejected instance and marker 2 makes the
            -- instance-owned callback idempotent if zone fallback also executes.
            player:setLocalVar('fireInTheHoleExit', 0)
            player:setPos(-440.756, 39.899, 279.779, 47, xi.zone.NORTH_GUSTABERG_S)
        else
            player:setPos(-385.602, 21.970, 456.359, 0, 90)
        end
    end
end

zoneObject.onInstanceLoadFailed = function()
    -- NOTE: This instance has several connection points, and once
    -- utilized should send the the appropriate area on load fail.
end

return zoneObject
