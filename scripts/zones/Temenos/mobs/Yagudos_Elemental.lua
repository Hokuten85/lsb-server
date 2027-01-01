-----------------------------------
-- Area: Temenos
--  Mob: Yagudo's Elemental
-----------------------------------
-- Current Temenos also binds this name. Only attach legacy behavior
-- when the optional module bootstrap has explicitly enabled it.
if not xi or not xi.legacyLimbus or xi.legacyLimbus.enabled ~= true then
    return {}
end

-- Packet captures contain separate Air, Fire, and Earth spell clusters for
-- this reused pet entity.  Historical community references independently
-- identify those as the three elements summoned by Yagudo.  Exact retail
-- weights are not established, so each eligible element is provisionally
-- equiprobable pending more model-bearing summon captures.
local profiles =
{
    { element = 2, model = 8,  spellList = 4926 }, -- Fire
    { element = 3, model = 10, spellList = 4921 }, -- Air
    { element = 4, model = 11, spellList = 4922 }, -- Earth
}
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobSpawn = function(mob)
    local profile = utils.randomEntry(profiles)

    mob:setModelId(profile.model)
    mob:setSpellList(profile.spellList)
    mob:setLocalVar('legacyLimbusElement', profile.element)
end

return entity
