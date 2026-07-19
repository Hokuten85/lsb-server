-----------------------------------
-- Area: The Ashu Talif
--   NM: Cutthroat Kabsalah
-----------------------------------
local ID = zones[xi.zone.THE_ASHU_TALIF]
-----------------------------------
local entity = {}

local fomorSkillList =
{
    246, -- Shackled Fists
    247, -- Foxfire (packet-observed)
    248, -- Grim Halo
    249, -- Netherspikes (packet-observed)
    250, -- Carnal Nightmare (packet-observed)
    251, -- Aegis Schism
    252, -- Dancing Chains (packet-observed)
    253, -- Barbed Crescent (packet-observed)
}

entity.onMobSpawn = function(mob)
    -- FFXIclopedia documents near-constant double attack (possibly 100%).  The
    -- available captures are consistent but too short to estimate a probability,
    -- so this is the documented baseline and remains a statistical lead.
    mob:setMod(xi.mod.DOUBLE_ATTACK, 100)

    local interval = xi.settings.main.TARGETING_CAPTAIN_WILD_CARD_INTERVAL or 90
    mob:setLocalVar('targetCaptainWildCardAt', interval > 0 and GetSystemTime() + interval or 0)
end

entity.onMobEngage = function(mob, target)
    local instance = mob:getInstance()
    if not instance or instance:getLocalVar('targetCaptainEngaged') ~= 0 then
        return
    end

    instance:setLocalVar('targetCaptainEngaged', 1)
    local bubbly = GetMobByID(ID.mob.TARGET_BUBBLY, instance)

    -- Community baseline: hit the captain from behind without first attracting
    -- Bubbly.  Both retail runs emit message 7614, but neither is a failed-control
    -- sample.  Keep this geometrical rule as a lead for a current comparative run.
    if
        target:isBehind(mob) and
        bubbly and
        bubbly:getStatus() ~= xi.status.ENGAGED
    then
        instance:setLocalVar('targetCaptainSurprise', 1)
        mob:showText(mob, ID.text.CAPTAIN_SURPRISED)
        bubbly:updateEnmity(target)
    end
end

entity.onMobFight = function(mob, target)
    local interval = xi.settings.main.TARGETING_CAPTAIN_WILD_CARD_INTERVAL or 90
    local nextUse  = mob:getLocalVar('targetCaptainWildCardAt')

    if
        interval > 0 and
        nextUse > 0 and
        GetSystemTime() >= nextUse and
        not xi.combat.behavior.isEntityBusy(mob)
    then
        mob:setLocalVar('targetCaptainWildCardAt', GetSystemTime() + interval)
        mob:useMobAbility(xi.mobSkill.WILD_CARD, mob)
    end
end

entity.onMobWeaponSkill = function(mob, target, skill, action)
    if skill:getID() == xi.mobSkill.WILD_CARD then
        -- Retail action stream: Wild Card (1934/animation 432/message 409) gives
        -- Kabsalah and Bubbly 3000 TP and is immediately followed by a Fomor TP
        -- move.  Caplog SHA-256:
        -- cb25842e3ebe6fbccb2d080aa4940ef1e1173290920356576f86810564d73a8f
        local instance = mob:getInstance()
        local bubbly   = instance and GetMobByID(ID.mob.TARGET_BUBBLY, instance)
        if bubbly and bubbly:isAlive() then
            -- The generic Wild Card handler applies to each selected action
            -- target.  The current self-targeted mob action does not enumerate
            -- Bubbly, so reproduce the second captured target explicitly.
            bubbly:setTP(3000)
        end

        mob:timer(1000, function(captain)
            if captain:isAlive() and captain:getTarget() then
                captain:useMobAbility(utils.randomEntry(fomorSkillList))
            end
        end)
    end
end

entity.onMobDeath = function(mob, player, optParams)
    local instance = mob:getInstance()
    if instance and not instance:completed() then
        instance:complete()
    end
end

return entity
