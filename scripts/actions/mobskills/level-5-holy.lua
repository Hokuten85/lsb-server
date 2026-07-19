-----------------------------------
-- Level 5 Holy
-- Family: Cait Sith
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    local power = 5

    -- Evidence and provisional formula scope: see level-1-holy.lua.  The pinned
    -- source is https://ffxiclopedia.fandom.com/wiki/Level_%3F_Holy?oldid=1505307.
    if target:getMainLvl() % power ~= 0 then
        skill:setMsg(xi.msg.basic.SKILL_NO_EFFECT)
        return 0
    end

    local params =
    {
        baseDamage       = mob:getMainLvl(),
        fTP              = { power, power, power },
        element          = xi.element.LIGHT,
        attackType       = xi.attackType.MAGICAL,
        damageType       = xi.damageType.LIGHT,
        shadowBehavior   = xi.mobskills.shadowBehavior.NUMSHADOWS_1,
        dStatMultiplier  = 1.5,
        dStatAttackerMod = xi.mod.MND,
        dStatDefenderMod = xi.mod.MND,
    }

    local info = xi.mobskills.mobMagicalMove(mob, target, skill, action, params)

    if xi.mobskills.processDamage(mob, target, skill, action, info) then
        target:takeDamage(info.damage, mob, info.attackType, info.damageType)
    end

    return info.damage
end

return mobskillObject
