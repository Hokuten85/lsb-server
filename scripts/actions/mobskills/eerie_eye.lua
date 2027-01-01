-----------------------------------
-- Eerie Eye
-- Family: Cait Sith
-- Description: Gaze attack that attempts to inflict Silence and Amnesia.
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    -- Both effects and the gaze requirement are documented by the pinned page:
    -- https://ffxiclopedia.fandom.com/wiki/Cait_Sith_Ceithir?oldid=1715884
    -- A 2021-01-06 historical action capture confirms skill 2450/animation 1688,
    -- including SKILL_ENFEEB (message 243) with Amnesia and SKILL_NO_EFFECT (189).
    -- The 30-second Light-based Silence, 10-second Fire-based Amnesia, and CHR
    -- resistance model are inherited from the existing player-pet implementation
    -- and remain capture leads.
    if
        not target:isFacing(mob) or
        not mob:isInfront(target)
    then
        skill:setMsg(xi.msg.basic.SKILL_NO_EFFECT)
        return xi.effect.NONE
    end

    local bonus = mob:getStat(xi.mod.CHR) - target:getStat(xi.mod.CHR) - 10

    local function attemptEffect(effect, element, duration)
        if not target:canGainStatusEffect(effect, 1) then
            return xi.msg.basic.SKILL_NO_EFFECT
        elseif
            xi.data.statusEffect.isTargetImmune(target, effect, element) or
            xi.data.statusEffect.isTargetResistant(mob, target, effect) or
            xi.data.statusEffect.isEffectNullified(target, effect, 0)
        then
            return xi.msg.basic.SKILL_MISS
        end

        local resistRate = xi.combat.magicHitRate.calculateResistRate(
            mob,
            target,
            0,
            xi.skill.ENFEEBLING_MAGIC,
            0,
            element,
            0,
            0,
            bonus)

        if
            resistRate >= 0.5 and
            target:addStatusEffect(effect, { power = 1, duration = math.floor(duration * resistRate), origin = mob })
        then
            return xi.msg.basic.SKILL_ENFEEB_IS
        end

        return xi.msg.basic.SKILL_MISS
    end

    local silenceResult = attemptEffect(xi.effect.SILENCE, xi.element.LIGHT, 30)
    local amnesiaResult = attemptEffect(xi.effect.AMNESIA, xi.element.FIRE, 10)

    if amnesiaResult == xi.msg.basic.SKILL_ENFEEB_IS then
        skill:setMsg(xi.msg.basic.SKILL_ENFEEB)
        return xi.effect.AMNESIA
    elseif silenceResult == xi.msg.basic.SKILL_ENFEEB_IS then
        skill:setMsg(xi.msg.basic.SKILL_ENFEEB)
        return xi.effect.SILENCE
    elseif
        silenceResult == xi.msg.basic.SKILL_MISS or
        amnesiaResult == xi.msg.basic.SKILL_MISS
    then
        skill:setMsg(xi.msg.basic.SKILL_MISS)
    else
        skill:setMsg(xi.msg.basic.SKILL_NO_EFFECT)
    end

    return xi.effect.NONE
end

return mobskillObject
