-- Evidence: docs/retail-evidence/wotg.md#mission-progression-and-encounters
-----------------------------------
-- A Nation on the Brink
-- Wings of the Goddess mission 14
-- !instance 8603
--
-- Retail packet/action source SHA-256:
-- c33ef97da0f8fc30ca7a10af8f3cd60d0044cc8d080df3d73be13b719e826d9b
-- Normalized observation source SHA-256:
-- fb0b512b692dfbca81324b3cdd99b66deca2313fa12e929afd7b370114d33286
--
-- Permanent community baseline:
-- https://www.bg-wiki.com/index.php?title=A_Nation_on_the_Brink&oldid=668354
-----------------------------------
local ID = zones[xi.zone.EVERBLOOM_HOLLOW]
-----------------------------------
local mission = Mission:new(xi.mission.log_id.WOTG, xi.mission.id.wotg.A_NATION_ON_THE_BRINK)
local instanceObject = {}

local allyCount       = 9
local enemyCount      = 30
local observedMarchSeconds = 132

-- NPC/entity packets establish the two five-enemy wings for each allied trio.
-- The permanent wiki independently supplies the same composition and ordering.
local wings =
{
    {
        allies = { 0, 3, 4 },
        first  = { 0, 1, 2, 3, 4 },
        second = { 15, 16, 17, 18, 19 },
    },
    {
        allies = { 1, 5, 6 },
        first  = { 5, 6, 7, 8, 9 },
        second = { 20, 21, 22, 23, 24 },
    },
    {
        allies = { 2, 7, 8 },
        first  = { 10, 11, 12, 13, 14 },
        second = { 25, 26, 27, 28, 29 },
    },
}

local function isActiveParticipant(player)
    return
        player:getCurrentMission(mission.areaId) == mission.missionId and
        player:getMissionStatus(mission.areaId) == 1 and
        player:hasKeyItem(xi.keyItem.UNDERPASS_HATCH_KEY)
end

local function groupIsDead(instance, offsets)
    for _, offset in ipairs(offsets) do
        local mob = GetMobByID(ID.mob.NATION_ENEMY_OFFSET + offset, instance)
        if mob and not mob:isDead() then
            return false
        end
    end

    return true
end

local function allWingEnemiesDead(instance)
    for offset = 0, enemyCount - 1 do
        local mob = GetMobByID(ID.mob.NATION_ENEMY_OFFSET + offset, instance)
        if mob and not mob:isDead() then
            return false
        end
    end

    return true
end

local function engageWing(instance, wing, enemyOffsets)
    local livingAllies = {}
    for _, offset in ipairs(wing.allies) do
        local ally = GetMobByID(ID.mob.NATION_ALLY_OFFSET + offset, instance)
        if ally and ally:isAlive() then
            table.insert(livingAllies, ally)
        end
    end

    if #livingAllies == 0 then
        return
    end

    -- Applying mutual enmity lets the navigation mesh produce the observed march
    -- without freezing speculative intermediate vertices from a single run.
    local allyIndex = 1
    for _, offset in ipairs(enemyOffsets) do
        local enemy = GetMobByID(ID.mob.NATION_ENEMY_OFFSET + offset, instance)
        if enemy and enemy:isAlive() then
            local ally = livingAllies[allyIndex]
            ally:updateEnmity(enemy)
            enemy:updateEnmity(ally)
            allyIndex = allyIndex % #livingAllies + 1
        end
    end
end

local function configureObjectiveMob(mob)
    -- The battlefield grants no normal monster rewards.  BG Wiki revision 668354
    -- supplies the all-enemy Sleep immunity; the capture did not exercise Sleep.
    mob:setMobMod(xi.mobMod.EXP_BONUS, -100)
    mob:setMobMod(xi.mobMod.NO_DROPS, 1)
    mob:addImmunity(xi.immunity.LIGHT_SLEEP)
    mob:addImmunity(xi.immunity.DARK_SLEEP)
end

instanceObject.registryRequirements = function(player)
    -- Six participants and the leader-key rule are permanent-wiki baseline.  The
    -- local entry capture was solo and mechanically proves only the leader key.
    return isActiveParticipant(player) and #player:getParty() <= 6
end

instanceObject.entryRequirements = function(player)
    -- Cleared helpers may accompany an active registrant without another key per
    -- the permanent wiki revision; active participants retain the normal key rule.
    return isActiveParticipant(player) or player:hasCompletedMission(mission.areaId, mission.missionId)
end

