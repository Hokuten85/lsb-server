-- Evidence: docs/retail-evidence/wotg.md#walk-of-echoes-epilogue
-----------------------------------
-- A Forbidden Reunion
-----------------------------------
-- !addquest 7 75
-- Walk of Echoes: !pos -700.000 -20.250 -303.399 182
-----------------------------------
-- Retail packet/action/NPC evidence:
-- full.log SHA-256 b1e5c840fe3320df78a32431bfba07e9102b02a8353b2fe87f912155371824d4
-- NPC DB SHA-256 2a0bdd9b50670ab57a0f973c6f3b2efc0f0e5c7a60435d3b1e31fa256485508c
--
-- The capture proves start event 123, door event 124, Butterfly-shaped key 2596,
-- battlefield victory followed by event 127, Atomos unlock, Cipher: Lilisette,
-- and the current quest flow through completion.
--
-- Community baseline (not packet proof):
-- https://www.bg-wiki.com/index.php?title=A_Forbidden_Reunion&oldid=748994
-- It supplies Champion of the Dawn completion and a Trust permit as prerequisites,
-- the retry-key behavior, and title Heir of Eternity.
--
-- The 2021 capture predates an entity-ID shift at the Ornate Door.  July 2026
-- installed-client zone-182 extraction SHA-256
-- b2e60733f6a4d3c89c082b310e4dc382b785b08b59de8af6a3da34c8ca24e985
-- proves that current content must bind by current names (_521/Regal_Pawprints),
-- not the historical packet actor IDs.
-----------------------------------

local walkOfEchoesID = zones[xi.zone.WALK_OF_ECHOES]
-----------------------------------

local quest = Quest:new(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.A_FORBIDDEN_REUNION)

quest.reward =
{
    item  = xi.item.CIPHER_OF_LILISETTES_ALTER_EGO,
    title = xi.title.HEIR_OF_ETERNITY,
}

quest.sections =
{
    {
        check = function(player, status)
            return status == xi.questStatus.QUEST_AVAILABLE and
                player:hasCompletedQuest(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.CHAMPION_OF_THE_DAWN) and
                xi.trust.hasPermit(player)
        end,

        [xi.zone.WALK_OF_ECHOES] =
        {
            onZoneIn = function(player, prevZone)
                return 123
            end,

            onEventFinish =
            {
                [123] = function(player, csid, option, npc)
                    quest:begin(player)
                end,
            },
        },
    },

    {
        check = function(player, status)
            return status == xi.questStatus.QUEST_ACCEPTED
        end,

        [xi.zone.WALK_OF_ECHOES] =
        {
            ['_521'] =
            {
                onTrigger = function(player, npc)
                    if quest:getVar(player, 'Prog') == 0 then
                        -- Exact event 124 parameters from the retail capture.
                        return quest:progressEvent(124, 182, 0, 1756, 388, 182, 2, 0, 0)
                    end
                end,
            },

            ['Regal_Pawprints'] =
            {
                onTrigger = function(player, npc)
                    if
                        quest:getVar(player, 'Prog') == 1 and
                        not player:hasKeyItem(xi.keyItem.BUTTERFLY_SHAPED_KEY)
                    then
                        -- Retry availability is permanent-revision community baseline;
                        -- the only capture is a successful first attempt.
                        npcUtil.giveKeyItem(player, xi.keyItem.BUTTERFLY_SHAPED_KEY)
                    end
                end,
            },

            onZoneIn = function(player, prevZone)
                if quest:getVar(player, 'Prog') == 2 then
                    return 127
                end
            end,

            onEventUpdate =
            {
                [127] = function(player, csid, option, npc)
                    if option == 0 then
                        -- Exact mid-cutscene update observed before event 127 finishes.
                        player:updateEvent(182, 23, 2963, 0, 182, 3, 0, 0)
                    end
                end,
            },

            onEventFinish =
            {
                [124] = function(player, csid, option, npc)
                    if npcUtil.giveKeyItem(player, xi.keyItem.BUTTERFLY_SHAPED_KEY) then
                        quest:setVar(player, 'Prog', 1)
                    end
                end,

                [127] = function(player, csid, option, npc)
                    if quest:complete(player) and not player:hasSpell(xi.magic.spell.ATOMOS) then
                        player:addSpell(xi.magic.spell.ATOMOS, { silentLog = true })
                        player:messageSpecial(walkOfEchoesID.text.ATOMOS_UNLOCKED)
                    end
                end,
            },
        },
    },
}

return quest
