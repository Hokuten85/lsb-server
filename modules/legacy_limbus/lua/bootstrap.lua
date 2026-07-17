-----------------------------------
-- Legacy level-75 Limbus module activation
-----------------------------------
require('modules/module_utils')
-----------------------------------
local moduleName = 'legacy_limbus_bootstrap'

xi.legacyLimbus =
{
    enabled = true,
    gameplayReady = true,
    profile = 'level_75',
}

return { name = moduleName }
