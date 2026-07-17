-----------------------------------
-- Area: Temenos
--  Mob: Kindred's Elemental
-----------------------------------
-- Packet captures establish Dark magic on this pet.  The complete eligible
-- set comes from the historical Kindred elemental roster.  Exact retail
-- weights remain a statistical evidence target.
local profiles =
{
    { element = 1, model = 15, spellList = 65039 }, -- Dark
    { element = 5, model = 9,  spellList = 65023 }, -- Ice
    { element = 6, model = 13, spellList = 65025 }, -- Thunder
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
