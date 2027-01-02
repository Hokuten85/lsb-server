-----------------------------------
-- Divine Favor
-- Family: Cait Sith
-- Description: Removes all erasable status effects from the user.
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    local effectCount = mob:eraseAllStatusEffect()

    if effectCount > 0 then
        skill:setMsg(xi.msg.basic.ACTOR_USES_WEAPON_SKILL_NUMBER_TARGET_EFFECTS_DISAPPEAR)
    else
        skill:setMsg(xi.msg.basic.SKILL_NO_EFFECT)
    end

    return effectCount
end

return mobskillObject
