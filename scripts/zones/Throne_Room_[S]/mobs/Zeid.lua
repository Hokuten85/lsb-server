-----------------------------------
-- Area: Throne Room [S]
--  Mob: Zeid
-- Ally during Bonds of Mythril
-----------------------------------
-- Retail packet evidence: ffxi-evidence/analysis/wotg-bonds-of-mythril-playable-scaffold-v1-20260719.json
-- (SHA-256 1fdbed92a6955f0e1266a18e6e7849e45f012bfc88655276c7ee03297e6aab68).
-- The retained action stream contains 53 Zeid actions against Klara and none against
-- Marquis Amon.  The pinned-era wiki independently states that Zeid only joins phase one
-- and that his death fails the battlefield.
-----------------------------------
local ID = zones[xi.zone.THRONE_ROOM_S]
mixins = { require('scripts/mixins/helper_npc') }
-----------------------------------
---@type TMobEntity
local entity = {}

local helperConfig =
{
    targetMobs = function(mob)
        local battlefield = mob:getBattlefield()
        if not battlefield then
            return {}
        end

        local battlefieldArea = battlefield:getArea()
        return { ID.mob.BONDS_OF_MYTHRIL_KLARA + (battlefieldArea - 1) * 3 }
    end,
}

entity.onMobSpawn = function(mob)
    -- A zero wait preserves the observed relationship: Zeid joins once Klara is engaged.
    -- The single run does not justify hard-coding its observed 32-second wall-clock delay.
    xi.mix.helperNpc.config(mob, helperConfig)
end

entity.onMobDeath = function(mob, player, optParams)
    if optParams.isKiller or optParams.noKiller then
        local battlefield = mob:getBattlefield()
        if battlefield then
            battlefield:lose()
        end
    end
end

return entity
