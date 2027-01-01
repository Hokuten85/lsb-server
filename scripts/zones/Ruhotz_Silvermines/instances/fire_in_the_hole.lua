-- Evidence: docs/retail-evidence/wotg.md#bastok-quests
-----------------------------------
-- Fire in the Hole
-- Wings of the Goddess Bastok quest 6
-- !instance 9301
--
-- Retail packet provenance: ffxi-retail-audit commit e65d42b, generated artifact
-- fd3fa91c86b5d1a25051a0dd8a53ab8d8c80a4095bef0ef24428d59ebe7da17f.
-- Community baseline: BG Wiki and FFXIclopedia's pre-2024 quest descriptions.
-----------------------------------
local ID = zones[xi.zone.RUHOTZ_SILVERMINES]
-----------------------------------
local quest = Quest:new(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.FIRE_IN_THE_HOLE)
local instanceObject = {}

local pathFlags = bit.bor(xi.path.flag.COORDS, xi.path.flag.SCRIPT)

-- These route vertices are successive incoming 0x00E positions from the retail
-- escort.  Combat displacement was removed from leg four; every stop retains the
-- packet-observed final coordinate.
local routes =
{
    {
        { 172.38, -0.73, -66.10 }, { 179.64, -0.48, -70.22 }, { 188.54, -0.59, -71.00 },
        { 192.40, -3.65, -64.41 }, { 195.97, -8.42, -70.72 }, { 200.12, -9.89, -63.13 },
        { 200.64, -14.36, -55.89 }, { 205.15, -18.99, -60.68 }, { 213.18, -20.58, -62.42 },
        { 220.76, -20.39, -59.81 }, { 228.79, -22.10, -59.22 }, { 237.15, -23.94, -59.17 },
        { 245.17, -24.13, -60.20 },
    },
    {
        { 253.85, -24.49, -59.09 }, { 262.15, -24.59, -61.60 }, { 271.36, -24.50, -61.68 },
        { 279.95, -24.28, -61.44 }, { 288.45, -24.55, -63.94 }, { 294.93, -24.60, -70.06 },
        { 299.05, -24.39, -77.96 }, { 299.28, -24.09, -86.19 }, { 303.00, -24.04, -94.22 },
        { 310.15, -24.39, -98.11 }, { 318.64, -24.33, -99.19 }, { 327.23, -24.28, -99.21 },
        { 334.11, -24.37, -94.91 }, { 338.83, -24.37, -87.92 }, { 339.47, -24.38, -79.48 },
        { 339.40, -24.38, -71.27 }, { 339.22, -24.38, -64.31 },
    },
    {
        { 339.85, -24.37, -53.59 }, { 339.65, -24.33, -45.34 }, { 339.45, -24.17, -36.82 },
        { 338.68, -23.99, -28.34 }, { 333.48, -24.25, -21.56 }, { 325.65, -24.34, -19.60 },
        { 317.06, -24.36, -19.58 }, { 309.67, -24.19, -22.88 }, { 303.74, -24.29, -16.89 },
        { 305.02, -24.47, -8.44 }, { 299.27, -24.35, -2.79 }, { 298.28, -24.36, 5.64 },
        { 293.07, -24.76, 12.10 }, { 288.25, -24.39, 19.40 }, { 280.49, -24.25, 20.59 },
    },
    {
        { 270.15, -24.39, 19.09 }, { 262.42, -24.32, 15.10 }, { 256.42, -24.29, 5.16 },
        { 256.24, -24.33, -3.08 }, { 251.82, -24.81, -10.71 }, { 246.15, -24.48, -17.37 },
        { 237.88, -24.11, -19.18 }, { 231.74, -20.84, -23.19 }, { 229.11, -17.25, -30.49 },
        { 224.80, -15.01, -37.65 }, { 218.16, -14.55, -43.44 }, { 214.85, -14.54, -51.04 },
        { 212.93, -14.40, -59.35 },
    },
    {
        { 209.63, -14.55, -67.80 }, { 213.26, -14.30, -76.12 }, { 220.68, -13.97, -79.35 },
        { 227.56, -15.92, -84.44 }, { 229.90, -19.17, -91.96 }, { 234.65, -23.15, -97.73 },
        { 242.69, -24.22, -98.86 }, { 250.54, -24.37, -101.23 }, { 257.38, -24.31, -106.27 },
        { 259.32, -24.34, -114.28 }, { 259.36, -23.43, -122.43 }, { 257.20, -20.73, -130.19 },
        { 251.68, -18.79, -135.90 }, { 244.01, -16.99, -138.60 }, { 235.61, -16.31, -139.59 },
        { 227.29, -16.31, -142.54 }, { 219.88, -15.72, -145.03 },
    },
    {
        { 219.52, -16.06, -154.85 }, { 219.36, -16.30, -163.05 },
        { 219.55, -16.20, -171.58 }, { 219.71, -16.08, -173.49 },
    },
}

