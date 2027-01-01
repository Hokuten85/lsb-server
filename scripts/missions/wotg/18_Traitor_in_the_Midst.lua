-- Evidence: docs/retail-evidence/wotg.md#mission-progression-and-encounters
-----------------------------------
-- Traitor in the Midst
-- Wings of the Goddess Mission 18
-----------------------------------
-- !addmission 5 17
-- Regal Pawprints (Aon)     : !pos -23.803 -60.055 -72.156 136
-- Regal Pawprints (Ceithir) : !pos -167.699 -39.981 -223.946 136
-- Regal Pawprints (Tri)     : !pos -329.921 -100.144 130.278 136
-- Regal Pawprints (Seachd)  : !pos 96.053 -19.959 127.652 136
-- Regal Pawprints (Coig)    : !pos 272.314 0.02 -23.815 136
-- Regal Pawprints (Naoi)    : !pos 53.812 0.307 -299.136 136
-----------------------------------

local mission = Mission:new(xi.mission.log_id.WOTG, xi.mission.id.wotg.TRAITOR_IN_THE_MIDST)

mission.reward =
{
    nextMission = { xi.mission.log_id.WOTG, xi.mission.id.wotg.BETRAYAL_AT_BEAUCEDINE },
}

local pawprintGames =
{
    Regal_Pawprints_3 = { eventId =  8, statusBit = 0, work1 = 0, minimumSeconds = 20 },
    Regal_Pawprints_4 = { eventId =  9, statusBit = 1, work1 = 0, minimumSeconds = 20 },
    Regal_Pawprints_5 = { eventId = 10, statusBit = 2, work1 = 0, minimumSeconds = 20 },
    Regal_Pawprints_6 = { eventId = 11, statusBit = 3, work1 = 1, minimumSeconds =  0 },
    Regal_Pawprints_7 = { eventId = 12, statusBit = 4, work1 = 0, minimumSeconds =  0 },
}

local gameOnTrigger = function(player, npc)
    local game = pawprintGames[npc:getName()]

    if game and not mission:isVarBitsSet(player, 'Status', game.statusBit) then
        -- Retail packet evidence: both independent event-11 observations send work0=1,
        -- while events 8, 9, 10, and 12 send work0=0.  Keeping the values with the
        -- actor mapping avoids silently deriving a parameter the client event consumes.
        return mission:progressEvent(game.eventId, game.work1)
    end
end

local gameOnEventUpdate = function(player, csid, option, npc)
    if
        option == 1 and
        mission:getLocalVar(player, 'Timer') == 0
    then
        mission:setLocalVar(player, 'Timer', GetSystemTime())
    elseif option == 2 then
        mission:setLocalVar(player, 'Timer', 0)
    end
end

local gameOnEventFinish = function(player, csid, option, npc)
    local game = pawprintGames[npc:getName()]

    if
        game and
        option == 1 and
        GetSystemTime() - mission:getLocalVar(player, 'Timer') >= game.minimumSeconds
    then
        mission:setVarBit(player, 'Status', game.statusBit)
    end

    mission:setLocalVar(player, 'Timer', 0)
end

mission.sections =
{
    {
        check = function(player, currentMission, missionStatus, vars)
            return currentMission == mission.missionId
        end,

        -- Retail evidence: The Jul. 11, 2022 version update permits an immediate retry after failure without
        -- leaving the area (https://forum.square-enix.com/ffxi/threads/59693).  Option 2 is the failure path;
        -- gameOnEventUpdate clears its local timer, so the next interaction can start a fresh attempt.
        -- The Apr. 3, 2025 update also changed Cait Sith's facing odds and added a visual cue.  Our historical
        -- captures predate that change, so the current probability remains an evidence lead rather than a guess.

        [xi.zone.BEAUCEDINE_GLACIER_S] =
        {
            ['Regal_Pawprints_3'] =
            {
                onTrigger = gameOnTrigger,
            },

            ['Regal_Pawprints_4'] =
            {
                onTrigger = gameOnTrigger,
            },

            ['Regal_Pawprints_5'] =
            {
                onTrigger = gameOnTrigger,
            },

            ['Regal_Pawprints_6'] =
            {
                onTrigger = gameOnTrigger,
            },

            ['Regal_Pawprints_7'] =
            {
                onTrigger = gameOnTrigger,
            },

            ['Regal_Pawprints_1'] =
            {
                onTrigger = function(player, npc)
                    -- TODO: See if there is reminder text or event at this point prior to completing the required
                    -- minigames.

                    if mission:getVar(player, 'Status') == 31 then
                        -- ROM/20/73.DAT branches on work2 values 1..8 for the player model;
                        -- the packet argument must therefore be the player's race, not 200.
                        return mission:progressEvent(14, 136, 300, player:getRace(), 100, 0, 9306117, 0, 0)
                    end
                end,
            },

            onEventUpdate =
            {
                [8]  = gameOnEventUpdate,
                [9]  = gameOnEventUpdate,
                [10] = gameOnEventUpdate,
                [11] = gameOnEventUpdate,
                [12] = gameOnEventUpdate,
            },

            onEventFinish =
            {
                [8]  = gameOnEventFinish,
                [9]  = gameOnEventFinish,
                [10] = gameOnEventFinish,
                [11] = gameOnEventFinish,
                [12] = gameOnEventFinish,

                [14] = function(player, csid, option, npc)
                    mission:complete(player)
                end,
            },
        },
    },
}

return mission
