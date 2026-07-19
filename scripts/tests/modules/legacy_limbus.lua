require('scripts/globals/battlefield')
require('scripts/globals/limbus')

describe('Legacy Limbus module registration', function()
    -- The module switch is deliberately exercised in both states by the local runtime
    -- validation workflow.  This catches constructors that leak into default-off servers
    -- as well as enabled deployments that silently fail to register playable content.
    local legacyBattlefields =
    {
        xi.battlefield.id.NW_APOLLYON,
        xi.battlefield.id.SW_APOLLYON,
        xi.battlefield.id.NE_APOLLYON,
        xi.battlefield.id.SE_APOLLYON,
        xi.battlefield.id.CS_APOLLYON,
        xi.battlefield.id.CENTRAL_APOLLYON,
        xi.battlefield.id.TEMENOS_WESTERN_TOWER,
        xi.battlefield.id.TEMENOS_NORTHERN_TOWER,
        xi.battlefield.id.TEMENOS_EASTERN_TOWER,
        xi.battlefield.id.CENTRAL_TEMENOS_BASEMENT,
        xi.battlefield.id.CENTRAL_TEMENOS_1ST_FLOOR,
        xi.battlefield.id.CENTRAL_TEMENOS_2ND_FLOOR,
        xi.battlefield.id.CENTRAL_TEMENOS_3RD_FLOOR,
        xi.battlefield.id.CENTRAL_TEMENOS_4TH_FLOOR,
    }

    it('should register all historical battlefields only while enabled', function()
        for _, battlefieldId in ipairs(legacyBattlefields) do
            assert((xi.battlefield.contents[battlefieldId] ~= nil) == xi.limbus.isEnabled())
        end
    end)
end)
