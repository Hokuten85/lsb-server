-----------------------------------
-- One-eyed Gwajboj
-- A Nation on the Brink
-----------------------------------
local ID = zones[xi.zone.EVERBLOOM_HOLLOW]
mixins = { require('scripts/mixins/job_special') }
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobSpawn = function(mob)
    -- The retail capture records Invincible action 694 as Gwajboj crosses 58% HPP.
    -- Use one deterministic 60% breakpoint; community claims that it can repeat,
    -- but the captured fight supplies no repeat interval or second use.
    xi.mix.jobSpecial.config(mob, {
        specials =
        {
            { id = xi.mobSkill.INVINCIBLE_1, hpp = 60 },
        },
    })

    mob:addListener('WEAPONSKILL_STATE_ENTER', 'NATION_GWAJBOJ_TEXT', function(mobArg, skillID)
        if skillID == xi.mobSkill.BATTLE_DANCE_1 then
            mobArg:showText(mobArg, ID.text.NATION_GWAJBOJ_BATTLE_DANCE)
        elseif skillID == xi.mobSkill.INVINCIBLE_1 then
            mobArg:showText(mobArg, ID.text.NATION_GWAJBOJ_INVINCIBLE)
        end
    end)
end

entity.onMobDeath = function(mob, player, optParams)
    mob:showText(mob, ID.text.NATION_GWAJBOJ_DEFEATED)
end

return entity
