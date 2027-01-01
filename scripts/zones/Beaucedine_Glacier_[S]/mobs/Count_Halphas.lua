-----------------------------------
--  Count Halphas (WotG 19)
-----------------------------------
---@type TMobEntity
local entity = {}

local demonSpellLists = { 574, 575, 576, 577 }

entity.onMobSpawn = function(mob)
    local nmId = mob:getID()

    -- Retail PacketViewer SHA-256 0a64ed1883a617fbf6c0a3018bf247bd344d825abac5e21228c84cbba636f604:
    -- all five entities expose base/animation speed 70 and each add repeatedly casts only its
    -- offset-specific element from spell lists 574-577.
    mob:setBaseSpeed(70)
    mob:setAnimationSpeed(70)

    -- Count's sleep immunity, while the four adds remain sleepable, is community baseline from
    -- permanent BG Wiki revision 729101; this capture contains no sleep attempt.
    mob:addImmunity(xi.immunity.DARK_SLEEP)
    mob:addImmunity(xi.immunity.LIGHT_SLEEP)

    -- TODO(retail-lead): Confirm whether Count has spells beyond the seven completed in this run
    -- and whether skill list 358's unobserved Condemnation/Quadrastrike should remain.

    for offset = 1, 4 do
        local darkDemon = SpawnMob(nmId + offset)
        darkDemon:setBaseSpeed(70)
        darkDemon:setAnimationSpeed(70)
        darkDemon:setSpellList(demonSpellLists[offset])
    end
end

entity.onMobDespawn = function(mob)
    local nmId = mob:getID()

    for mobId = nmId + 1, nmId + 4 do
        local darkDemon = GetMobByID(mobId)
        if darkDemon:isSpawned() and darkDemon:getHP() > 0 then
            DespawnMob(mobId)
        end
    end
end

entity.onMobDeath = function(mob, player, optParams)
    local nmId = mob:getID()

    for mobId = nmId + 1, nmId + 4 do
        local darkDemon = GetMobByID(mobId)
        if darkDemon:isSpawned() and darkDemon:getHP() > 0 then
            -- Canonical activity report SHA-256 427d60948ab145c6a3e83e6fca09044d35b26eea7b3af71aeb1062fb381ea62b:
            -- surviving adds transition to HPP 0/status 3 with despawn=false (observations
            -- 39885-39940), rather than taking DespawnMob's immediate fade path.  Forced deaths
            -- must not create rewards that retail did not award for the surviving adds.
            darkDemon:setMobMod(xi.mobMod.EXP_BONUS, -100)
            darkDemon:setMobMod(xi.mobMod.NO_DROPS, 1)
            darkDemon:setHP(0)
        end
    end

    -- TODO(retail-lead): Determine why retail emitted one message 20 while two surviving adds
    -- transitioned to HPP 0, whereas stock LSB is expected to emit one message per forced death.
end

return entity
