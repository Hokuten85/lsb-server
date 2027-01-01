-- Evidence: docs/retail-evidence/wotg.md#mission-progression-and-encounters
-----------------------------------
-- Distorter of Time
-- Wings of the Goddess mission 24
-- !instance 9302
--
-- Packet evidence: wotg-distorter-outcome-v1 and the mission-24 normalized
-- observation stream (source artifact 6d7fb117...).
-- Community baseline: BG Wiki oldid 731438 and the FFXIclopedia battlefield page.
-----------------------------------
local ID = zones[xi.zone.RUHOTZ_SILVERMINES]
-----------------------------------
local mission = Mission:new(xi.mission.log_id.WOTG, xi.mission.id.wotg.DISTORTER_OF_TIME)
local instanceObject = {}

local function hasRequirements(player)
    return
        player:getCurrentMission(xi.mission.log_id.WOTG) == xi.mission.id.wotg.DISTORTER_OF_TIME and
        player:hasKeyItem(xi.keyItem.UMBRA_BUG)
end

local function summonAtomos(instance)
    local atomos    = GetMobByID(ID.mob.DISTORTER_ATOMOS, instance)
    local caitSith  = GetMobByID(ID.mob.DISTORTER_CAIT_SITH, instance)
    local lilisette = GetMobByID(ID.mob.DISTORTER_LILISETTE, instance)

    if
        not atomos or
        not caitSith or
        not lilisette or
        caitSith:isDead() or
        lilisette:isDead()
    then
        return
    end

    -- Incoming 0x00E packets place every captured Atomos appearance here.  Atomos
    -- is an untargetable encounter actor; its only observed actions are 2458 then 2459.
    if atomos:getLocalVar('distorterAppearanceActive') == 1 then
        return
    end

    atomos:setSpawn(80.000, 0.500, 440.000, 32)
    if not atomos:isSpawned() then
        SpawnMob(ID.mob.DISTORTER_ATOMOS, instance)
        atomos:setAllegiance(xi.allegiance.MOB)
        -- Community descriptions treat Atomos as an encounter actor rather than an
        -- attackable objective.  Packet targeting was not exercised in this capture.
        atomos:setUntargetable(true)
        atomos:setUnkillable(true)
        atomos:setMobMod(xi.mobMod.NO_MOVE, 1)
    else
        -- Every later appearance clears the same two low state bits which retail
        -- asserts after the prior Soul Infusion.  Preserve all other entity flags.
        atomos:setMobFlags(bit.band(atomos:getMobFlags(), bit.bnot(0x06)))
    end

    atomos:setLocalVar('distorterAppearanceActive', 1)
    atomos:setLocalVar('soulVacuumLilisetteId', lilisette:getID())
    atomos:setLocalVar('soulInfusionCaitSithId', caitSith:getID())

    for _, drainVar in ipairs(
    {
        'soulVacuumStr',
        'soulVacuumDex',
        'soulVacuumVit',
        'soulVacuumAgi',
        'soulVacuumInt',
        'soulVacuumMnd',
        'soulVacuumChr',
    }) do
        atomos:setLocalVar(drainVar, 0)
    end

    -- All four packet-observed appearances start Vacuum four seconds after their
    -- first 0x00E state update.  Its primary action target is the local player;
    -- party/trust targets are supplied by the skill AoE and Lilisette is appended.
    atomos:timer(4000, function(atomosArg)
        local chars = instance:getChars()
        local primaryTarget = chars[1]
        if atomosArg:isAlive() and primaryTarget and lilisette:isAlive() then
            atomosArg:useMobAbility(xi.mobSkill.SOUL_VACUUM, primaryTarget)
        end
    end)

    -- Infusion starts exactly ten seconds after Vacuum in all four appearances;
    -- retail targets Atomos first and Cait Sith second.
    atomos:timer(14000, function(atomosArg)
        if atomosArg:isAlive() and caitSith:isAlive() then
            atomosArg:useMobAbility(xi.mobSkill.SOUL_INFUSION, atomosArg)
        end
    end)

    -- In all four appearances retail changes low general-flags byte 0x01 -> 0x07
    -- 10-11 seconds after Infusion.  It does not send a death, invisibility or
    -- despawn update, so retain the actor and reproduce the observed state change.
    atomos:timer(26000, function(atomosArg)
        if atomosArg:isSpawned() then
            atomosArg:setMobFlags(bit.bor(atomosArg:getMobFlags(), 0x06))
            atomosArg:setLocalVar('distorterAppearanceActive', 0)
        end
    end)
end

