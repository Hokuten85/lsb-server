-----------------------------------
-- Regal Scratch
-- Family: Cait Sith
-- Description: Delivers a threefold attack.
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    local params = {}

    -- The single-target behavior is documented by the pinned Cait Sith Ceithir page:
    -- https://ffxiclopedia.fandom.com/wiki/Cait_Sith_Ceithir?oldid=1715884
    -- A 2021-01-06 historical action capture confirms skill 2448/animation 1686 and
    -- message 31 when shadows absorb the move.  Hit count and fTP below are the best
    -- current estimate from the existing player-pet handler, not packet-proven values.
    params.baseDamage        = mob:getWeaponDmg()
    params.numHits           = 3
    params.fTP               = { 3.00, 3.00, 3.00 }
    params.fTPSubsequentHits = { 1.00, 1.00, 1.00 }
    params.attackType        = xi.attackType.PHYSICAL
    params.damageType        = xi.damageType.SLASHING
    params.shadowBehavior    = xi.mobskills.shadowBehavior.NUMSHADOWS_3

    local info = xi.mobskills.mobPhysicalMove(mob, target, skill, action, params)

    if xi.mobskills.processDamage(mob, target, skill, action, info) then
        target:takeDamage(info.damage, mob, info.attackType, info.damageType)
    end

    return info.damage
end

return mobskillObject
