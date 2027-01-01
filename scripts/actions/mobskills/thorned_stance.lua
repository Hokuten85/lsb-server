-----------------------------------
-- Thorned Stance
-- Lilisette defense and magic-defense stance.
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    -- FFXIclopedia establishes both defensive effects but not power or duration.
    -- Use the existing Barrier Tusk baseline until packet/status timing narrows it.
    xi.mobskills.mobBuffMove(mob, xi.effect.MAGIC_DEF_BOOST, 30, 0, 90)
    skill:setMsg(xi.mobskills.mobBuffMove(mob, xi.effect.DEFENSE_BOOST, 30, 0, 90))

    return xi.effect.DEFENSE_BOOST
end

return mobskillObject
