-- Evidence: docs/retail-evidence/wotg.md#mission-progression-and-encounters
-----------------------------------
-- Distorter of Time
-- Wings of the Goddess Mission 24
-----------------------------------
-- !addmission 5 23
-- Regal Pawprints (9) : !pos 54.437 -41.904 104.974 136
-----------------------------------

local mission = Mission:new(xi.mission.log_id.WOTG, xi.mission.id.wotg.DISTORTER_OF_TIME)

mission.reward =
{
    nextMission = { xi.mission.log_id.WOTG, xi.mission.id.wotg.THE_WILL_OF_THE_WORLD },
}

mission.sections =
{
    {
        check = function(player, currentMission, missionStatus, vars)
            return currentMission == mission.missionId
        end,

        [xi.zone.BEAUCEDINE_GLACIER_S] =
        {
            ['Regal_Pawprints_1'] =
            {
                onTrigger = function(player, npc)
                    if
                        not player:hasKeyItem(xi.keyItem.UMBRA_BUG) and
                        mission:getVar(player, 'Timer') <= VanadielUniqueDay()
                    then
                        -- TODO: For future Instance implementation, on instance fail,
                        -- Timer var should be set to VanadielUniqueDay() + 1

                        return mission:progressEvent(26, 136, 23, 1756)
                    elseif player:hasKeyItem(xi.keyItem.UMBRA_BUG) then
                        -- Retail packet evidence (WotG mission-24 capture, observations 94 and
                        -- 21167) identifies this Regal Pawprints actor's instance registration
                        -- as event 24 with numeric arguments 0, 23, 0.
                        xi.instance.onTrigger(player, npc, xi.zone.RUHOTZ_SILVERMINES)
                    end
                end,
            },

            onEventUpdate =
            {
                [24] = function(player, csid, option, npc)
                    xi.instance.onEventUpdate(player, csid, option, npc)
                end,
            },

            onZoneIn = function(player, prevZone)
                if mission:getVar(player, 'Status') == 1 then
                    return 19
                end
            end,

            onEventFinish =
            {
                [19] = function(player, csid, option, npc)
                    mission:complete(player)
                end,

                [24] = function(player, csid, option, npc)
                    local requested = player:getData().requestedInstance
                    if
                        option == 4 and
                        requested and
                        requested.zoneID == xi.zone.RUHOTZ_SILVERMINES and
                        requested.name == 'distorter_of_time'
                    then
                        -- Both captured registrations finish event 24 with option 4 immediately
                        -- before zoning into Ruhotz Silvermines.
                        xi.instance.onEventFinish(player, csid, option, npc)
                    end
                end,

                [26] = function(player, csid, option, npc)
                    npcUtil.giveKeyItem(player, xi.keyItem.UMBRA_BUG)
                end,
            },
        },

        [xi.zone.RUHOTZ_SILVERMINES] =
        {
            onEventFinish =
            {
                [10000] = function(player, csid, option, npc)
                    -- Retail packet evidence (wotg-distorter-outcome-v1, capture mission-24)
                    -- records event 10000 after both failure (param 0 = 500) and success
                    -- (param 0 = 300), with finish option 0 in both cases.  Outcome state is
                    -- therefore owned by the instance completion/failure callbacks and must
                    -- never be inferred here from this shared exit event.
                    player:setPos(51.641, -41.230, 98.680, 0, xi.zone.BEAUCEDINE_GLACIER_S)
                end,
            },
        },
    },
}

return mission
