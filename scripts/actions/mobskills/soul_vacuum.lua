-----------------------------------
-- Soul Vacuum
-- Reduces all seven base attributes to 1 for targets in range.
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

local attributes =
{
    { xi.effect.STR_DOWN, xi.mod.STR, 'soulVacuumStr' },
    { xi.effect.DEX_DOWN, xi.mod.DEX, 'soulVacuumDex' },
    { xi.effect.VIT_DOWN, xi.mod.VIT, 'soulVacuumVit' },
    { xi.effect.AGI_DOWN, xi.mod.AGI, 'soulVacuumAgi' },
    { xi.effect.INT_DOWN, xi.mod.INT, 'soulVacuumInt' },
    { xi.effect.MND_DOWN, xi.mod.MND, 'soulVacuumMnd' },
    { xi.effect.CHR_DOWN, xi.mod.CHR, 'soulVacuumChr' },
}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 0
end

local function drainAttributes(mob, target)
    for _, attribute in ipairs(attributes) do
        local effectId = attribute[1]
        local statId   = attribute[2]
        local drainVar = attribute[3]

        target:delStatusEffect(effectId)
        local power = math.max(0, target:getStat(statId) - 1)
        if power > 0 then
            target:addStatusEffect(effectId, { power = power, duration = 60, origin = mob })
        end

        mob:setLocalVar(drainVar, mob:getLocalVar(drainVar) + power)
    end
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    drainAttributes(mob, target)

    -- Mission-24 incoming 0x028 results return value 7 for every target: this is
    -- the number of attributes drained, not seven stat points.  The primary target
    -- uses message 369 and each secondary AoE target uses packet message 403.
    if target:getID() == action:getPrimaryTargetID() then
        skill:setMsg(xi.msg.basic.ATTR_DRAINED)

        -- The captured target order is player, party/trusts, then Lilisette.  She is
        -- not a party entity, so append her to the already-built target-centered AoE.
        local lilisetteId = mob:getLocalVar('soulVacuumLilisetteId')
        local lilisette   = GetMobByID(lilisetteId, mob:getInstance())
        if
            lilisette and
            lilisette:isAlive() and
            mob:checkDistance(lilisette) <= 25 and
            action:addAdditionalTarget(lilisetteId)
        then
            drainAttributes(mob, lilisette)
            action:setAnimation(lilisetteId, action:getAnimation(target:getID()))
            action:resolution(lilisetteId, xi.action.resolution.HIT)
            action:param(lilisetteId, 7)
            action:messageID(lilisetteId, xi.msg.basic.NUMBER_TARGET_ATTRIBUTES_DRAINED)
        end
    else
        skill:setMsg(xi.msg.basic.NUMBER_TARGET_ATTRIBUTES_DRAINED)
    end

    return 7
end

return mobskillObject
