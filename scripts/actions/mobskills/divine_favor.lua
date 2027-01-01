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
    -- Full Erase is documented by the pinned Cait Sith Ceithir page:
    -- https://ffxiclopedia.fandom.com/wiki/Cait_Sith_Ceithir?oldid=1715884
    -- Historical 2021-02-22 action captures confirm skill 2451/animation 1689:
    -- no removable effects use message 189, while 3- and 4-effect removals use
    -- message 405 with the removed count.
    local effectCount = mob:eraseAllStatusEffect()

    if effectCount > 0 then
        skill:setMsg(xi.msg.basic.ACTOR_USES_WEAPON_SKILL_NUMBER_TARGET_EFFECTS_DISAPPEAR)
    else
        skill:setMsg(xi.msg.basic.SKILL_NO_EFFECT)
    end

    return effectCount
end

return mobskillObject