-- Suffix is relative to Ancient Quadav 17158221.  Positions, rotations, entity
-- IDs and levels are exact 0x00E observations.  The repeated entity IDs are
-- intentionally recycled between stops, matching retail.
local phases =
{
    {
        stopMessage = ID.text.FIRE_STOP_1,
        clearMessage = ID.text.FIRE_CLEAR_1,
        waves =
        {
            {
                { 4, 288.47, -24.21, -61.98, 124 }, { 1, 288.25, -24.33, -63.47, 138 },
                { 3, 292.09, -24.72, -68.51, 163 }, { 2, 292.50, -24.88, -69.51, 154 },
                { 0, 292.71, -24.86, -69.13, 158 },
            },
        },
    },
    {
        stopMessage = ID.text.FIRE_STOP_2,
        clearMessage = ID.text.FIRE_CLEAR_2,
        waves =
        {
            {
                { 2, 335.32, -24.36, -94.67, 216 }, { 1, 339.93, -24.38, -77.04, 179 },
                { 0, 340.13, -24.41, -82.82, 177 },
            },
        },
    },
    {
        stopMessage = ID.text.FIRE_STOP_3,
        clearMessage = ID.text.FIRE_CLEAR_3,
        waves =
        {
            {
                { 6, 309.31, -24.94, -11.73, 0 }, { 4, 299.10, -24.37, -8.74, 174 },
                { 1, 257.76, -24.25, -5.76, 177 }, { 2, 306.36, -24.30, -18.38, 141 },
                { 0, 304.99, -24.36, -15.74, 191 }, { 3, 254.35, -24.56, -8.35, 220 },
                { 5, 252.10, -24.69, -12.18, 218 },
            },
        },
    },
    {
        stopMessage = ID.text.FIRE_STOP_4,
        clearMessage = ID.text.FIRE_CLEAR_4,
        waves =
        {
            {
                { 3, 219.99, -14.01, -80.15, 129 }, { 2, 224.57, -14.94, -38.47, 100 },
                { 1, 212.55, -14.60, -80.32, 165 }, { 0, 219.82, -14.31, -39.81, 133 },
            },
            {
                { 8, 227.97, -15.66, -35.64, 94 }, { 7, 215.98, -14.60, -84.71, 163 },
                { 6, 220.04, -14.27, -40.08, 119 }, { 5, 217.10, -14.17, -80.26, 117 },
            },
        },
    },
    {
        stopMessage = ID.text.FIRE_STOP_5,
        clearMessage = ID.text.FIRE_CLEAR_5,
        waves =
        {
            {
                { 2, 225.11, -16.23, -183.74, 179 }, { 0, 224.93, -16.19, -183.75, 193 },
                { 1, 224.36, -16.17, -183.62, 210 },
            },
            {
                { 8, 223.70, -16.14, -187.21, 210 }, { 7, 222.93, -16.25, -175.83, 147 },
                { 6, 219.28, -16.12, -174.72, 190 }, { 5, 219.38, -16.13, -175.33, 181 },
            },
            {
                { 14, 214.89, -16.22, -181.25, 203 }, { 13, 215.08, -16.22, -180.74, 198 },
                { 12, 222.63, -16.00, -188.12, 221 }, { 11, 218.11, -16.27, -176.55, 223 },
                { 10, 214.11, -16.21, -180.17, 203 },
            },
        },
    },
}

