-- Evidence: docs/retail-evidence/wotg.md#walk-of-echoes-epilogue
-----------------------------------
-- Champion of the Dawn
-----------------------------------
-- !addquest 7 73
-- Walk of Echoes       : !pos -420.000 11.350 -120.650 182
-- East Ronfaure [S]    : !pos 221.857 -49.213 176.240 81
-- Jugner Forest [S]    : !pos 46.333 0.109 309.025 82
-- Beaucedine Glacier [S]: !pos -69.917 -39.928 -192.761 136
-----------------------------------
-- Packet proof: WOTG Epilogue Quest 1 - Champion of the Dawn/full.log
-- SHA-256 0442113ab947fcf6cd36de78bb20dc441e64a17f87157d2ef78c897fc3fbc5fa.
-- It proves the event-15 finish, events 16-18 thereafter, the three KI IDs/field
-- actors, battlefield 388, victory event 32001, and exit option 2 granting item 28567.
--
-- Baseline only (not packet proof): quests-wotg.yml SHA-256
-- 300f507d09081f2de67ac0e3c34a016605a35a640957c14d0fabe750ccc40e7e and
-- https://www.bg-wiki.com/index.php?title=Champion_of_the_Dawn&oldid=759846.
-- These identify A Token of Troth as the prerequisite and Light of Dawn as the title.
-- Alternative reward option mappings and retail failure consumption are deliberately
-- left as evidence leads.
-----------------------------------

local quest = Quest:new(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.CHAMPION_OF_THE_DAWN)

quest.reward =
{
    item  = xi.item.NESANICA_RING,
    title = xi.title.LIGHT_OF_DAWN,
}

local dawnKeyItems =
{
    xi.keyItem.BREATH_OF_DAWN1,
    xi.keyItem.BREATH_OF_DAWN2,
    xi.keyItem.BREATH_OF_DAWN3,
}

local function hasAllBreaths(player)
    for _, keyItem in ipairs(dawnKeyItems) do
        if not player:hasKeyItem(keyItem) then
            return false
        end
    end

    return true
end

local function obtainBreath(player, keyItem)
    if not player:hasKeyItem(keyItem) then
        npcUtil.giveKeyItem(player, keyItem)
    end
end

quest.sections =
{
    {
        check = function(player, status)
            return status == xi.questStatus.QUEST_AVAILABLE and
                player:hasCompletedMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.A_TOKEN_OF_TROTH)
        end,

        [xi.zone.WALK_OF_ECHOES] =
        {
            onZoneIn = function(player, prevZone)
                -- The capture starts after event 15 has begun.  Starting it on zone entry is
                -- a provisional quest-flow seam; only its finish is direct packet evidence.
                return 15
            end,

            onEventFinish =
            {
                [15] = function(player, csid, option, npc)
                    quest:begin(player)
                end,
            },
        },
    },

    {
        check = function(player, status)
            return status == xi.questStatus.QUEST_ACCEPTED
        end,

        [xi.zone.EAST_RONFAURE_S] =
        {
            ['blank_cait'] =
            {
                onTrigger = function(player, npc)
                    obtainBreath(player, xi.keyItem.BREATH_OF_DAWN1)
                end,
            },
        },

        [xi.zone.JUGNER_FOREST_S] =
        {
            ['blank_fork'] =
            {
                onTrigger = function(player, npc)
                    obtainBreath(player, xi.keyItem.BREATH_OF_DAWN2)
                end,
            },
        },

        [xi.zone.BEAUCEDINE_GLACIER_S] =
        {
            ['blank_fork'] =
            {
                onTrigger = function(player, npc)
                    obtainBreath(player, xi.keyItem.BREATH_OF_DAWN3)
                end,
            },
        },

        [xi.zone.WALK_OF_ECHOES] =
        {
            ['_520'] =
            {
                onTrigger = function(player, npc)
                    local progress = quest:getVar(player, 'Prog')

                    if progress == 0 and hasAllBreaths(player) then
                        return quest:progressEvent(16, 182, 23, 2963, 3000, 441452928, 442499584, -1868557056, 0)
                    elseif progress == 1 then
                        return quest:progressEvent(17, 182, 23, 2963, 3, 441452928, 442499584, -1868557056, 0)
                    elseif progress == 3 then
                        return quest:progressEvent(18)
                    end
                end,
            },

            onZoneIn = function(player, prevZone)
                if quest:getVar(player, 'Prog') == 3 then
                    return 18
                end
            end,

            onEventUpdate =
            {
                [18] = function(player, csid, option, npc)
                    if option == 12 then
                        player:updateEvent(0, 23, 2963, 388, 182, 2, 0, 0)
                    elseif option == 10 then
                        -- All three IDs occur in this packet-proven menu.  Only option 2's
                        -- mapping to Nesanica Ring is proven and completed below.
                        player:updateEvent(28454, 28567, 28382, 388, 182, 2, 0, 48)
                    end
                end,
            },

            onEventFinish =
            {
                [16] = function(player, csid, option, npc)
                    quest:setVar(player, 'Prog', 1)
                end,

                [17] = function(player, csid, option, npc)
                    quest:setVar(player, 'Prog', 2)
                end,

                [18] = function(player, csid, option, npc)
                    -- The capture proves option 2 -> item 28567.  Options 1 and 3 are
                    -- intentionally non-mutating until their mappings are packet-proven.
                    if option == 2 and quest:complete(player) then
                        for _, keyItem in ipairs(dawnKeyItems) do
                            player:delKeyItem(keyItem)
                        end
                    end
                end,
            },
        },
    },
}

return quest
