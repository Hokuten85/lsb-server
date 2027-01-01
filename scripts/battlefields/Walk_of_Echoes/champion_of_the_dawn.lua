-- Evidence: docs/retail-evidence/wotg.md#walk-of-echoes-epilogue
-----------------------------------
-- Champion of the Dawn
-- Walk of Echoes quest battlefield
-----------------------------------
-- Packet proof: full.log SHA-256
-- 0442113ab947fcf6cd36de78bb20dc441e64a17f87157d2ef78c897fc3fbc5fa.
-- It proves battlefield 388, zone 182, menu bit 4 (index 2), 15 minutes,
-- Cait Sith actor 17523197, trust participation, and victory event 32001.
-- Community baseline only: https://www.bg-wiki.com/index.php?title=Champion_of_the_Dawn&oldid=759846.
-- Buff stripping, failure KI consumption, uncaptured moves and combat weights remain
-- explicit evidence leads rather than guessed retail behavior.
-----------------------------------
local walkOfEchoesID = zones[xi.zone.WALK_OF_ECHOES]
-----------------------------------

local requiredBreaths =
{
    xi.keyItem.BREATH_OF_DAWN1,
    xi.keyItem.BREATH_OF_DAWN2,
    xi.keyItem.BREATH_OF_DAWN3,

    -- The capture has no failed attempt.  Retaining the KIs until the proven reward
    -- finish makes loss/disconnect retry-safe; successful completion cleans them up.
    keep = true,
}

local content = BattlefieldQuest:new({
    zoneId            = xi.zone.WALK_OF_ECHOES,
    battlefieldId     = xi.battlefield.id.CHAMPION_OF_THE_DAWN,
    canLoseExp        = false,
    allowTrusts       = true,
    maxPlayers        = 6,
    timeLimit         = utils.minutes(15),
    index             = 2,
    entryNpc          = '_520',
    requiredKeyItems = requiredBreaths,

    questArea         = xi.questLog.CRYSTAL_WAR,
    quest             = xi.quest.id.crystalWar.CHAMPION_OF_THE_DAWN,
    requiredVar       = 'Quest[7][73]Prog',
    requiredValue     = 2,
})

function content:onEventFinishWin(player, csid, option, npc)
    BattlefieldQuest.onEventFinishWin(self, player, csid, option, npc)

    if
        player:getLocalVar('battlefieldWin') == xi.battlefield.id.CHAMPION_OF_THE_DAWN and
        player:getCharVar('Quest[7][73]Prog') == 2
    then
        player:setCharVar('Quest[7][73]Prog', 3)
    end
end

content.groups =
{
    {
        mobIds =
        {
            { walkOfEchoesID.mob.CAIT_SITH_CHAMPION },
        },

        allDeath = function(battlefield, mob)
            battlefield:setStatus(xi.battlefield.status.WON)
        end,
    },
}

return content:register()
