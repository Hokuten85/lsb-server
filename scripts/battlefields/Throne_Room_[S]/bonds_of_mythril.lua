-- Evidence: docs/retail-evidence/wotg.md#bastok-quests
-----------------------------------
-- Bonds of Mythril
-- Throne Room [S] quest battlefield
-----------------------------------
-- Retail evidence (Discord packet capture, no emulator-derived behavior):
-- ffxi-evidence/analysis/wotg-bonds-of-mythril-playable-scaffold-v1-20260719.json
-- report SHA-256: 1fdbed92a6955f0e1266a18e6e7849e45f012bfc88655276c7ee03297e6aab68
-- normalized capture SHA-256: 7ad4363aa546db5c03f100fea6d5b6fc8b0b3efddb82db11c6c55242c82d4729
-- raw capture SHA-256: f19d279d7baec073e015cb512cfdb5199d961f4e142c59716eeadca7ac56cf82
-- Community baseline: https://ffxiclopedia.fandom.com/wiki/Bonds_of_Mythril?oldid=1792399
--
-- The packet timeline proves battlefield 354 in zone 156, a 1,800-second limit,
-- Klara first, transition event 32004 after Klara's defeat, Amon activation only
-- after that event finishes, and victory event 32001 immediately after Amon's defeat.
-- Rosary/Doom rules and detailed combat distributions remain evidence leads and are
-- intentionally not guessed here.
-----------------------------------
local throneRoomSID = zones[xi.zone.THRONE_ROOM_S]
-----------------------------------

local content = BattlefieldQuest:new({
    zoneId        = xi.zone.THRONE_ROOM_S,
    battlefieldId = xi.battlefield.id.BONDS_OF_MYTHRIL,
    canLoseExp    = false,
    allowTrusts   = true,
    maxPlayers    = 6,
    timeLimit     = utils.minutes(30),
    index         = 2,
    entryNpc      = '_4c1',
    exitNpcs      = { '_4c2', '_4c3', '_4c4' },

    questArea     = xi.questLog.CRYSTAL_WAR,
    quest         = xi.quest.id.crystalWar.BONDS_OF_MYTHRIL,
    requiredVar   = 'Quest[7][59]Prog',
    requiredValue = 4,
})

local zeidCoords =
{
    [1] = { -463.743, -167.699, -241.513, 222 },
    [2] = { -783.692, -407.699, -481.504, 222 },
    [3] = { -1103.530, -647.699, -721.489, 222 },
}

function content:setupBattlefield(battlefield)
    local zeidId  = throneRoomSID.mob.BONDS_OF_MYTHRIL_KLARA + (battlefield:getArea() - 1) * 3 + 2
    local zeidMob = GetMobByID(zeidId)
    local zeid    = zeidMob and battlefield:insertAllyEntity(zeidMob:getTargID(), true)
    local zeidPos = zeidCoords[battlefield:getArea()]

    -- The capture identifies Zeid as the static zone entity 17416216 (index 24), not
    -- a dynamically allocated ally.  Preserve that identity so later captures can
    -- correlate all of his updates and actions to the database entity mechanically.
    if not zeid then
        return
    end

    -- These are the existing LSB database spawn points.  The capture observes actors
    -- after the opening cutscene has moved them, so those deltas are not promoted to
    -- canonical spawn coordinates without a clean pre-cutscene observation.
    zeid:setSpawn(unpack(zeidPos))
    zeid:spawn()
end

function content:onEventFinishBattlefield(player, csid, option, npc)
    local battlefield     = player:getBattlefield()
    local battlefieldArea = battlefield and battlefield:getArea()
    if not battlefieldArea then
        return
    end

    local amonId = throneRoomSID.mob.BONDS_OF_MYTHRIL_KLARA + (battlefieldArea - 1) * 3 + 1
    local amon   = GetMobByID(amonId)

    -- Event 32004 finishes once for every participant.  Only the first callback may
    -- activate Amon.  Capture sequence 18520 -> 18538 proves activation follows the
    -- event-finish packet rather than Klara's death packet (sequence 18016).
    if amon and not amon:isSpawned() then
        SpawnMob(amonId)
    end
end

function content:onEventFinishWin(player, csid, option, npc)
    BattlefieldQuest.onEventFinishWin(self, player, csid, option, npc)

    -- Retail sequence 25893 -> 26714 establishes that the quest advances when the
    -- battlefield victory event finishes.  Keep that transition on the battlefield
    -- container itself because interaction dispatch selects one handler when both the
    -- battlefield and quest containers subscribe to event 32001.
    if
        player:getLocalVar('battlefieldWin') == xi.battlefield.id.BONDS_OF_MYTHRIL and
        player:getCharVar('Quest[7][59]Prog') == 4
    then
        player:setCharVar('Quest[7][59]Prog', 5)
    end
end

content.groups =
{
    -- Phase one: Klara.  Her HP 0/status 3 update is followed by event 32004 in the capture.
    {
        mobIds =
        {
            { throneRoomSID.mob.BONDS_OF_MYTHRIL_KLARA     },
            { throneRoomSID.mob.BONDS_OF_MYTHRIL_KLARA + 3 },
            { throneRoomSID.mob.BONDS_OF_MYTHRIL_KLARA + 6 },
        },

        allDeath = function(battlefield, mob)
            for _, player in pairs(battlefield:getPlayers()) do
                -- Captured incoming event parameters: 1, 0, 2, 0, 0, 0, 0, 0.
                player:startEvent(32004, 1, 0, 2)
            end
        end,
    },

    -- Phase two: Marquis Amon remains unspawned until event 32004 finishes.
    {
        mobIds =
        {
            { throneRoomSID.mob.BONDS_OF_MYTHRIL_KLARA + 1 },
            { throneRoomSID.mob.BONDS_OF_MYTHRIL_KLARA + 4 },
            { throneRoomSID.mob.BONDS_OF_MYTHRIL_KLARA + 7 },
        },

        spawned  = false,
        allDeath = function(battlefield, mob)
            battlefield:setStatus(xi.battlefield.status.WON)
        end,
    },
}

return content:register()
