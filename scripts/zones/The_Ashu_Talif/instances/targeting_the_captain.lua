-- Evidence: docs/retail-evidence/toau.md#targeting-the-captain
-----------------------------------
-- Quest: Targeting the Captain
-- !instance 6004
-----------------------------------
local ID = zones[xi.zone.THE_ASHU_TALIF]
-----------------------------------
local instanceObject = {}

local mobTable =
{
    ID.mob.TARGET_IMP_OFFSET,
    ID.mob.TARGET_IMP_OFFSET + 1,
    ID.mob.TARGET_BUBBLY,
    ID.mob.TARGET_CAPTAIN,
}

local crateTable =
{
    ID.npc.TARGET_CRATE_BUBBLY,
    ID.npc.TARGET_CRATE_SURPRISE,
    ID.npc.TARGET_CRATE_CAPTAIN,
}

local function validPartySize(player)
    local party = player:getParty()
    local count = party and #party or 1

    -- The October 2006 launch note says 3-6; both the 2019 retail menu and
    -- current community documentation say 1-6.  LSB targets the captured,
    -- current behavior here.
    return count >= 1 and count <= 6
end

instanceObject.registryRequirements = function(player)
    return
        validPartySize(player) and
        player:getQuestStatus(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.TARGETING_THE_CAPTAIN) == xi.questStatus.QUEST_ACCEPTED
end

instanceObject.entryRequirements = function(player)
    return player:getQuestStatus(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.TARGETING_THE_CAPTAIN) == xi.questStatus.QUEST_ACCEPTED
end

instanceObject.onInstanceCreated = function(instance)
    instance:setLocalVar('targetCaptainBubblyDefeated', 0)
    instance:setLocalVar('targetCaptainSurprise', 0)
    instance:setLocalVar('targetCaptainEngaged', 0)

    for _, crateId in ipairs(crateTable) do
        local crate = GetNPCByID(crateId, instance)
        if crate then
            crate:setStatus(xi.status.DISAPPEAR)
            crate:setLocalVar('targetingCaptainOpen', 0)
        end
    end

    for _, mobId in ipairs(mobTable) do
        SpawnMob(mobId, instance)
    end
end

instanceObject.onInstanceCreatedCallback = function(player, instance)
    xi.instance.onInstanceCreatedCallback(player, instance)
end

instanceObject.afterInstanceRegister = function(player)
    local instance = player:getInstance()
    player:setLocalVar('targetingCaptainGateExit', 0)
    -- getTimeLimit() returns seconds; message 7424's numeric parameter is minutes.
    player:messageSpecial(ID.text.TIME_TO_COMPLETE, instance:getTimeLimit() / 60)
end

instanceObject.onInstanceTimeUpdate = function(instance, elapsed)
    xi.instance.updateInstanceTime(instance, elapsed, ID.text)
end

instanceObject.onInstanceFailure = function(instance)
    for _, player in pairs(instance:getChars()) do
        player:messageSpecial(ID.text.MISSION_FAILED, 10, 10)
        player:startEvent(102)
    end
end

instanceObject.onInstanceProgressUpdate = function(instance, progress)
end

instanceObject.onInstanceComplete = function(instance)
    -- The base captain lockbox is certain.  Community sources agree that the
    -- other two conditions are Bubbly's defeat and a surprise captain pull, but
    -- disagree about which current side-lockbox ID represents which.  The state
    -- is therefore semantic and the two ID assignments in IDs.lua are provisional.
    local visibleCrates = { ID.npc.TARGET_CRATE_CAPTAIN }
    if instance:getLocalVar('targetCaptainBubblyDefeated') == 1 then
        table.insert(visibleCrates, ID.npc.TARGET_CRATE_BUBBLY)
    end

    if instance:getLocalVar('targetCaptainSurprise') == 1 then
        table.insert(visibleCrates, ID.npc.TARGET_CRATE_SURPRISE)
    end

    for _, crateId in ipairs(visibleCrates) do
        local crate = GetNPCByID(crateId, instance)
        if crate then
            crate:setStatus(xi.status.NORMAL)
        end
    end

    for _, player in pairs(instance:getChars()) do
        if player:getQuestStatus(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.TARGETING_THE_CAPTAIN) == xi.questStatus.QUEST_ACCEPTED then
            player:completeQuest(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.TARGETING_THE_CAPTAIN)
            player:setCharVar('AshuTalifDailyLockout', GetSystemTime() + 24 * 60 * 60)
        end
    end
end

return instanceObject
