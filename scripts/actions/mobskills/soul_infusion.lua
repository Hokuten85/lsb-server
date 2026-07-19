-----------------------------------
-- Soul Infusion
-- Bestows the attributes accumulated by Soul Vacuum.
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

local attributes =
{
    { xi.effect.STR_BOOST, 'soulVacuumStr' },
    { xi.effect.DEX_BOOST, 'soulVacuumDex' },
    { xi.effect.VIT_BOOST, 'soulVacuumVit' },
    { xi.effect.AGI_BOOST, 'soulVacuumAgi' },
    { xi.effect.INT_BOOST, 'soulVacuumInt' },
    { xi.effect.MND_BOOST, 'soulVacuumMnd' },
    { xi.effect.CHR_BOOST, 'soulVacuumChr' },
}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 0
end

local function infuseAttributes(mob, target)
    for _, attribute in ipairs(attributes) do
        local effectId = attribute[1]
        local power    = mob:getLocalVar(attribute[2])

        target:delStatusEffect(effectId)
        if power > 0 then
            target:addStatusEffect(effectId, { power = power, duration = 60, origin = mob })
        end
    end
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    infuseAttributes(mob, target)

    -- Retail finishes with Atomos as primary and Cait Sith as the second target.
    -- The latter is not in a mob party, so make the additional action target explicit.
    if target:getID() == mob:getID() then
        local caitSithId = mob:getLocalVar('soulInfusionCaitSithId')
        local caitSith   = GetMobByID(caitSithId, mob:getInstance())
        if
            caitSith and
            caitSith:isAlive() and
            mob:checkDistance(caitSith) <= 25 and
            action:addAdditionalTarget(caitSithId)
        then
            infuseAttributes(mob, caitSith)
            action:setAnimation(caitSithId, action:getAnimation(target:getID()))
            action:resolution(caitSithId, xi.action.resolution.HIT)
            action:param(caitSithId, 0)
            action:messageID(caitSithId, xi.msg.basic.STATUS_BOOST_2)
        end
    end

    -- Captured Soul Infusion targets both Atomos and Cait Sith, returns zero, and
    -- uses message 365.  The wiki identifies the duration as approximately one minute.
    skill:setMsg(xi.msg.basic.STATUS_BOOST_2)

    return 0
end

return mobskillObject
