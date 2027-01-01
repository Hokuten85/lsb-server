-- Evidence: docs/retail-evidence/wotg.md#mission-progression-and-encounters
-----------------------------------
-- A Hawk in Repose
-- Wings of the Goddess Mission 29
-----------------------------------
-- !addmission 5 28
-- Weathered Gravestone : !pos 149.728 -5.109 -395.121 105
-----------------------------------

local mission = Mission:new(xi.mission.log_id.WOTG, xi.mission.id.wotg.A_HAWK_IN_REPOSE)

-- TODO(retail): Repeat event 503 with a different character/race/allegiance to determine which
-- unusual work values are dynamic before generalizing beyond the one exact captured tuple.
mission.reward =
{
    nextMission = { xi.mission.log_id.WOTG, xi.mission.id.wotg.THE_BATTLE_OF_XARCABARD },
}

mission.sections =
{
    {
        check = function(player, currentMission, missionStatus, vars)
            return currentMission == mission.missionId
        end,

        [xi.zone.BATALLIA_DOWNS] =
        {
            ['Weathered_Gravestone'] =
            {
                onTrade = function(player, npc, trade)
                    if
                        npcUtil.tradeMatches(trade, { { xi.item.LILAC, 1 } }) and
                        mission:getVar(player, 'Status') == 1
                    then
                        -- Retail packet SHA 556c2c469e77396b73ca82187f0e7ce3251539cd4fdc367f004b382e71a61ead,
                        -- observation 304. These unusual values are exact for the captured run;
                        -- another character capture remains a lead for any dynamic fields.
                        return mission:progressEvent(503, 0, 23, 357819, 8398, -184493, 776, 181221, 0)
                    end
                end,

                onTrigger = function(player, npc)
                    if mission:getVar(player, 'Status') == 0 then
                        -- The same retail source, observation 40, supplies this all-zero tail.
                        return mission:progressEvent(502, 105, 0, 0, 0, 0, 0, 0, 0)
                    end
                end,
            },

            onEventFinish =
            {
                [502] = function(player, csid, option, npc)
                    if option == 0 then
                        mission:setVar(player, 'Status', 1)
                    end
                end,

                [503] = function(player, csid, option, npc)
                    if option == 0 then
                        player:tradeComplete()

                        -- Retail observations 1276-1277 emit only current mission 29 then
                        -- completed bit 28; mission:complete() would add a synthetic current-zero.
                        if player:advanceMission(
                            mission.areaId,
                            mission.missionId,
                            xi.mission.id.wotg.THE_BATTLE_OF_XARCABARD)
                        then
                            player:setMissionStatus(mission.areaId, 0)
                            mission:cleanup(player)
                        end
                    end
                end,
            },
        },
    },
}

return mission
