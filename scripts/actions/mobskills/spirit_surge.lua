-----------------------------------
-- Spirit Surge (mob action 1893)
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return mob:getPet() and 0 or 1
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    local pet        = mob:getPet()
    local petTP      = pet:getTP()
    local petHP      = pet:getHP()
    local maxHPBoost = math.floor(pet:getMaxHP() * 0.25)
    local strBoost   = 1 + math.floor(pet:getMainLvl() / 5)

    mob:addTP(petTP)
    pet:delTP(petTP)
    mob:despawnPet()
    mob:addStatusEffect(xi.effect.SPIRIT_SURGE, { power = maxHPBoost, duration = 60, origin = mob, subPower = strBoost })
    mob:addHP(petHP)
    skill:setMsg(xi.msg.basic.USES)

    return xi.effect.SPIRIT_SURGE
end

return mobskillObject
