-----------------------------------
-- Area: Temenos
--  Mob: Proto-Ultima
-----------------------------------
local ID = zones[xi.zone.TEMENOS]
-----------------------------------
---@type TMobEntity
local entity = {}

local citadelBusterTimers =
{
    [0] = 0,
    [1] = 10000,
    [2] = 10000,
    [3] = 5000,
    [4] = 1000,
    [5] = 1000,
    [6] = 1000,
    [7] = 1000,
    [8] = 1000,
    [9] = 500,
}

-- Across five packet captures, 27 of 29 Nuclear Waste uses were followed by
-- one of these elemental attacks.  The other two crossed a phase boundary:
-- Dissipation fired first and the elemental attack followed afterward.  The
-- observed delay was 17-158 seconds, so retail queues the elemental attack as
-- the next normal TP move instead of firing it on a fixed four-second timer.
local nuclearWasteFollowupSkills =
{
    1262, -- Flame Thrower
    1263, -- Cryo Jet
    1264, -- Turbofan
    1265, -- Smoke Discharger
    1266, -- High-Tension Discharger
    1267, -- Hydro Cannon
}

local function sendMessageToList(playerList, messageID)
    for _, member in pairs(playerList) do
        member:messageSpecial(messageID)
    end
end

local executeCitadelBusterState
executeCitadelBusterState = function(mob)
    if mob:isDead() then
        return
    end

    local state = mob:getLocalVar('citadelBusterState')
    local battlefield = mob:getBattlefield()
    local players = battlefield:getPlayers()

    -- Message-only states
    if state < 8 then
        sendMessageToList(players, ID.text.CITADEL_BASE + state)
    elseif state == 8 then
        mob:useMobAbility(1540)
    else
        mob:setLocalVar('citadelBusterState', 0)
        mob:setMagicCastingEnabled(true)
        mob:setAutoAttackEnabled(true)
        mob:setMobAbilityEnabled(true)
        -- Retail packet captures place uninterrupted Citadel Buster completions
        -- 90-110 seconds apart.  The countdown itself takes 30 seconds, so the
        -- next countdown starts after a 60-70 second post-cast delay.
        mob:setLocalVar('citadelBusterTime', GetSystemTime() + math.random(60, 70))
        return
    end

    state = state + 1
    mob:setLocalVar('citadelBusterState', state)
    mob:timer(citadelBusterTimers[state], function(mobArg)
        executeCitadelBusterState(mobArg)
    end)
end

entity.onMobSpawn = function(mob)
    mob:setMagicCastingEnabled(false)
    mob:setAutoAttackEnabled(true)
    mob:setMobAbilityEnabled(true)
    mob:setMobMod(xi.mobMod.SKILL_LIST, 729)
    mob:setMobMod(xi.mobMod.NO_MOVE, 0)
end

entity.onMobRoam = function(mob)
    mob:setMobMod(xi.mobMod.NO_MOVE, 0)
end

entity.onMobFight = function(mob, target)
    local spawnPos = mob:getSpawnPos()
    local drawInTable =
    {
        conditions =
        {
            target:checkDistance(spawnPos.x, spawnPos.y, spawnPos.z) > 25,
        },
        position = mob:getPos(),
        wait = 3,
    }
    if drawInTable.conditions[1] then
        mob:setMobMod(xi.mobMod.NO_MOVE, 1)
        utils.drawIn(target, drawInTable)
    else
        mob:setMobMod(xi.mobMod.NO_MOVE, 0)
    end

    if xi.combat.behavior.isEntityBusy(mob) then
        return
    end

    local phase = mob:getLocalVar('phase')
    if mob:getHPP() < (5 - (phase + 1)) * 20 then
        mob:useMobAbility(1524) -- use Dissipation on phase change
        phase = phase + 1

        if phase == 1 then
            mob:setMobMod(xi.mobMod.SKILL_LIST, 1193)
        elseif phase == 2 then
            mob:setMobMod(xi.mobMod.SKILL_LIST, 1194)
                -- Enable Holy II after a short delay so Dissipation will go off first
            mob:timer(1000, function(mobArg)
                mob:setMagicCastingEnabled(true)
            end)
        elseif phase == 3 then
            mob:setMobMod(xi.mobMod.SKILL_LIST, 1195)
        elseif phase == 4 then
            mob:setMobMod(xi.mobMod.SKILL_LIST, 1196)
            mob:setMod(xi.mod.REGAIN, 100)
            mob:setLocalVar('citadelBusterTime', GetSystemTime() + math.random(20, 30))
        end

        mob:setLocalVar('phase', phase)
    elseif phase == 4 and GetSystemTime() >= mob:getLocalVar('citadelBusterTime') then
        mob:setMobAbilityEnabled(false)
        mob:setMagicCastingEnabled(false)
        mob:setAutoAttackEnabled(false)
        local citadelBusterDrawInTable =
        {
            conditions =
            {
                mob:checkDistance(target) >= 15,
            },
            position = mob:getPos(),
        }
        utils.drawIn(target, citadelBusterDrawInTable)
        executeCitadelBusterState(mob)
    end
end

entity.onMobMobskillChoose = function(mob, target, skillId)
    if mob:getLocalVar('nuclearWasteFollowupPending') == 1 then
        mob:setLocalVar('nuclearWasteFollowupPending', 0)
        return nuclearWasteFollowupSkills[math.random(1, #nuclearWasteFollowupSkills)]
    end

    return skillId
end

entity.onMobWeaponSkill = function(mob, target, skill)
    if skill:getID() == 1268 then -- Nuclear Waste
        mob:setLocalVar('nuclearWasteFollowupPending', 1)
    end
end

entity.onMobDeath = function(mob, player, optParams)
    if player then
        player:addTitle(xi.title.TEMENOS_LIBERATOR)
    end
end

return entity
