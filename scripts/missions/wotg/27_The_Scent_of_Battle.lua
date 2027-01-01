-- Evidence: docs/retail-evidence/wotg.md#mission-progression-and-encounters
-----------------------------------
-- The Scent of Battle
-- Wings of the Goddess Mission 27
-----------------------------------
-- !addmission 5 26
-- Bulwark Gate : !pos -447.174 -1.831 342.417 98
-----------------------------------

local mission = Mission:new(xi.mission.log_id.WOTG, xi.mission.id.wotg.THE_SCENT_OF_BATTLE)

mission.reward =
{
    nextMission = { xi.mission.log_id.WOTG, xi.mission.id.wotg.ANOTHER_WORLD },
}

mission.sections =
{
    {
        check = function(player, currentMission, missionStatus, vars)
            return currentMission == mission.missionId and
                mission:getVar(player, 'Status') == 1
        end,

        [xi.zone.SOUTHERN_SAN_DORIA_S] =
        {
            onZoneIn = function(player, prevZone)
                return 155
            end,

            onEventUpdate =
            {
                [155] = function(player, csid, option, npc)
                    if option == 1 then
                        -- Retail packet SHA-256
                        -- 2ddfe1d00ba5e492edc85e78c4bfed7fc3f2812b4519713d8d9f3a54f75728ed,
                        -- canonical observations 1605-1609: exact event-155 update tuple.
                        player:updateEvent(player:getCampaignAllegiance(), 0, 2963, 83, 0, 74430215, 12, 0)
                    end
                end,
            },

            onEventFinish =
            {
                [155] = function(player, csid, option, npc)
                    if
                        option == 1 and
                        mission:getVar(player, 'Status') == 1 and
                        player:syncMission(
                            mission.areaId,
                            mission.missionId,
                            xi.mission.id.wotg.FATE_IN_HAZE)
                    then
                        -- Same source, canonical observations 2099-2106: the
                        -- finished event resends current mission 27 followed by
                        -- completed bit 26, without another state transition.
                        mission:cleanup(player)
                    end
                end,
            },
        },
    },

    {
        check = function(player, currentMission, missionStatus, vars)
            return currentMission == mission.missionId and
                mission:getVar(player, 'Status') == 0
        end,

        [xi.zone.SAUROMUGUE_CHAMPAIGN_S] =
        {
            -- Retail packet SHA 2ddfe1d00ba5e492edc85e78c4bfed7fc3f2812b4519713d8d9f3a54f75728ed,
            -- canonical observations 8595-8597: event 9 uses this exact tuple, then emits
            -- current mission 27 and completed bit 26. Finish is 284 seconds later and is a no-op.
            ['Bulwark_Gate'] = mission:progressEvent(9, 98, 23, 2963, 0, 0, 0, 0, 0):afterStart(function(player)
                player:advanceMission(
                    mission.areaId,
                    mission.missionId,
                    xi.mission.id.wotg.ANOTHER_WORLD)
            end),
        },
    },
}

return mission
