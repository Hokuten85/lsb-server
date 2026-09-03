-----------------------------------
-- Rousing Samba
-- Greatly increases Lilisette's critical-hit rate.
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    -- POTENCY is LSB's critical-hit-rate status.  FFXIclopedia establishes a
    -- self-only substantial increase; 50% for 60 seconds is provisional.  The one
    -- retained retail finish returns value 232 and generic-use message 101 exactly.
    mob:delStatusEffect(xi.effect.POTENCY)
    mob:addStatusEffect(xi.effect.POTENCY, { duration = 60, origin = mob, subPower = 50 })
    skill:setMsg(xi.msg.basic.USES)

    return xi.effect.NA
end

return mobskillObject
