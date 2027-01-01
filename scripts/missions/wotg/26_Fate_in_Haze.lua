-- Evidence: docs/retail-evidence/wotg.md#mission-progression-and-encounters
-----------------------------------
-- Fate in Haze
-- Wings of the Goddess Mission 26
-----------------------------------
-- !addmission 5 25
-- Lion Springs Door : !pos 96 0 106 80
-----------------------------------
require('scripts/missions/wotg/helpers')
-----------------------------------

local mission = Mission:new(xi.mission.log_id.WOTG, xi.mission.id.wotg.FATE_IN_HAZE)

mission.reward =
{
    nextMission = { xi.mission.log_id.WOTG, xi.mission.id.wotg.THE_SCENT_OF_BATTLE },
}

mission.sections =
{
    {
        check = function(player, currentMission, missionStatus, vars)
            return currentMission == mission.missionId and
                xi.wotg.helpers.meetsMission26Reqs(player)
        end,

        [xi.zone.SOUTHERN_SAN_DORIA_S] =
        {
            ['Lion_Springs'] =
            {
                onTrigger = function(player, npc)
                    -- Retail packet SHA-256
                    -- 2ddfe1d00ba5e492edc85e78c4bfed7fc3f2812b4519713d8d9f3a54f75728ed,
                    -- canonical observation 91: event 151 starts with this exact tuple.
                    return mission:progressEvent(151, player:getCampaignAllegiance(), 0, 1757, 0, 0, 0, 0, 0)
                end,
            },

            ['Rholont'] =
            {
                onTrigger = function(player, npc)
                    -- TODO: Check if this message changes if the player is aligned with a
                    -- different nation, and has/has not completed Blood of Heroes.

                    if player:getCampaignAllegiance() == 1 then
                        return mission:event(656)
                    end
                end,
            },

            onZoneIn = function(player, prevZone)
                local missionStatus = mission:getVar(player, 'Status')

                if missionStatus == 1 then
                    return 154
                end
            end,

            onEventUpdate =
            {
                [154] = function(player, csid, option, npc)
                    if option == 1 then
                        -- Same source, canonical observations 1350-1351.
                        player:updateEvent(player:getCampaignAllegiance(), 0, 2963, 0, 0, 0, 0, 0)
                    end
                end,
            },

            onEventFinish =
            {
                [151] = function(player, csid, option, npc)
                    if option == 0 then
                        mission:setVar(player, 'Status', 1)
                        player:setPos(100.801, 1, 103.211, 31, xi.zone.SOUTHERN_SAN_DORIA_S)
                    end
                end,

                [154] = function(player, csid, option, npc)
                    if
                        option == 1 and
                        player:advanceMission(
                            mission.areaId,
                            mission.missionId,
                            xi.mission.id.wotg.THE_SCENT_OF_BATTLE,
                            false)
                    then
                        -- Same source, canonical observations 1369-1474: event 154
                        -- finish persists mission 26 complete/current 27 before the
                        -- second same-zone load, while the load itself carries no
                        -- partial 0x056 pair.  Event 155 is therefore owned by M27.
                        player:setCharVar(
                            Mission.getVarPrefix(mission.areaId, xi.mission.id.wotg.THE_SCENT_OF_BATTLE) .. 'Status',
                            1)
                        mission:cleanup(player)
                        player:setPos(100.801, 1, 103.211, 31, xi.zone.SOUTHERN_SAN_DORIA_S)
                    end
                end,
            },
        },
    },
}

return mission
