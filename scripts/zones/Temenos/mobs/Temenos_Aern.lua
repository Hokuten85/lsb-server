-----------------------------------
-- Area: Temenos Northern Tower
--  Mob: Temenos Aern
-----------------------------------
-- Current Temenos also binds this name. Only attach legacy behavior
-- when the optional module bootstrap has explicitly enabled it.
if not xi or not xi.legacyLimbus or xi.legacyLimbus.enabled ~= true then
    return {}
end

mixins = { require('scripts/mixins/job_special') }
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobInitialize = function(mob)
    xi.pet.setMobPet(mob, 1, 'Aerns_Wynav')
    xi.pet.setMobPet(mob, 1, 'Aerns_Euvhi')
    xi.pet.setMobPet(mob, 1, 'Aerns_Elemental')
end

entity.onMobSpawn = function(mob)
    if mob:getMainJob() == xi.job.DRG then
        xi.mix.jobSpecial.config(mob, {
            specials =
            {
                { id = 1893 }, -- Spirit Surge; observed consistently on both DRG Aern entity IDs.
            },
        })
    end
end

entity.onMobDeath = function(mob, player, optParams)
end

return entity
