-----------------------------------
-- Area: Silver Sea Remnants
--   NM: Long-Armed Chariot
-----------------------------------
---@type TMobEntity
local entity = {}

-- TODO: Determine Brainjack target order, cadence, reset conditions, and complete move weighting.
-- Companion caplog a3520f4b4788ff1c15edd75eb7695a575aaeb43b4b3ce47185a7647477913862
-- positively observes repeated Brainjack sequences and Discharge, but not the decision policy.

entity.onMobDeath = function(mob, player, optParams)
    if player then
        player:addTitle(xi.title.MOON_CHARIOTEER)
    end
end

return entity