instanceObject.onInstanceCreated = function(instance)
    for offset = 0, allyCount - 1 do
        local ally = GetMobByID(ID.mob.NATION_ALLY_OFFSET + offset, instance)
        if ally then
            SpawnMob(ally:getID(), instance)
            ally:setAllegiance(xi.allegiance.PLAYER)
            ally:setMobMod(xi.mobMod.EXP_BONUS, -100)
            ally:setMobMod(xi.mobMod.NO_DROPS, 1)
        end
    end

    for offset = 0, enemyCount - 1 do
        local enemy = GetMobByID(ID.mob.NATION_ENEMY_OFFSET + offset, instance)
        if enemy then
            SpawnMob(enemy:getID(), instance)
            configureObjectiveMob(enemy)
        end
    end

    local boss = GetMobByID(ID.mob.NATION_BOSS, instance)
    if boss then
        -- Retail actor packets include Gwajboj at zone load, but the instance
        -- loader leaves him staged until all thirty troops are defeated below.
        configureObjectiveMob(boss)
    end

    local zazarg = GetMobByID(ID.mob.NATION_ALLY_OFFSET + 1, instance)
    if zazarg then
        zazarg:addListener('DEATH', 'NATION_ZAZARG_DEATH_TEXT', function(zazargArg)
            zazargArg:showText(zazargArg, ID.text.NATION_ZAZARG_DEFEATED)
        end)
    end

    instance:setLocalVar('nationBossSpawned', 0)
    instance:setLocalVar('nationMarchStarted', 0)
    for wingIndex = 1, #wings do
        instance:setLocalVar('nationWing' .. wingIndex .. 'Stage', 0)
    end
end

instanceObject.onInstanceCreatedCallback = function(player, instance)
    xi.instance.onInstanceCreatedCallback(player, instance)
end

instanceObject.afterInstanceRegister = function(player)
    if player:hasKeyItem(xi.keyItem.UNDERPASS_HATCH_KEY) then
        player:delKeyItem(xi.keyItem.UNDERPASS_HATCH_KEY)
    end
end

instanceObject.onInstanceTimeUpdate = function(instance, elapsed)
    local boss = GetMobByID(ID.mob.NATION_BOSS, instance)

    if instance:getLocalVar('nationBossSpawned') == 1 then
        if boss and boss:isDead() then
            instance:complete()
        end

        return
    end

    if allWingEnemiesDead(instance) then
        if boss then
            -- Spawn location/rotation are packet-observed and also live in SQL;
            -- setting them here protects the staged spawn from later home changes.
            boss:setSpawn(-148.652, 19.658, -81.048, 0)
            SpawnMob(ID.mob.NATION_BOSS, instance)
            configureObjectiveMob(boss)
            boss:showText(boss, ID.text.NATION_GWAJBOJ_APPEAR)

            local romaa = GetMobByID(ID.mob.NATION_ALLY_OFFSET + 2, instance)
            if romaa and romaa:isAlive() then
                romaa:showText(romaa, ID.text.NATION_ROMAA_BOSS)
            end

            for offset = 0, allyCount - 1 do
                local ally = GetMobByID(ID.mob.NATION_ALLY_OFFSET + offset, instance)
                if ally and ally:isAlive() then
                    ally:updateEnmity(boss)
                    boss:updateEnmity(ally)
                end
            end
        end

        instance:setLocalVar('nationBossSpawned', 1)
        return
    end

    -- Allied entities appeared at 20:35:38 and began their autonomous march at
    -- 20:37:50 in the retail run.  This exact 132-second sample is compatible with
    -- the wiki's approximate two-minute description and remains easy to refine.
    if elapsed < observedMarchSeconds then
        return
    end

    instance:setLocalVar('nationMarchStarted', 1)
    for wingIndex, wing in ipairs(wings) do
        if groupIsDead(instance, wing.first) then
            instance:setLocalVar('nationWing' .. wingIndex .. 'Stage', 2)
            engageWing(instance, wing, wing.second)
        else
            instance:setLocalVar('nationWing' .. wingIndex .. 'Stage', 1)
            engageWing(instance, wing, wing.first)
        end
    end
end

instanceObject.onInstanceFailure = function(instance)
    -- The local corpus does not contain a failure event/parameter tuple.  Preserve
    -- mission status for retry and return directly instead of fabricating event10000.
    for _, player in ipairs(instance:getChars()) do
        player:setPos(302.747, -1.000, -174.367, 31, xi.zone.BATALLIA_DOWNS_S)
    end
end

instanceObject.onInstanceProgressUpdate = function(instance, progress)
end

instanceObject.onInstanceComplete = function(instance)
    for _, player in ipairs(instance:getChars()) do
        if
            player:getCurrentMission(mission.areaId) == mission.missionId and
            player:getMissionStatus(mission.areaId) == 1
        then
            player:setMissionStatus(mission.areaId, 2)
        end

        -- Incoming 0x034 observation 18491 proves this success tuple.  Observation
        -- 18500 repeats the identical packet/sync and is treated as retransmission;
        -- the server intentionally emits one lifecycle event.
        player:startEvent(10000, 300, 1726187, 2963, 0, 0, 0, 0, 0)
    end
end

return instanceObject
