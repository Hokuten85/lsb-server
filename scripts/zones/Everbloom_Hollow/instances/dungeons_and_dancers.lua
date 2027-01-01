-- Evidence: docs/retail-evidence/wotg.md#mission-progression-and-encounters
-----------------------------------
-- Dungeons and Dancers
-- Wings of the Goddess mission 23
-- !instance 8604
--
-- Retail packet source SHA-256:
-- 974ccf94637d0fb4975796a311fdf3530eac361d807b77be4530088975dfac44
-- Normalized observation SHA-256:
-- 4e193ae057ef1474873f97cb58936aef93566b60a570fe32762ce6665c5a326e
-- Permanent community baseline:
-- https://www.bg-wiki.com/index.php?title=Dungeons_and_Dancers&oldid=732849
-----------------------------------
local ID       = zones[xi.zone.EVERBLOOM_HOLLOW]
local dungeons = require('scripts/zones/Everbloom_Hollow/dungeons_and_dancers')
-----------------------------------
local mission = Mission:new(xi.mission.log_id.WOTG, xi.mission.id.wotg.DUNGEONS_AND_DANCERS)
local instanceObject = {}

local activeMobIds =
{
    17129607,
    17129608,
    17129609,
    17129611,
}

local directDoorIds =
{
    17129682,
    17129684,
    17129685,
    17129687,
    17129689,
    17129695,
    17129696,
}

local function isActiveParticipant(player)
    return
        player:getCurrentMission(mission.areaId) == mission.missionId and
        mission:getVar(player, 'Status') == 1 and
        player:hasKeyItem(xi.keyItem.AROMA_BUG)
end

instanceObject.registryRequirements = function(player)
    -- BG Wiki oldid 732849 establishes a party battlefield.  The local packet
    -- run is solo, so six is the conservative LSB party cap.
    return isActiveParticipant(player) and #player:getParty() <= 6
end

instanceObject.entryRequirements = function(player)
    return isActiveParticipant(player) or player:hasCompletedMission(mission.areaId, mission.missionId)
end

instanceObject.onInstanceCreated = function(instance)
    -- Only these four actors have nonzero, packet-observed current rows.  The
    -- unused first Giddy Bomb/Goblin rows have no captured home and are not
    -- valid zone entities; do not invent an origin spawn for them.
    for _, mobId in ipairs(activeMobIds) do
        local mob = GetMobByID(mobId, instance)
        if mob then
            SpawnMob(mobId, instance)
            mob:setMobLevel(75)
            mob:setMobMod(xi.mobMod.EXP_BONUS, -100)
            mob:setMobMod(xi.mobMod.NO_DROPS, 1)

            if mobId >= ID.mob.DUNGEONS_GOBLIN then
                -- The same retail Goblin actor was killed twice nine minutes
                -- apart, proving a respawn no longer than that run interval.
                -- Five minutes is a provisional, mechanically tracked baseline.
                mob:setRespawnTime(300)
            end
        end
    end

    for _, doorId in ipairs(directDoorIds) do
        local door = GetNPCByID(doorId, instance)
        if door then
            door:setAnimation(9)
        end

        instance:setLocalVar('dungeonsWall' .. doorId, 0)
    end

    local greenWall = GetNPCByID(17129686, instance)
    if greenWall then
        greenWall:setAnimation(9)
    end

    for offset = 0, 1 do
        local drop = GetNPCByID(ID.npc.DUNGEONS_DROP_OFFSET + offset, instance)
        if drop then
            drop:setStatus(xi.status.DISAPPEAR)
        end

        instance:setLocalVar('dungeonsDrop' .. offset, 0)
    end

    instance:setLocalVar('dungeonsDetonatorTutorial', 0)
    instance:setLocalVar('dungeonsGreenArmed', 0)
    instance:setLocalVar('dungeonsGreenActivated', 0)
    instance:setLocalVar('dungeonsExitUsed', 0)
end

instanceObject.onInstanceCreatedCallback = function(player, instance)
    xi.instance.onInstanceCreatedCallback(player, instance)
end

instanceObject.afterInstanceRegister = function(player)
    if player:hasKeyItem(xi.keyItem.AROMA_BUG) then
        player:delKeyItem(xi.keyItem.AROMA_BUG)
    end

    -- Incoming 0x020 observations 1577/1578 are separate slot-2 and slot-3
    -- quantity-one records.  A quantity-two addTempItem call would be wrong.
    player:addTempItem(xi.item.RATSTAIL_EXPLOSIVE)
    player:addTempItem(xi.item.RATSTAIL_EXPLOSIVE)

    -- Existing Haste, March, Madrigal, and roll effects later expired naturally
    -- in the retail run.  Deliberately do not dispel entry buffs here.
end

instanceObject.onInstanceTimeUpdate = function(instance, elapsed)
end

instanceObject.onInstanceFailure = function(instance)
    -- No failure event tuple exists in the corpus.  Preserve mission progress,
    -- return to the captured entrance vicinity, and let Naoi reissue the Aroma
    -- Bug as established by BG Wiki oldid 732849.
    for _, player in ipairs(instance:getChars()) do
        player:setPos(-148.078, -61.320, -176.608, 32, xi.zone.BEAUCEDINE_GLACIER_S)
    end
end

instanceObject.onInstanceProgressUpdate = function(instance, progress)
end

instanceObject.onInstanceComplete = function(instance)
    for _, player in ipairs(instance:getChars()) do
        if
            player:getCurrentMission(mission.areaId) == mission.missionId and
            mission:getVar(player, 'Status') == 1
        then
            mission:setVar(player, 'Status', 2)
        end

        -- Incoming 0x034 observations 19710/19716 repeat the exact retail
        -- success tuple.  Emit one lifecycle event; duplicate capture traffic is
        -- retransmission evidence rather than two completions.
        player:startEvent(10000, 300, 1, 6, 3, 0, 0, 0, 0)
    end
end

return instanceObject
