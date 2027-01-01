-- Evidence: docs/retail-evidence/wotg.md#mission-progression-and-encounters
-----------------------------------
-- On Thin Ice
-- Wings of the Goddess Mission 20
-----------------------------------
-- !addmission 5 19
-- Raustigne : !pos 3.979 -1.999 44.456 80
-----------------------------------

local mission = Mission:new(xi.mission.log_id.WOTG, xi.mission.id.wotg.ON_THIN_ICE)

mission.reward =
{
    nextMission = { xi.mission.log_id.WOTG, xi.mission.id.wotg.PROOF_OF_VALOR },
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
                    -- Packet-observed in audit dossier SHA-256
                    -- c94702665f7c56d85ce55573a7689f0deb094a0dabeda7e796cc47730e056d80:
                    -- retail event 147 carried (allegiance, 56, 0, 0, 0, 0, 0, 0).
                    return mission:progressEvent(147, player:getCampaignAllegiance(), 56)
                end,
            },

            onEventFinish =
            {
                [147] = function(player, csid, option, npc)
                    mission:complete(player)
                end,
            },
        },
    },
}

return mission
