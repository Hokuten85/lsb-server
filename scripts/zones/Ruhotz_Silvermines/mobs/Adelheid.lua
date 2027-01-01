-----------------------------------
-- Area: Ruhotz Silvermines
--  Mob: Adelheid (Fire in the Hole)
-----------------------------------
local entity = {}

entity.onTrigger = function(player, mob)
    local instance = mob:getInstance()
    if
        instance and
        instance:getZone():getID() == xi.zone.RUHOTZ_SILVERMINES and
        instance:getName() == 'fire_in_the_hole' and
        instance:getLocalVar('fireMode') == 0
    then
        -- Retail begins the escort only after the player speaks to Adelheid; the
        -- subsequent 7499/7500 messages and route are packet-backed in artifact
        -- fd3fa91c86b5d1a25051a0dd8a53ab8d8c80a4095bef0ef24428d59ebe7da17f.
        instance:setLocalVar('fireEscortRequested', 1)
    end
end

entity.onMobDeath = function(mob, player, optParams)
    local instance = mob:getInstance()
    if
        instance and
        instance:getZone():getID() == xi.zone.RUHOTZ_SILVERMINES and
        instance:getName() == 'fire_in_the_hole' and
        not instance:failed() and
        not instance:completed()
    then
        instance:setLocalVar('fireFailureCause', 1)
        instance:fail()
    end
end

return entity
