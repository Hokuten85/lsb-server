-----------------------------------
-- Level 1 Holy
-- Family: Cait Sith
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    local power = 1

    -- The pinned Level ? Holy page proves Light-element AoE damage, roll-based
    -- scaling, and the target-level divisibility rule:
    -- https://ffxiclopedia.fandom.com/wiki/Level_%3F_Holy?oldid=1505307
    -- Exact Ceithir base damage, fTP, stat scaling, and shadow interaction have not
    -- been captured.  These parameters are provisional copies of the player-pet move.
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
