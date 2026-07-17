-----------------------------------
-- Area: Temenos
--  Mob: Aern's Elemental
-----------------------------------
-- Independent packet captures contain Dark, Light, Water, Fire, and Air
-- signatures across this reused pet entity.  Historical Aern references add
-- Thunder and exclude Earth and Ice.  Exact retail weights remain a
-- statistical evidence target.
local profiles =
{
    { element = 1, model = 15, spellList = 65039 }, -- Dark
    { element = 7, model = 14, spellList = 65027 }, -- Light
    { element = 8, model = 12, spellList = 65024 }, -- Water
    { element = 2, model = 8,  spellList = 65026 }, -- Fire
    { element = 6, model = 13, spellList = 65025 }, -- Thunder
    { element = 3, model = 10, spellList = 65021 }, -- Air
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
