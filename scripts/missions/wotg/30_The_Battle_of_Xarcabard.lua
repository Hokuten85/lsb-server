-- Evidence: docs/retail-evidence/wotg.md#mission-progression-and-encounters
-----------------------------------
-- The Battle of Xarcabard
-- Wings of the Goddess Mission 30
-----------------------------------
-- !addmission 5 29
-- Rally Point: Red : !pos -106.071 -25.5 -52.841 137
-----------------------------------

local mission = Mission:new(xi.mission.log_id.WOTG, xi.mission.id.wotg.THE_BATTLE_OF_XARCABARD)

mission.reward =
{
    nextMission = { xi.mission.log_id.WOTG, xi.mission.id.wotg.PRELUDE_TO_A_STORM },
}

mission.sections =
{
    {
        check = function(player, currentMission, missionStatus, vars)
            return currentMission == mission.missionId
        end,

        [xi.zone.XARCABARD_S] =
        {
            ['Rally_Point_Red'] =
            {
                onTrigger = function(player, npc)
                    if mission:getVar(player, 'Status') == 1 then
                        -- Retail 0x034 observation 3784 proves all eight parameters.
                        -- Packet SHA: 566b3c56480bc9bbb4f82e29d2ee54a49da9ab8b2d01173abb8c78e77df45b61
                        -- Normalized SHA: aa87a3a4cadb6ed9ff6a51deff9457cf38755997cb5da97e079b0fe7a7b17abc
                        return mission:progressEvent(18, 0, 23, 2963, 0, 67108863, 42243105, 4095, 0)
                    end
                end,
            },

            onZoneIn = function(player, prevZone)
                if mission:getVar(player, 'Status') == 0 then
                    return 17
                end
            end,

            onEventFinish =
            {
                [17] = function(player, csid, option, npc)
                    mission:setVar(player, 'Status', 1)
                end,

                [18] = function(player, csid, option, npc)
                    mission:complete(player)
                end,
            },
        },
    },
}

return mission