local function isQuestAttempt(player)
    return
        player:getQuestStatus(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.FIRE_IN_THE_HOLE) == xi.questStatus.QUEST_ACCEPTED and
        quest:getVar(player, 'Prog') == 1 and
        player:hasKeyItem(xi.keyItem.SILVERMINE_KEY)
end

local function hasRequirements(player)
    -- Completed characters may assist without consuming another key; this is the
    -- documented community behavior.  The accepted-at-Prog-1/key path is enforced
    -- mechanically so an interrupted attempt cannot bypass key reissue.
    return isQuestAttempt(player) or
        player:hasCompletedQuest(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.FIRE_IN_THE_HOLE)
end

local function showAdelheidText(instance, messageId)
    local adelheid = GetMobByID(ID.mob.FIRE_ADELHEID, instance)
    if adelheid then
        for _, player in ipairs(instance:getChars()) do
            player:showText(adelheid, messageId)
        end
    end
end

local function cleanupEnemies(instance)
    for offset = 0, 14 do
        if offset ~= 9 then
            local mob = GetMobByID(ID.mob.FIRE_QUADAV_OFFSET + offset, instance)
            if mob then
                mob:setRespawnTime(0)
                DespawnMob(mob:getID(), instance)
            end
        end
    end
end

local function configureEnemy(mob, adelheid)
    mob:setRespawnTime(0)
    mob:setMobMod(xi.mobMod.NO_DROPS, 1)
    mob:setMobMod(xi.mobMod.EXP_BONUS, -100)
    mob:setMobMod(xi.mobMod.GIL_MAX, -1)
    mob:setAggressive(true)
    mob:setIsAggroable(true)
    mob:updateEnmity(adelheid)
end

local function spawnWave(instance, wave)
    local adelheid = GetMobByID(ID.mob.FIRE_ADELHEID, instance)
    if not adelheid or adelheid:isDead() then
        return
    end

    for _, spawn in ipairs(wave) do
        local mob = GetMobByID(ID.mob.FIRE_QUADAV_OFFSET + spawn[1], instance)
        if mob then
            mob:setRespawnTime(0)
            DespawnMob(mob:getID(), instance)
            mob:setSpawn(spawn[2], spawn[3], spawn[4], spawn[5])
            SpawnMob(mob:getID(), instance)
            configureEnemy(mob, adelheid)
        end
    end
end

local function allEnemiesDefeated(instance)
    for offset = 0, 14 do
        if offset ~= 9 then
            local mob = GetMobByID(ID.mob.FIRE_QUADAV_OFFSET + offset, instance)
            if mob and mob:isSpawned() and mob:isAlive() then
                return false
            end
        end
    end

    return true
end

local function beginLeg(instance, leg)
    local adelheid = GetMobByID(ID.mob.FIRE_ADELHEID, instance)
    if adelheid and adelheid:isAlive() then
        instance:setLocalVar('fireMode', leg == 6 and 3 or 1)
        -- Enemy enmity can leave an allied mob in ENGAGED state for a tick after a
        -- wave dies.  Adelheid has no retail-observed attacks; normalize her back
        -- to escort state before applying the next packet-derived route.
        adelheid:disengage()
        adelheid:setStatus(xi.status.NORMAL)
        adelheid:pathThrough(routes[leg], pathFlags)
    end
end

local function beginPhase(instance, phaseNumber, elapsed)
    local phase = phases[phaseNumber]
    instance:setLocalVar('fireMode', 2)
    instance:setLocalVar('firePhase', phaseNumber)
    instance:setLocalVar('fireWave', 1)
    instance:setLocalVar('fireWaveStartedAt', elapsed)
    instance:setLocalVar('fireNextWaveAt', 0)
    showAdelheidText(instance, phase.stopMessage)
    cleanupEnemies(instance)
    spawnWave(instance, phase.waves[1])
end

local function failInstance(instance)
    if not instance:failed() and not instance:completed() then
        instance:fail()
    end
