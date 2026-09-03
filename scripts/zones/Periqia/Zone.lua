-----------------------------------
-- Zone: Periqia
-----------------------------------
---@type TZone
local zoneObject = {}

zoneObject.onInitialize = function(zone)
    -- Saving Private Ryaaf's complete packet/video run reveals each figure at
    -- 0.7-1.45 yalms.  A conservative 2-yalm spherical envelope avoids deriving
    -- false precision from client sampling cadence.  Trigger IDs map north/east/
    -- south/west/center to content room indices 1-5.
    for roomIndex, room in ipairs(
    {
        { x = -70.999,  y = -19.750, z = 587.999 },
        { x = 109.000,  y = -19.250, z = 448.999 },
        { x = -47.000,  y = -16.250, z = 295.000 },
        { x = -229.000, y = -19.316, z = 448.000 },
        { x = -72.000,  y = -19.816, z = 412.000 },
    }) do
        zone:registerSphericalTriggerArea(32 + roomIndex, room.x, room.y, room.z, 2)
    end
end

zoneObject.onInstanceZoneIn = function(player, instance)
    if player:getInstance() == nil then
        player:setPos(0, 0, 0, 0, 79)
        return
    end

    local pos = player:getPos()
    if pos.x == 0 and pos.y == 0 and pos.z == 0 then
        local entrypos = instance:getEntryPos()
        player:setPos(entrypos.x, entrypos.y, entrypos.z, entrypos.rot)
    end
end

zoneObject.onTriggerAreaEnter = function(player, triggerArea)
    local triggerId = triggerArea:getTriggerAreaID()
    if
        triggerId >= 33 and
        triggerId <= 37 and
        xi.assault.savingPrivateRyaaf and
        xi.assault.savingPrivateRyaaf.revealRoom
    then
        xi.assault.savingPrivateRyaaf.revealRoom(player, triggerId - 32)
    end
end

zoneObject.onEventUpdate = function(player, csid, option, npc)
end

zoneObject.onEventFinish = function(player, csid, option, npc)
    if csid == 102 then
        local instance = player:getInstance()
        if not instance then
            return
        end

        local chars = instance:getChars()
        for _, entity in pairs(chars) do
            entity:setPos(0, 0, 0, 0, xi.zone.CAEDARVA_MIRE)
        end
    end
end

zoneObject.onInstanceLoadFailed = function()
    return xi.zone.CAEDARVA_MIRE
end

return zoneObject
