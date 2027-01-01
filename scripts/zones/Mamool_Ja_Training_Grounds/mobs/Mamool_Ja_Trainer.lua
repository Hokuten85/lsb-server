-- Evidence: docs/retail-evidence/assault.md#breaking-morale
-----------------------------------
-- Area: Mamool Ja Training Grounds
-- Mob: Mamool Ja Trainer (Breaking Morale)
-----------------------------------
local ID = zones[xi.zone.MAMOOL_JA_TRAINING_GROUNDS]
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobSpawn = function(mob)
    xi.assault.adjustMobLevel(mob)

    -- FFXIclopedia documents all Breaking Morale Mamool Ja as true sight.  LSB
    -- core deliberately lets Illusion bypass true detection, matching the same
    -- source's statement that costume 1624 prevents their aggro.
    mob:setTrueDetection(true)
end

entity.onMobEngage = function(mob, target)
    if
        not target:isPC() or
        target:getLocalVar('BreakingMoraleCatchPending') ~= 0
    then
        return
    end

    -- The complete run repeatedly shows Trainer phrase 7546 immediately before
    -- catch event 104.  The pending guard prevents engagement/retransmit churn
    -- from opening the same catch twice before event completion.
    target:setLocalVar('BreakingMoraleCatchPending', mob:getID())
    target:messageText(mob, ID.text.TRAINER_CATCH_PHRASE, true)
    target:startEvent(104)
end

return entity
