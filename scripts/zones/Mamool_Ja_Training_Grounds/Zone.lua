-- Evidence: docs/retail-evidence/assault.md#breaking-morale
-----------------------------------
-- Zone: Mamool_Ja_Training_Grounds
-----------------------------------
---@type TZone
local zoneObject = {}

zoneObject.onInitialize = function(zone)
end

zoneObject.onInstanceZoneIn = function(player, instance)
    if player:getInstance() == nil then
        player:setPos(0, 0, 0, 0, xi.zone.BHAFLAU_THICKETS)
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
    local instance = player:getInstance()
    if not instance then
        return
    end

    if csid == 102 then
        local chars = instance:getChars()
        for _, entity in pairs(chars) do
            entity:setPos(0, 0, 0, 0, xi.zone.BHAFLAU_THICKETS)
        end
    elseif csid == 104 and instance:getName() == 'breaking_morale' then
        -- Targetless events fall back here because the named Assault is outside zones/*/instances.
        local script = GetCachedInstanceScript(xi.zone.MAMOOL_JA_TRAINING_GROUNDS, instance:getName())
        if script and script.onEventFinish then
            script.onEventFinish(player, csid, option, npc)
        end
    end
end

zoneObject.onInstanceLoadFailed = function()
    return xi.zone.BHAFLAU_THICKETS
end

return zoneObject
