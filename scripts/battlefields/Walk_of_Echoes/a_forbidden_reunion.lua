-- Evidence: docs/retail-evidence/wotg.md#walk-of-echoes-epilogue
-----------------------------------
-- A Forbidden Reunion
-- Walk of Echoes quest battlefield
-----------------------------------
-- Retail packet/action/NPC evidence:
-- full.log SHA-256 b1e5c840fe3320df78a32431bfba07e9102b02a8353b2fe87f912155371824d4
-- action log SHA-256 44d663717428e9bbeb4f07c0b40c0ced7f9ccbde09917aaee9ce6ee4cea7607d
-- NPC DB SHA-256 2a0bdd9b50670ab57a0f973c6f3b2efc0f0e5c7a60435d3b1e31fa256485508c
--
-- These prove entry-menu bit/index 3 (the adjacent client slot after battlefield
-- 388 maps it to 389), six participants, trusts, a 30-minute limit, entry buff
-- stripping, Butterfly-shaped key consumption,
-- Lilisette as the allied actor, Gloomtalon/Gloomscale as the enemy pair, and win
-- event 32001 only after both enemies die.
--
-- Permanent community baseline:
-- https://www.bg-wiki.com/index.php?title=A_Forbidden_Reunion&oldid=748994
-- It establishes that Lilisette's death loses the fight and completed players may
-- accompany an active participant.  Her transformation trigger/odds, Gloomscale's
-- post-Gloomtalon aura details, Doom move distribution, and precise combat stat
-- distributions remain explicit evidence leads rather than guessed behavior.
-----------------------------------
local walkOfEchoesID = zones[xi.zone.WALK_OF_ECHOES]
-----------------------------------

local content = BattlefieldQuest:new({
    zoneId        = xi.zone.WALK_OF_ECHOES,
    battlefieldId = xi.battlefield.id.A_FORBIDDEN_REUNION,
    canLoseExp    = false,
    allowTrusts   = true,
    maxPlayers    = 6,
    timeLimit     = utils.minutes(30),
    index         = 3,
    entryNpc      = '_521',

    questArea     = xi.questLog.CRYSTAL_WAR,
    quest         = xi.quest.id.crystalWar.A_FORBIDDEN_REUNION,
    requiredVar   = 'Quest[7][75]Prog',
    requiredValue = 1,
})

function content:entryRequirement(player, npc, isRegistrant, trade)
    -- Permanent wiki revision 748994 permits completed helpers without another key;
    -- the active registrant's captured entry consumes key item 2596.
    return player:hasCompletedQuest(self.questArea, self.quest) or
        player:hasKeyItem(xi.keyItem.BUTTERFLY_SHAPED_KEY)
end

function content:setupBattlefield(battlefield)
    local lilisetteMob = GetMobByID(walkOfEchoesID.mob.LILISETTE_FORBIDDEN)
    local lilisette    = lilisetteMob and battlefield:insertAllyEntity(lilisetteMob:getTargID(), true)

    if not lilisette then
        return
    end

    -- NPC DB capture fixes the allied actor's initial spawn state exactly.
    lilisette:setSpawn(-698.380, -13.849, -159.276, 197)
    lilisette:addListener('DEATH', 'FORBIDDEN_REUNION_LILISETTE_DEATH', function(ally)
        local allyBattlefield = ally:getBattlefield()

        if allyBattlefield and allyBattlefield:getID() == xi.battlefield.id.A_FORBIDDEN_REUNION then
            allyBattlefield:setStatus(xi.battlefield.status.LOST)
        end
    end)

    lilisette:spawn()
end

function content:onBattlefieldEnter(player, battlefield)
    BattlefieldQuest.onBattlefieldEnter(self, player, battlefield)

    if
        player:getQuestStatus(self.questArea, self.quest) == xi.questStatus.QUEST_ACCEPTED and
        player:hasKeyItem(xi.keyItem.BUTTERFLY_SHAPED_KEY)
    then
        -- The capture logs the key loss immediately before the battlefield messages.
        player:delKeyItem(xi.keyItem.BUTTERFLY_SHAPED_KEY)
    end

    -- The capture explicitly logs Shell and Protect wearing off upon entry.
    player:dispelAllStatusEffect()
end

function content:onBattlefieldTick(battlefield, tick)
    Battlefield.onBattlefieldTick(self, battlefield, tick)

    -- Keep the essential-ally loss rule deterministic even if a scripted HP change
    -- bypasses the normal DEATH listener path.
    for _, ally in pairs(battlefield:getAllies()) do
        if ally:getID() == walkOfEchoesID.mob.LILISETTE_FORBIDDEN and not ally:isAlive() then
            battlefield:setStatus(xi.battlefield.status.LOST)
            return
        end
    end
end

function content:onEventFinishWin(player, csid, option, npc)
    BattlefieldQuest.onEventFinishWin(self, player, csid, option, npc)

    if
        player:getLocalVar('battlefieldWin') == xi.battlefield.id.A_FORBIDDEN_REUNION and
        player:getCharVar('Quest[7][75]Prog') == 1
    then
        player:setCharVar('Quest[7][75]Prog', 2)
    end
end

content.groups =
{
    {
        mobIds =
        {
            {
                walkOfEchoesID.mob.GLOOMTALON,
                walkOfEchoesID.mob.GLOOMSCALE,
            },
        },

        allDeath = function(battlefield, mob)
            battlefield:setStatus(xi.battlefield.status.WON)
        end,
    },
}

return content:register()
