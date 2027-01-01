-- Evidence: docs/retail-evidence/assault.md#wamoura-farm-raid
-----------------------------------
-- Area: Lebros Cavern (Wamoura Farm Raid)
--  Mob: Ranch Wamouracampa
-----------------------------------
mixins = { require('scripts/mixins/families/wamouracampa') }
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobSpawn = function(mob)
    mob:setLocalVar('usedEclosion', 0)
    mob:setLocalVar('objectiveCredited', 0)
    mob:setLocalVar('eclosionTime', 0)

    local instance = mob:getInstance()
    if not instance or instance:getName() ~= 'wamoura_farm_raid' then
        return
    end

    -- Only the Campa immediately preceding a Ranch Wamoura has a child.
    for _, childID in pairs(zones[mob:getZoneID()].mob.WAMOURA_OFFSET) do
        if mob:getID() + 1 == childID then
            mob:setLocalVar('eclosionTime', GetSystemTime() + math.randomInt(600, 1200))
            break
        end
    end
end

entity.onMobRoam = function(mob)
    local deadline = mob:getLocalVar('eclosionTime')
    if deadline ~= 0 and GetSystemTime() >= deadline then
        mob:useMobAbility(xi.mobSkill.ECLOSION, mob)
    end
end

entity.onMobWeaponSkill = function(mob, target, skill, action)
    if skill:getID() == xi.mobSkill.ECLOSION then
        -- The packet-backed Wamoura Farm Raid transition produces one child
        -- from one Campa actor.  Clear the expired maturation deadline when the
        -- skill resolves so roam ticks during the observed +13s retirement
        -- window cannot schedule the same transformation a second time.
        mob:setLocalVar('eclosionTime', 0)
        mob:setLocalVar('usedEclosion', 1)
    end
end

entity.onMobDisengage = function(mob)
    if mob:getLocalVar('eclosionTime') ~= 0 then
        mob:setLocalVar('eclosionTime', GetSystemTime() + math.randomInt(600, 1200))
    end
end

entity.onMobDeath = function(mob, player, optParams)
    -- Objective credit is death-owned and once-only.  Instance cleanup also
    -- invokes despawn callbacks, while packet-observed Eclosion replaces this
    -- actor with a child that owns the same single objective identity.
    if
        mob:getLocalVar('usedEclosion') ~= 0 or
        mob:getLocalVar('objectiveCredited') ~= 0
    then
        return
    end

    local instance = mob:getInstance()
    if not instance then
        return
    end

    mob:setLocalVar('objectiveCredited', 1)
    instance:setProgress(instance:getProgress() + 1)
end

return entity
