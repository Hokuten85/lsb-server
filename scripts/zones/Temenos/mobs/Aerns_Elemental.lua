-----------------------------------
-- Area: Temenos
--  Mob: Aern's Elemental
-----------------------------------
-- Independent packet captures contain Dark, Light, Water, Fire, Air, and
-- Earth signatures across this reused pet entity.  Earth is specific to the
-- Temenos evidence and contradicts the usual six-element Aern roster in
-- community references, so the direct capture takes precedence here.
-- Historical references add Thunder; exact retail weights remain a
-- statistical evidence target.
local profiles =
{
    { element = 1, model = 15, spellList = 4939 }, -- Dark
    { element = 7, model = 14, spellList = 4927 }, -- Light
    { element = 8, model = 12, spellList = 4924 }, -- Water
    { element = 2, model = 8,  spellList = 4926 }, -- Fire
    { element = 6, model = 13, spellList = 4925 }, -- Thunder
    { element = 3, model = 10, spellList = 4921 }, -- Air
    { element = 4, model = 11, spellList = 4922 }, -- Earth (packet-observed in Temenos)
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
