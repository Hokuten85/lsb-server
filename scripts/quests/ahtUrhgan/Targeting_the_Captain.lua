-- Evidence: docs/retail-evidence/toau.md#targeting-the-captain
-----------------------------------
-- Targeting the Captain
-- !addquest 6 103
-- Halshaob : !pos 28.537 -6.000 -85.250 53
-- Cutter   : !pos -462 -2 -394 54
-----------------------------------

local quest = Quest:new(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.TARGETING_THE_CAPTAIN)

-- BG Wiki permanent revision 705855 and FFXIclopedia agree that this is shared
-- with the Ashu Talif trilogy and lasts one Earth day.  The other two quests are
-- not implemented yet, so use one deliberately shared character variable now.
local sharedLockoutVar = 'AshuTalifDailyLockout'

local function prerequisiteMet(player)
    return player:hasCompletedQuest(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.ROYAL_PAINTER_ESCORT)
end

local function lockoutExpired(player)
    return player:getCharVar(sharedLockoutVar) <= GetSystemTime()
end

local function offerEvent()
    -- Packet-observed Halshaob menu tuple.  Full-log SHA-256:
    -- 980b6b8b096c989289d81dfdb77366d417f1d6a7b5ec36fa21fbe0e55913c889
    return quest:progressEvent(301, 4080, 0, 2964, 0, 0, 11156455, 4095, 0)
end

local function tradeEvent(player, npc, trade)
    if
        prerequisiteMet(player) and
        lockoutExpired(player) and
        npcUtil.tradeHasExactly(trade, xi.item.IMPERIAL_MYTHRIL_PIECE)
    then
        player:setLocalVar('targetingCaptainTradePending', 1)

        -- Retail 0x034 tuple from Halshaob.  Event 302 identifies the traded
        -- item (2186) and quest (103); its captured completion option is zero.
        return quest:progressEvent(302, 2186, 1, 103, 0, 15496659, 221683, 4095, 0)
    end
end

local function finishTrade(player, csid, option)
    if
        csid == 302 and
        option == 0 and
        player:getLocalVar('targetingCaptainTradePending') == 1
    then
        player:setLocalVar('targetingCaptainTradePending', 0)

        if player:hasCompletedQuest(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.TARGETING_THE_CAPTAIN) then
            player:delQuest(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.TARGETING_THE_CAPTAIN)
        end

        quest:begin(player)
        player:confirmTrade()
    end
end

quest.sections =
{
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_AVAILABLE and prerequisiteMet(player)
        end,

        [xi.zone.NASHMAU] =
        {
            ['Halshaob'] =
            {
                onTrigger = function(player, npc)
                    if lockoutExpired(player) then
                        return offerEvent()
                    end
                end,

                onTrade = tradeEvent,
            },

            onEventFinish =
            {
                [302] = finishTrade,
            },
        },
    },

    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED
        end,

        [xi.zone.NASHMAU] =
        {
            ['Halshaob'] =
            {
                onTrigger = function(player, npc)
                    return quest:event(302, 2186, 1, 103, 0, 15496659, 221683, 4095, 0)
                end,
            },
        },
    },

    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_COMPLETED and prerequisiteMet(player)
        end,

        [xi.zone.NASHMAU] =
        {
            ['Halshaob'] =
            {
                onTrigger = function(player, npc)
                    if lockoutExpired(player) then
                        return offerEvent()
                    end

                    return quest:event(302, 2186, 1, 103, 0, 15496659, 221683, 4095, 0)
                end,

                onTrade = tradeEvent,
            },

            onEventFinish =
            {
                [302] = finishTrade,
            },
        },
    },
}

return quest