end

instanceObject.registryRequirements = function(player)
    return hasRequirements(player)
end

instanceObject.entryRequirements = function(player)
    return hasRequirements(player)
end

instanceObject.onInstanceCreated = function(instance)
    local adelheid = GetMobByID(ID.mob.FIRE_ADELHEID, instance)
    local turret   = GetMobByID(ID.mob.FIRE_QUADAV_TURRET, instance)

    cleanupEnemies(instance)
    adelheid:setSpawn(166.000, -0.500, -60.000, 128)
    turret:setSpawn(220.464, -15.808, -178.445, 199)
    SpawnMob(ID.mob.FIRE_ADELHEID, instance)
    SpawnMob(ID.mob.FIRE_QUADAV_TURRET, instance)

    -- Incoming 0x00E identifies Adelheid as the level-70 allied target.  Across
    -- both success and failure she never attacks; enemies repeatedly target her.
    adelheid:setAllegiance(xi.allegiance.PLAYER)
    adelheid:setIsAggroable(true)
    adelheid:setAutoAttackEnabled(false)
    adelheid:setMagicCastingEnabled(false)
    adelheid:setMobAbilityEnabled(false)
    adelheid:setBaseSpeed(40)

    -- The turret is present at this exact position throughout the capture and is
    -- the destination, not a combat objective.  Community guides say it cannot be
    -- damaged; targetability itself remains an open lead for a future capture.
    turret:setRespawnTime(0)
    turret:setAggressive(false)
    turret:setMobMod(xi.mobMod.NO_MOVE, 1)
    turret:setAutoAttackEnabled(false)
    turret:setMagicCastingEnabled(false)
    turret:setMobAbilityEnabled(false)
    turret:setUnkillable(true)

    instance:setProgress(0)
    instance:setLocalVar('fireMode', 0)
    instance:setLocalVar('firePhase', 0)
    instance:setLocalVar('fireWave', 0)
    instance:setLocalVar('fireEscortRequested', 0)
end

instanceObject.onInstanceCreatedCallback = function(player, instance)
    if instance then
        xi.instance.onInstanceCreatedCallback(player, instance)
    else
        -- Exact retail rejected-entry event.  The following event-finish branch
        -- routes to the captured zone-88 0x00A destination instead of dereferencing
        -- a missing instance in the generic callback.
        player:setLocalVar('fireInTheHoleExit', 1)
        player:startEvent(10000, 400, 23, 2963, 0, 0, 0, 0, 0)
    end
end

instanceObject.afterInstanceRegister = function(player)
    -- Community documentation and the successful capture agree that buffs wear on
    -- entry.  Only the active quest owner consumes the Silvermine key/progresses.
    player:dispelAllStatusEffect()
    if isQuestAttempt(player) then
        player:delKeyItem(xi.keyItem.SILVERMINE_KEY)
        quest:setVar(player, 'Prog', 2)
    end
end

