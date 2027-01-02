-----------------------------------
-- A Forbidden Reunion
-- Walk of Echoes quest battlefield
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
