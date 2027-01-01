-----------------------------------
-- Sensual Dance
-- Buffs Lilisette's attack and magic attack while lowering both on nearby foes.
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    -- Both captured executions start on Cait Sith, return Attack Down (147) first,
    -- then Attack Boost (91) for each trust and the player.  Action message zero is
    -- also exact; one player-side buff was rejected with no-effect message 283.
    local power    = 20
    local duration = 45

    xi.mobskills.mobStatusEffectMove(mob, target, xi.effect.ATTACK_DOWN, power, 0, duration)
    xi.mobskills.mobStatusEffectMove(mob, target, xi.effect.MAGIC_ATK_DOWN, power, 0, duration)
    skill:setMsg(xi.msg.basic.NONE)

    -- The wiki supplies the paired magic-attack effects.  Power remains provisional;
    -- one observed wear-off places the duration near 45 seconds, not an exact bound.
    mob:delStatusEffect(xi.effect.ATTACK_BOOST)
    mob:delStatusEffect(xi.effect.MAGIC_ATK_BOOST)
    mob:addStatusEffect(xi.effect.ATTACK_BOOST, { power = power, duration = duration, origin = mob })
    mob:addStatusEffect(xi.effect.MAGIC_ATK_BOOST, { power = power, duration = duration, origin = mob })

    local seen = {}
    for _, player in ipairs(mob:getInstance():getChars()) do
        for _, ally in ipairs(player:getPartyWithTrusts()) do
            local allyId = ally:getID()
            if
                not seen[allyId] and
                mob:checkDistance(ally) <= 25 and
                action:addAdditionalTarget(allyId)
            then
                seen[allyId] = true
                local applied = ally:addStatusEffect(
                    xi.effect.ATTACK_BOOST,
                    { power = power, duration = duration, origin = mob }
                )

                ally:addStatusEffect(xi.effect.MAGIC_ATK_BOOST, { power = power, duration = duration, origin = mob })
                action:setAnimation(allyId, action:getAnimation(target:getID()))
                action:resolution(allyId, applied and xi.action.resolution.HIT or xi.action.resolution.MISS)
                action:param(allyId, applied and xi.effect.ATTACK_BOOST or 0)
                action:messageID(allyId, applied and xi.msg.basic.NONE or xi.msg.basic.NO_EFFECT)
            end
        end
    end

    return xi.effect.ATTACK_DOWN
end

return mobskillObject
