-----------------------------------
-- Mewing Lullaby
-- Family: Cait Sith
-- Description: Resets TP and attempts to inflict Sleep in an area of effect.
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    -- The two effects are documented by the pinned Cait Sith Ceithir page:
    -- https://ffxiclopedia.fandom.com/wiki/Cait_Sith_Ceithir?oldid=1715884
    -- A 2021-01-06 historical action capture confirms skill 2449/animation 1687
    -- returns TP_REDUCED (message 362) with value zero.  Retail reports TP reset as
    -- the primary result, so the secondary Sleep must not replace that action message.
    target:setTP(0)

    if
        not xi.data.statusEffect.isTargetImmune(target, xi.effect.SLEEP_I, xi.element.LIGHT) and
        not xi.data.statusEffect.isTargetResistant(mob, target, xi.effect.SLEEP_I) and
        not xi.data.statusEffect.isEffectNullified(target, xi.effect.SLEEP_I, 0) and
        not target:hasStatusEffect(xi.effect.SLEEP_I)
    then
        -- Duration and resist handling are inherited from the existing player-pet
        -- implementation.  They remain estimates until captures expose Sleep timing.
        local resistRate = xi.combat.magicHitRate.calculateResistRate(
            mob,
            target,
            0,
            0,
            0,
            xi.element.LIGHT,
            xi.mod.CHR,
            xi.effect.SLEEP_I,
            0)

        if resistRate >= 0.5 then
            target:addStatusEffect(xi.effect.SLEEP_I, { power = 1, duration = math.floor(90 * resistRate), origin = mob })
        end
    end

    skill:setMsg(xi.msg.basic.TP_REDUCED)

    return 0
end

return mobskillObject