instanceObject.registryRequirements = function(player)
    return hasRequirements(player)
end

instanceObject.entryRequirements = function(player)
    return hasRequirements(player)
end

instanceObject.onInstanceCreated = function(instance)
    local lilisette = GetMobByID(ID.mob.DISTORTER_LILISETTE, instance)
    local caitSith  = GetMobByID(ID.mob.DISTORTER_CAIT_SITH, instance)

    -- These positions and rotations are exact incoming 0x00E observations repeated
    -- at the start of both the failed and successful retail attempts.
    lilisette:setSpawn(80.000, 0.500, 434.000, 176)
    caitSith:setSpawn(72.000, 0.500, 448.000, 32)
    SpawnMob(ID.mob.DISTORTER_LILISETTE, instance)
    SpawnMob(ID.mob.DISTORTER_CAIT_SITH, instance)
    lilisette:setAllegiance(xi.allegiance.PLAYER)
    caitSith:setAllegiance(xi.allegiance.MOB)
    -- Pool 609 is also used by Cait Sith Ceithir outside this battlefield.  Keep
    -- the packet-derived mission-24 spell list scoped to this instance.
    caitSith:setSpellList(570)

    instance:setLocalVar('combatStarted', 0)
    instance:setLocalVar('nextAtomos', 0)
end

instanceObject.onInstanceCreatedCallback = function(player, instance)
    xi.instance.onInstanceCreatedCallback(player, instance)
end

instanceObject.afterInstanceRegister = function(player)
    -- The community battlefield baseline says buffs wear on entry.
    player:dispelAllStatusEffect()
    player:delKeyItem(xi.keyItem.UMBRA_BUG)
end

instanceObject.onInstanceTimeUpdate = function(instance, elapsed)
    -- The instance core passes elapsed as whole seconds; entity:timer() above uses milliseconds.
    local lilisette = GetMobByID(ID.mob.DISTORTER_LILISETTE, instance)
    local caitSith  = GetMobByID(ID.mob.DISTORTER_CAIT_SITH, instance)

    if not lilisette or not caitSith then
        return
    end

    -- The documented fail condition is Lilisette's death; Cait Sith's death is the
    -- objective.  Keep those server-owned predicates separate from exit event 10000.
    if lilisette:isDead() then
        instance:fail()
        return
    elseif caitSith:isDead() then
        instance:complete()
        return
    end

    local combatStarted = instance:getLocalVar('combatStarted')
    if combatStarted == 0 then
        -- Community observations put autonomous engagement at roughly 2m30s.  If a
        -- player engages sooner, Lilisette joins on the next one-second instance tick.
        if
            caitSith:isEngaged() or
            elapsed >= 150
        then
            lilisette:updateEnmity(caitSith)
            caitSith:updateEnmity(lilisette)
            instance:setLocalVar('combatStarted', elapsed)

            -- Captured first-vacuum delays differ materially (about 29s and 146s),
            -- so the provisional scheduler samples that observed interval instead of
            -- freezing a false exact timer.  Further runs should refine this lead.
            instance:setLocalVar('nextAtomos', elapsed + math.randomInt(29, 146))
        end
    else
        if not lilisette:isEngaged() then
            lilisette:updateEnmity(caitSith)
        end

        local nextAtomos = instance:getLocalVar('nextAtomos')
        if nextAtomos > 0 and elapsed >= nextAtomos then
            summonAtomos(instance)

            -- The full failed attempt supplies two repeat intervals (173s and 139s).
            -- Treat this as a bounded provisional range until the corpus grows.
            instance:setLocalVar('nextAtomos', elapsed + math.randomInt(139, 173))
        end
    end
end

instanceObject.onInstanceFailure = function(instance)
    for _, player in ipairs(instance:getChars()) do
        -- Event 10000 code 500 is packet-proven failure.  Retry acquisition is limited
        -- to the following Vana'diel day by both the capture ordering and wiki baseline.
        mission:setVar(player, 'Timer', VanadielUniqueDay() + 1)
        player:startEvent(10000, 500, 2147483647, 6, 3, 0, 0, 0, 0)
    end
end

instanceObject.onInstanceProgressUpdate = function(instance, progress)
end

instanceObject.onInstanceComplete = function(instance)
    for _, player in ipairs(instance:getChars()) do
        -- Event 10000 code 300 is packet-proven success.  Status is mutated here,
        -- never in the shared event-finish handler used by both outcomes.
        mission:setVar(player, 'Status', 1)
        player:startEvent(10000, 300, 2147483647, 6, 3, 0, 0, 0, 0)
    end
end

return instanceObject
