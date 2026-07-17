-----------------------------------
-- Area: Temenos
--  Mob: Yagudo's Elemental
-----------------------------------
-- Packet captures contain separate Air, Fire, and Earth spell clusters for
-- this reused pet entity.  Historical community references independently
-- identify those as the three elements summoned by Yagudo.  Exact retail
-- weights are not established, so each eligible element is provisionally
-- equiprobable pending more model-bearing summon captures.
local profiles =
{
    { element = 2, model = 8,  spellList = 65026 }, -- Fire
    { element = 3, model = 10, spellList = 65021 }, -- Air
    { element = 4, model = 11, spellList = 65022 }, -- Earth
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
