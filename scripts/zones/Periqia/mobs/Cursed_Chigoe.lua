-----------------------------------
-- Area: Periqia
-- Mob: Cursed Chigoe (Saving Private Ryaaf)
-----------------------------------
mixins = { require('scripts/mixins/families/chigoe') }

---@type TMobEntity
local entity = {}

local function configureMob(mob)
    -- BG Wiki/FFXIclopedia establish true sight/sound and Curse on melee hit.
    -- The complete audit capture does not estimate the proc rate, power, or
    -- duration, so the conventional 25%/50%/300s values below are an explicit
    -- provisional lead rather than packet-derived numbers.
    mob:setTrueDetection(true)
    mob:setMobMod(xi.mobMod.DETECTION, bit.bor(xi.detects.SIGHT, xi.detects.HEARING))
    mob:setMobMod(xi.mobMod.ADD_EFFECT, 1)
end

entity.onMobInitialize = configureMob
entity.onMobSpawn      = configureMob

entity.onAdditionalEffect = function(mob, target, damage)
    return xi.combat.action.executeAddEffectEnfeeblement(mob, target,
    {
        chance   = 25,
        effectId = xi.effect.CURSE_I,
        power    = 50,
        duration = 300,
    })
end

return entity
