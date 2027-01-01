-- Evidence: docs/retail-evidence/wotg.md#mission-progression-and-encounters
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
                return 17
            end,

            afterZoneIn = function(player)
                -- Retail WOTG 22/Raguza normalized SHA a7ff3f8279fe1b259b1a26558b4b625e003ce552734522bbc7b6e0f3656a331a:
                -- event 17 started first, then current mission 22 and completed bit 21 arrived
                -- four seconds later. Aroma bug arrived only after event finish.
                if player:advanceMission(mission.areaId, mission.missionId, xi.mission.id.wotg.DUNGEONS_AND_DANCERS) then
                    mission:setVar(player, 'RewardPending', 1)
                end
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
                        npcUtil.giveKeyItem(player, xi.keyItem.AROMA_BUG)
                        mission:cleanup(player)
                    end
                end,
            },
        },
    },
}

return mission
