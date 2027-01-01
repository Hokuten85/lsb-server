-----------------------------------
-- Area: Mamool Ja Training Grounds
-- NPC: Quhaaja (Breaking Morale)
-----------------------------------
local ID             = zones[xi.zone.MAMOOL_JA_TRAINING_GROUNDS]
local breakingMorale = require('scripts/zones/Mamool_Ja_Training_Grounds/globals/breaking_morale')
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    local instance = player:getInstance()
    if
        not instance or
        instance:getZone():getID() ~= xi.zone.MAMOOL_JA_TRAINING_GROUNDS or
        instance:getName() ~= 'breaking_morale'
    then
        return
    end

    if player:getLocalVar(breakingMorale.carriedVar) ~= 0 then
        player:startEvent(105)
    elseif instance:getLocalVar(breakingMorale.deliveredVar) > 0 then
        player:startEvent(106)
    else
        player:messageText(npc, ID.text.QUHAAJA_INTRO, true)
    end
end

entity.onEventFinish = function(player, csid, option, npc)
    local instance = player:getInstance()
    if
        not instance or
        instance:getZone():getID() ~= xi.zone.MAMOOL_JA_TRAINING_GROUNDS or
        instance:getName() ~= 'breaking_morale'
    then
        return
    end

    if csid == 105 and option == 0 then
        local delivered = breakingMorale.deliverSupplies(player)
        if delivered > 0 then
            player:messageText(npc, ID.text.QUHAAJA_TAKES_SUPPLIES, true)
        end
    elseif csid == 106 and option == 1 then
        local total = instance:getLocalVar(breakingMorale.deliveredVar)
        if total > 0 and not instance:completed() then
            -- The capture proves option 1, summary message 7542 with parameter
            -- 2, and completion after two deliveries.  BG Wiki establishes one
            -- package as the minimum, so any positive total can complete.
            player:messageSpecial(ID.text.SUPPLY_PACKAGES_SEIZED, total)
            instance:complete()
        end
    end
end

return entity