instanceObject.onInstanceTimeUpdate = function(instance, elapsed)
    if instance:failed() or instance:completed() then
        return
    end

    -- Progress callbacks do not receive elapsed time.  Persist the latest core
    -- instance clock so a stop reached between ticks starts its scheduler from the
    -- same monotonic source as the 30-minute deadline.
    instance:setLocalVar('fireElapsed', elapsed)

    local adelheid = GetMobByID(ID.mob.FIRE_ADELHEID, instance)
    if not adelheid then
        failInstance(instance)
        return
    elseif adelheid:isDead() then
        instance:setLocalVar('fireFailureCause', 1)
        failInstance(instance)
        return
    elseif elapsed >= 1800 then
        failInstance(instance)
        return
    end

    local mode = instance:getLocalVar('fireMode')
    if mode == 0 and instance:getLocalVar('fireEscortRequested') == 1 then
        showAdelheidText(instance, ID.text.FIRE_START_1)
        showAdelheidText(instance, ID.text.FIRE_START_2)
        instance:setLocalVar('firePhase', 1)
        beginLeg(instance, 1)
    elseif mode == 1 and not adelheid:isFollowingPath() then
        instance:setProgress(instance:getLocalVar('firePhase'))
    elseif mode == 3 and not adelheid:isFollowingPath() then
        instance:setProgress(6)
    elseif mode == 2 then
        local phaseNumber = instance:getLocalVar('firePhase')
        local waveNumber  = instance:getLocalVar('fireWave')
        local phase       = phases[phaseNumber]

        if waveNumber < #phase.waves then
            local nextWaveAt = instance:getLocalVar('fireNextWaveAt')
            if allEnemiesDefeated(instance) and nextWaveAt == 0 then
                -- One capture bounds the next-subwave scheduler: normally 3-4s
                -- after the prior wave clears, forcibly by about 30s if it survives.
                -- Use the conservative observed upper bounds until more runs refine
                -- the distributions; do not infer the unrelated 7511 message here.
                instance:setLocalVar('fireNextWaveAt', elapsed + 4)
            elseif
                (nextWaveAt > 0 and elapsed >= nextWaveAt) or
                elapsed >= instance:getLocalVar('fireWaveStartedAt') + 30
            then
                waveNumber = waveNumber + 1
                spawnWave(instance, phase.waves[waveNumber])
                instance:setLocalVar('fireWave', waveNumber)
                instance:setLocalVar('fireWaveStartedAt', elapsed)
                instance:setLocalVar('fireNextWaveAt', 0)
            end
        elseif allEnemiesDefeated(instance) then
            showAdelheidText(instance, phase.clearMessage)
            cleanupEnemies(instance)

            if phaseNumber < #phases then
                instance:setLocalVar('firePhase', phaseNumber + 1)
                beginLeg(instance, phaseNumber + 1)
            else
                beginLeg(instance, 6)
            end
        end
    end
end

instanceObject.onInstanceFailure = function(instance)
    -- Message 7512 was observed only when Adelheid died.  Timeout and other core
    -- failures must not inherit a packet behavior the corpus does not support.
    if instance:getLocalVar('fireFailureCause') == 1 then
        showAdelheidText(instance, ID.text.FIRE_ADELHEID_DEFEATED)
    end

    for _, player in ipairs(instance:getChars()) do
        -- Exact retail event 10000 failure payload.  Prog remains 2 so Solitary Ant
        -- can perform the existing key reissue/reset path after the player exits.
        player:setLocalVar('fireInTheHoleExit', 1)
        player:startEvent(10000, 500, -24375, 19974, 1675, 0, 0, 0, 0)
    end
end

instanceObject.onInstanceProgressUpdate = function(instance, progress)
    if progress >= 1 and progress <= #phases then
        beginPhase(instance, progress, instance:getLocalVar('fireElapsed'))
    elseif progress == 6 then
        instance:complete()
    end
end

instanceObject.onInstanceComplete = function(instance)
    for _, player in ipairs(instance:getChars()) do
        -- Exact retail event 10000 success payload.  Outcome-owned progression
        -- prevents the identical failure cutscene ID from accidentally succeeding.
        if
            player:getQuestStatus(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.FIRE_IN_THE_HOLE) == xi.questStatus.QUEST_ACCEPTED and
            quest:getVar(player, 'Prog') == 2
        then
            quest:setVar(player, 'Prog', 3)
        end

        player:setLocalVar('fireInTheHoleExit', 1)
        player:startEvent(10000, 300, -24498, 18895, 650, 0, 0, 0, 0)
    end
end

instanceObject.onEventFinish = function(player, csid, option, npc)
    if csid == 10000 and player:getLocalVar('fireInTheHoleExit') == 1 then
        -- Mark the instance callback as handled but leave an idempotent breadcrumb
        -- for the zone fallback during transition.  This also distinguishes an
        -- unhandled rejected-entry marker (1) from an instance outcome marker (2).
        player:setLocalVar('fireInTheHoleExit', 2)
        -- Exact zone-88 destination decoded from the retail 0x00A zone packet.
        player:setPos(-440.756, 39.899, 279.779, 47, xi.zone.NORTH_GUSTABERG_S)
    end
end

return instanceObject
