-- Evidence: docs/retail-evidence/wotg.md#mission-progression-and-encounters
-----------------------------------
-- The Will of the World
-- Wings of the Goddess Mission 25
-----------------------------------
-- !addmission 5 24
-- Raustigne : !pos 3.979 -1.999 44.456 80
-----------------------------------

local mission = Mission:new(xi.mission.log_id.WOTG, xi.mission.id.wotg.THE_WILL_OF_THE_WORLD)

-- TODO(retail): Identify event-149 work1's dynamic source with another character capture. Also
-- confirm title 616 through a post-event status refresh; both permanent wikis list it, but the
-- captured run emitted no 0x061 packet, so adding the title would currently contradict packets.
mission.reward =
{
    nextMission = { xi.mission.log_id.WOTG, xi.mission.id.wotg.FATE_IN_HAZE },
}

mission.sections =
{
    {
        check = function(player, currentMission, missionStatus, vars)
            return currentMission == mission.missionId
        end,

        [xi.zone.SOUTHERN_SAN_DORIA_S] =
        {
            ['Raustigne'] =
            {
                onTrigger = function(player, npc)
                    -- Retail packet SHA 20cf1a054b1e807c4d4c4de1d0e6b7970581167aa9139c8dc7c4cd6a9b6fcd59,
                    -- observations 1221-1223: event 149 precedes current mission 25 and completed
                    -- bit 24 in one sync. Current DAT reads work0 and work2; work1's dynamic
                    -- source is unresolved, so retain neutral zero rather than fossilizing one run.
                    return mission:progressEvent(
                        149,
                        player:getCampaignAllegiance(),
                        0,
                        1,
                        5,
                        0,
                        0,
                        0,
                        0):afterStart(function(eventPlayer)
                            eventPlayer:advanceMission(
                                mission.areaId,
                                mission.missionId,
                                xi.mission.id.wotg.FATE_IN_HAZE)
                        end)
                end,
            },
        },
    },
}

return mission
