-----------------------------------
-- Vivifying Waltz
-- Restores Lilisette's HP.
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    if mob:getHP() == mob:getMaxHP() then
        return 1
    end

    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    -- Community sources establish healing but not its exact formula.  A 25% max-HP
    -- recovery keeps the ally functional while the lead remains open for captures.
    local amount = math.min(math.floor(mob:getMaxHP() * 0.25), mob:getMaxHP() - mob:getHP())

    mob:addHP(amount)
    skill:setMsg(xi.msg.basic.USES_SKILL_RECOVERS_HP_AREA_OF_EFFECT)

    return amount
end

return mobskillObject
