-- Evidence: docs/retail-evidence/wotg.md#mission-progression-and-encounters
-----------------------------------
-- Dungeons and Dancers
-- Wings of the Goddess Mission 23
-----------------------------------
-- !addmission 5 22
-- Regal Pawprints (G-9) : !pos -145.266 -61.851 -174.171 136
-----------------------------------

local mission = Mission:new(xi.mission.log_id.WOTG, xi.mission.id.wotg.DUNGEONS_AND_DANCERS)

mission.reward =
{
    keyItem     = xi.keyItem.UMBRA_BUG,
    nextMission = { xi.mission.log_id.WOTG, xi.mission.id.wotg.DISTORTER_OF_TIME },
}

mission.sections =
{
    {
        check = function(player, currentMission, missionStatus, vars)
            return currentMission == mission.missionId
        end,

        [xi.zone.BEAUCEDINE_GLACIER_S] =
        {
            ['Regal_Pawprints_8'] =
            {
                onTrigger = function(player, npc)
                    if mission:getVar(player, 'Status') == 0 then
                        -- Incoming 0x034 observation 136 supplies all eight retail
                        -- parameters.  Packet SHA 974ccf94637d0fb4975796a311fdf3530eac361d807b77be4530088975dfac44;
                        -- normalized SHA 4e193ae057ef1474873f97cb58936aef93566b60a570fe32762ce6665c5a326e.
                        return mission:progressEvent(20, 36, 2290392, 2963, -1342750770, -1073741957, -570462209, 3, 0)
                    end
                end,
            },

            ['Regal_Pawprints_1'] =
            {
                onTrigger = function(player, npc)
                    if
                        mission:getVar(player, 'Status') == 1 and
                        not player:hasKeyItem(xi.keyItem.AROMA_BUG)
                    then
                        -- BG Wiki permanent revision 732849 states that a failed
                        -- attempt can reacquire the Aroma Bug here; it does not
                        -- establish the previous speculative one-day lockout.
                        return mission:progressEvent(25, 136, 23, 1756, 0, 0, 7995412, 0, 0)
                    elseif mission:getVar(player, 'Status') == 1 then
                        xi.instance.onTrigger(player, npc, xi.zone.EVERBLOOM_HOLLOW)
                    end
                end,
            },

            onEventUpdate =
            {
                [23] = function(player, csid, option, npc)
                    xi.instance.onEventUpdate(player, csid, option, npc)
                end,
            },

            onZoneIn = function(player, prevZone)
                if mission:getVar(player, 'Status') == 2 then
                    return 18
                end
            end,

            onEventFinish =
            {
                [18] = function(player, csid, option, npc)
                    mission:complete(player)
                end,

                [20] = function(player, csid, option, npc)
                    mission:setVar(player, 'Status', 1)
                end,

                [25] = function(player, csid, option, npc)
                    if mission:getVar(player, 'Status') == 1 then
                        npcUtil.giveKeyItem(player, xi.keyItem.AROMA_BUG)
                    end
                end,

                [23] = function(player, csid, option, npc)
                    local requested = player:getData().requestedInstance
                    if
                        option == 4 and
                        requested and
                        requested.zoneID == xi.zone.EVERBLOOM_HOLLOW and
                        requested.name == 'dungeons_and_dancers'
                    then
                        -- 0x034 observation 791 and its 0x05B option 4 prove the
                        -- accepted registration lifecycle.  Source hashes above.
                        xi.instance.onEventFinish(player, csid, option, npc)
                    end
                end,
            },
        },

        [xi.zone.EVERBLOOM_HOLLOW] =
        {
            onEventFinish =
            {
                [10000] = function(player, csid, option, npc)
                    -- Instance completion, not event 10000 alone, owns Status=2.
                    -- Retail observations 19710/19716 prove success args
                    -- 300,1,6,3 and this post-event return.  Failure is absent
                    -- from the corpus and must never enter this handler.
                    player:setPos(-148.078, -61.320, -176.608, 32, xi.zone.BEAUCEDINE_GLACIER_S)
                end,
            },
        },
    },
}

return mission
