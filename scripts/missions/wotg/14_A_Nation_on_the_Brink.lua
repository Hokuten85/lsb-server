-- Evidence: docs/retail-evidence/wotg.md#mission-progression-and-encounters
-----------------------------------
-- A Nation on the Brink
-- Wings of the Goddess Mission 14
-----------------------------------
-- !addmission 5 13
-- Underpass_Hatch : !pos 314.083 -1.160 -181.455 84
-----------------------------------
local pastSauromugueID = zones[xi.zone.SAUROMUGUE_CHAMPAIGN_S]
-----------------------------------

local mission = Mission:new(xi.mission.log_id.WOTG, xi.mission.id.wotg.A_NATION_ON_THE_BRINK)

mission.reward =
{
    title       = xi.title.BATTLE_OF_JEUNO_VETERAN,
    nextMission = { xi.mission.log_id.WOTG, xi.mission.id.wotg.CROSSROADS_OF_TIME },
}

mission.sections =
{
    -- 0. Go to Batallia Downs (S) and check the Underpass Hatch in the top right corner of (J-9), in one of the towers, for a cutscene.
    -- The staircase is to the south of your arrival point if you teleported via Campaign Arbiter.
    {
        check = function(player, currentMission, missionStatus, vars)
            return currentMission == mission.missionId
        end,

        [xi.zone.SAUROMUGUE_CHAMPAIGN_S] =
        {
            ['Bulwark_Gate'] =
            {
                onTrigger = function(player, npc)
                    if not player:hasKeyItem(xi.keyItem.UNDERPASS_HATCH_KEY) then
                        return mission:progressEvent(6, 98, 23, 1756)
                    else
                        return mission:messageSpecial(pastSauromugueID.text.SURRENDER_CEREMONY_HASTE):oncePerZone()
                    end
                end,
            },

            onEventFinish =
            {
                [6] = function(player, csid, option, npc)
                    npcUtil.giveKeyItem(player, xi.keyItem.UNDERPASS_HATCH_KEY)
                end,
            },
        },

        [xi.zone.BATALLIA_DOWNS_S] =
        {
            ['Underpass_Hatch'] =
            {
                onTrigger = function(player, npc)
                    local missionStatus = player:getMissionStatus(mission.areaId)

                    if missionStatus == 0 then
                        -- 0x034 observation 268 supplies all eight parameters.
                        -- Packet SHA c33ef97da0f8fc30ca7a10af8f3cd60d0044cc8d080df3d73be13b719e826d9b;
                        -- normalized SHA fb0b512b692dfbca81324b3cdd99b66deca2313fa12e929afd7b370114d33286.
                        return mission:progressEvent(3, 24, 5, 1600963, 120, 0, 8519700, 0, 0)
                    elseif
                        missionStatus == 1 and
                        player:hasKeyItem(xi.keyItem.UNDERPASS_HATCH_KEY)
                    then
                        xi.instance.onTrigger(player, npc, xi.zone.EVERBLOOM_HOLLOW)
                    end
                end,
            },

            onEventUpdate =
            {
                [204] = function(player, csid, option, npc)
                    xi.instance.onEventUpdate(player, csid, option, npc)
                end,

                [4] = function(player, csid, option, npc)
                    if option == 1 then
                        -- EventView SHA d38ac3ab248a97555ae7819291a6712b6eb62d49e5a50cd88ce72e802bbcc8c1
                        -- records event 4 option 1 and this vector; only allegiance varies.
                        player:updateEvent(player:getCampaignAllegiance(), 1726914, 2963, 0, 0, 0, 0, 0)
                    end
                end,
            },

            onZoneIn = function(player, prevZone)
                local missionStatus = player:getMissionStatus(mission.areaId)

                if missionStatus == 2 then
                    return 4
                elseif missionStatus == 3 then
                    return 20
                elseif missionStatus == 4 then
                    return 21
                elseif missionStatus == 5 then
                    return 22
                end
            end,

            onEventFinish =
            {
                [3] = function(player, csid, option, npc)
                    player:setMissionStatus(mission.areaId, 1)
                end,

                [204] = function(player, csid, option, npc)
                    local requested = player:getData().requestedInstance
                    if
                        option == 4 and
                        requested and
                        requested.zoneID == xi.zone.EVERBLOOM_HOLLOW and
                        requested.name == 'a_nation_on_the_brink'
                    then
                        -- 0x034 observation 4085 plus its following 0x05B option 4
                        -- (packet SHA c33ef97da0f8fc30ca7a10af8f3cd60d0044cc8d080df3d73be13b719e826d9b)
                        -- precede the observed zone-in.
                        xi.instance.onEventFinish(player, csid, option, npc)
                    end
                end,

                [4] = function(player, csid, option, npc)
                    player:setMissionStatus(mission.areaId, 3)
                    player:setPos(399.999, 8.3, -269.999, 159, xi.zone.BATALLIA_DOWNS_S)
                end,

                [20] = function(player, csid, option, npc)
                    player:setMissionStatus(mission.areaId, 4)
                    player:setPos(399.999, 8.3, -269.999, 159, xi.zone.BATALLIA_DOWNS_S)
                end,

                [21] = function(player, csid, option, npc)
                    player:setMissionStatus(mission.areaId, 5)
                    player:setPos(399.999, 8.3, -269.999, 159, xi.zone.BATALLIA_DOWNS_S)
                end,

                [22] = function(player, csid, option, npc)
                    mission:complete(player)

                    if not npcUtil.giveItem(player, xi.item.JEUNOAN_FLAG) then
                        mission:setVar(player, 'Unclaimed', 1)
                    end
                end,
            },
        },

        [xi.zone.EVERBLOOM_HOLLOW] =
        {
            onEventFinish =
            {
                [10000] = function(player, csid, option, npc)
                    -- 0x034 observations 18491/18500 emit the identical success tuple.
                    -- Packet SHA c33ef97da0f8fc30ca7a10af8f3cd60d0044cc8d080df3d73be13b719e826d9b;
                    -- normalized SHA fb0b512b692dfbca81324b3cdd99b66deca2313fa12e929afd7b370114d33286.
                    -- Completion owns mission state; failure parameters are absent.
                    player:setPos(302.747, -1, -174.367, 31, xi.zone.BATALLIA_DOWNS_S)
                end,
            },
        },
    },

    {
        check = function(player, currentMission, missionStatus, vars)
            return player:hasCompletedMission(mission.areaId, mission.missionId)
        end,

        [xi.zone.BATALLIA_DOWNS_S] =
        {
            ['_qm5'] =
            {
                onTrigger = function(player, npc)
                    if mission:getVar(player, 'Unclaimed') == 1 then
                        return mission:progressEvent(5, 84)
                    end
                end,
            },

            onEventFinish =
            {
                [5] = function(player, csid, option, npc)
                    if
                        option == 1 and
                        npcUtil.giveItem(player, xi.item.JEUNOAN_FLAG)
                    then
                        mission:setVar(player, 'Unclaimed', 0)
                    end
                end,
            },
        },
    },
}

return mission
