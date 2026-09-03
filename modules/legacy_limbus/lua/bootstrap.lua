-----------------------------------
-- Legacy level-75 Limbus module activation
-----------------------------------
require('modules/module_utils')
-----------------------------------
local moduleName = 'legacy_limbus_bootstrap'

xi.legacyLimbus =
{
    enabled = true,
    serverGameplayReady = true,
    clientAssetsRequired = true,
    profile = 'level_75',
    clientRouting =
    {
        protocol = 'xidivert_eventnum2',
        profiles =
        {
            SAGHEERA_LEGACY_MENU =
            {
                eventId = 310,
                zoneId = 246,
                -- July 2026 retail table drill: profile 400 is empty in both table slots;
                -- Phoenix's source profile 501 is occupied and is provenance only here.
                textTable = 400,
                sourceProfile = 501,
                allocation = 'retail_2026_07_both_slots_empty',
            },
        },
    },
}

return { name = moduleName }
