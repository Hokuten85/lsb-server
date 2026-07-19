-----------------------------------
-- Legacy Limbus module runtime entity-resolution smoke test.
--
-- xi_test loads entities from the configured live database; it does not run
-- module SQL while collecting Lua tests.  A missing entity therefore fails
-- with an actionable dbtool instruction instead of silently passing when the
-- legacy_limbus Lua module is enabled but its SQL profile was not installed.
-----------------------------------

describe('Module: legacy_limbus entity resolution', function()
    local function requireEntity(player, expected)
        local entity = player.entities:get(expected.id)

        assert(entity, string.format(
            'Legacy Limbus entity %s (%u) is missing. Apply enabled module SQL with tools/dbtool.py, then rerun xi_test.',
            expected.name,
            expected.id))
        assert(entity:getID() == expected.id, string.format(
            'Expected %s to resolve as entity %u, got %u',
            expected.name,
            expected.id,
            entity:getID()))
        assert(entity:getName() == expected.name, string.format(
            'Expected entity %u to be named %s, got %s',
            expected.id,
            expected.name,
            entity:getName()))
        assert(entity:getZoneID() == expected.zone, string.format(
            'Expected %s (%u) in zone %u, got zone %u',
            expected.name,
            expected.id,
            expected.zone,
            entity:getZoneID()))

        if expected.kind == 'npc' then
            assert(entity:isNPC(), string.format('%s (%u) did not resolve as an NPC', expected.name, expected.id))
        else
            assert(entity:isMob(), string.format('%s (%u) did not resolve as a mob', expected.name, expected.id))
        end
    end

    it('loads representative Temenos entry, crate, normal-mob, and Proto-Ultima entities', function()
        -- Default-off correctness is covered by modules/legacy_limbus.lua; module-owned
        -- entity rows are intentionally absent until the operator enables and imports it.
        if not xi.limbus.isEnabled() then
            return
        end

        local player = xi.test.world:spawnPlayer({ zone = xi.zone.TEMENOS })

        local expected =
        {
            { id = 16929171, name = 'Scanning_Device', kind = 'npc', zone = xi.zone.TEMENOS },
            { id = 16928836, name = 'Armoury_Crate_E', kind = 'mob', zone = xi.zone.TEMENOS },
            { id = 16928840, name = 'Fire_Elemental_E', kind = 'mob', zone = xi.zone.TEMENOS },
            { id = 16928966, name = 'Proto-Ultima', kind = 'mob', zone = xi.zone.TEMENOS },
        }

        for _, entity in ipairs(expected) do
            requireEntity(player, entity)
        end
    end)

    it('loads representative Apollyon entry, crate, normal-mob, and Proto-Omega entities', function()
        if not xi.limbus.isEnabled() then
            return
        end

        local player = xi.test.world:spawnPlayer({ zone = xi.zone.APOLLYON })

        local expected =
        {
            { id = 16933202, name = 'Sentinel_Column', kind = 'npc', zone = xi.zone.APOLLYON },
            { id = 16932865, name = 'Armoury_Crate', kind = 'npc', zone = xi.zone.APOLLYON },
            { id = 16932868, name = 'Fir_Bholg_THF', kind = 'mob', zone = xi.zone.APOLLYON },
            { id = 16933124, name = 'Proto-Omega', kind = 'mob', zone = xi.zone.APOLLYON },
        }

        for _, entity in ipairs(expected) do
            requireEntity(player, entity)
        end
    end)
end)
