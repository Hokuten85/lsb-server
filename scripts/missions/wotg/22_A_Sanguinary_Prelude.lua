-----------------------------------
-- A Sanguinary Prelude
-- Wings of the Goddess Mission 22
-----------------------------------
-- !addmission 5 21
-----------------------------------

local mission = Mission:new(xi.mission.log_id.WOTG, xi.mission.id.wotg.A_SANGUINARY_PRELUDE)

mission.sections =
{
    {
        check = function(player, currentMission, missionStatus, vars)
            return currentMission == mission.missionId
        end,

        [xi.zone.BEAUCEDINE_GLACIER_S] =
        {
            onZoneIn = function(player, prevZone)
                -- Retail capture WOTG 22/Raguza: completed bit 21 and current mission 22
                -- arrived during zone initialization; Aroma bug arrived only after the
                -- player's event-17 finish packet. Keep advancement and reward in two phases.
                mission:setVar(player, 'RewardPending', 1)
                if player:advanceMission(mission.areaId, mission.missionId, xi.mission.id.wotg.DUNGEONS_AND_DANCERS) then
                    return 17
                end

                -- Fail closed: do not start the event or leave a reward token when the
                -- validated atomic transition rejected the player's mission state.
                mission:setVar(player, 'RewardPending', 0)
            end,
        },
    },

    {
        check = function(player, currentMission, missionStatus, vars)
            return
                currentMission == xi.mission.id.wotg.DUNGEONS_AND_DANCERS and
                mission:getVar(player, 'RewardPending') == 1
        end,

        [xi.zone.BEAUCEDINE_GLACIER_S] =
        {
            onEventFinish =
            {
                [17] = function(player, csid, option, npc)
                    -- TODO(retail): Capture disconnect/rezone and nonzero event-17
                    -- finish paths before adding automatic replay or reward recovery.
                    if option == 0 then
                        npcUtil.giveKeyItem(player, xi.ki.AROMA_BUG)
                        mission:cleanup(player)
                    end
                end,
            },
        },
    },
}

return mission
