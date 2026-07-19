-----------------------------------
-- Area: Periqia
-- Mob: Experimental Undead (Saving Private Ryaaf)
-----------------------------------
---@type TMobEntity
local entity = {}

local function configureMob(mob)
    -- The community baseline is true sound plus job-ability detection.  LSB's
    -- detection engine has a dedicated JOBABILITY flag, so this is mechanically
    -- represented instead of left as prose.  Capture exact aggro ranges later.
    mob:setTrueDetection(true)
    mob:setMobMod(xi.mobMod.DETECTION, bit.bor(xi.detects.HEARING, xi.detects.JOBABILITY))
end

entity.onMobInitialize = configureMob
entity.onMobSpawn      = configureMob

return entity
