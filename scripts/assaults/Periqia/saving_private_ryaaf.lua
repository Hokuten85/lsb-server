-- Evidence: docs/retail-evidence/assault.md#saving-private-ryaaf
-----------------------------------
-- Assault: Saving Private Ryaaf
-- Instance: 5603
-- Objective: Rescue Ryaaf, Balarahb, and Rhagmakah
-----------------------------------
-- Evidence boundary:
-- * The complete retail run audited in
--   docs/dossiers/toau-saving-private-ryaaf-audit-v1.md (audit commit
--   90b80d0d8e84b12512e42c56acc31d29e518bece) binds instance actors,
--   pattern 5, proximity reveals, dialogue IDs, completion actors, event
--   100/102, and the observed rewards.  Full log SHA-256:
--   582a55d9cdda4531c0a32678bd04029d9e6ad29bb36d87033e0776757e1369c8.
-- * BG Wiki and FFXIclopedia supply the remaining four layouts, point schedule,
--   enemy traits, and candidate reward tables.  Those values are playable
--   baselines, not packet-proven rates or mechanics.

xi.assault.savingPrivateRyaaf = xi.assault.savingPrivateRyaaf or {}
local ryaaf = xi.assault.savingPrivateRyaaf

local captiveIds =
{
    ryaaf      = 17006811,
    balarahb   = 17006812,
    rhagmakah  = 17006813,
}

local disguisedIds =
{
    17006657,
    17006656,
}

-- Static figure anchors are packet/entity observations, not samples of roaming
-- mobs.  The runtime setSpawn below deliberately makes the selected anchor the
-- disguised undead's home for this attempt; the six roaming undead retain their
-- SQL homes and are never repositioned from captured movement samples.
ryaaf.rooms =
{
    { name = 'north',  x = -70.999,  y = -19.750, z = 587.999,  captiveRot = 192, disguisedRot = 0 },
    { name = 'east',   x = 109.000,  y = -19.250, z = 448.999,  captiveRot = 0,   disguisedRot = 0 },
    { name = 'south',  x = -47.000,  y = -16.250, z = 295.000,  captiveRot = 128, disguisedRot = 0 },
    { name = 'west',   x = -229.000, y = -19.316, z = 448.000,  captiveRot = 128, disguisedRot = 0 },
    { name = 'center', x = -72.000,  y = -19.816, z = 412.000,  captiveRot = 64,  disguisedRot = 0 },
}

-- Room order: north, east, south, west, center.  Pattern 5 and its two exact
-- disguised actor assignments are packet-proven.  Patterns 1-4 are the common
-- BG Wiki/FFXIclopedia layout baseline and remain a capture lead.
ryaaf.layouts =
{
    { 'balarahb',  'rhagmakah', 'undead',    'undead',   'ryaaf' },
    { 'rhagmakah', 'undead',    'undead',    'ryaaf',    'balarahb' },
    { 'ryaaf',     'balarahb',  'rhagmakah', 'undead',   'undead' },
    { 'undead',    'undead',    'ryaaf',     'balarahb', 'rhagmakah' },
    { 'undead',    'ryaaf',     'balarahb',  'rhagmakah', 'undead' },
}

local dialogue =
{
    [captiveIds.ryaaf]     = { 7543, 7544, 7545, 7546, 7547 },
    [captiveIds.balarahb]  = { 7548, 7549, 7550, 7551 },
    [captiveIds.rhagmakah] = { 7552, 7553, 7554, 7555 },
}

-- Packet order is exact; these delays reproduce the captured cadence without
-- replaying duplicate 7545/7546 retransmissions as new dialogue.  Immutable
-- replay-v2 SHA-256 387166403567582d650793c6dc9d860b6e93b0f85c548b473a6346389d40e25f
-- mechanically binds observations 13533-13535 as tandem retransmission of
-- 13530-13532 (audit implementation commit 547375c).
local dialogueDelays =
{
    [captiveIds.ryaaf]     = { 0, 3000, 5000, 7000, 10000 },
    [captiveIds.balarahb]  = { 0, 2000, 7000, 9000 },
    [captiveIds.rhagmakah] = { 0, 2000, 7000, 9000 },
}

ryaaf.dialogue = dialogue

local function showDialogue(instance, npc, messageId)
    for _, member in ipairs(instance:getChars()) do
        -- Retail uses GP_SERV_COMMAND_TALKNUM (0x036) for these no-parameter
        -- lines; messageText selects that packet rather than TALKNUMWORK 0x037.
        member:messageText(npc, messageId, true)
    end
end

local function finishRescue(npc)
    local instance = npc:getInstance()
    if
        not instance or
        instance:getZone():getID() ~= xi.zone.PERIQIA or
        instance:getName() ~= 'saving_private_ryaaf' or
        instance:failed() or
        instance:completed() or
        npc:getLocalVar('SavingRyaafRescued') ~= 0
    then
        return
    end

    npc:setLocalVar('SavingRyaafRescued', 1)
    npc:setStatus(xi.status.DISAPPEAR)
    instance:setProgress(instance:getProgress() + 1)
end

ryaaf.finishRescue = finishRescue

local function revealCaptive(player, npc)
    if npc:getLocalVar('SavingRyaafRevealed') ~= 0 then
        return false
    end

    local instance = npc:getInstance()
    local messages = dialogue[npc:getID()]
    local delays   = dialogueDelays[npc:getID()]
    if not instance or not messages or not delays then
        return false
    end

    -- Set the guard before emitting anything: simultaneous clients and repeated
    -- trigger-area packets must still create one retail dialogue/rescue sequence.
    npc:setLocalVar('SavingRyaafRevealed', 1)
    npc:setAnimation(xi.animation.NONE)

    for index, messageId in ipairs(messages) do
        local delay        = delays[index]
        local messageIndex = index
        local message      = messageId
        if delay == 0 then
            showDialogue(instance, npc, message)
        else
            npc:timer(delay, function(npcArg)
                local npcInstance = npcArg:getInstance()
                if npcInstance then
                    showDialogue(npcInstance, npcArg, message)
                    if messageIndex == #messages then
                        finishRescue(npcArg)
                    end
                end
            end)
        end
    end

    return true
end

local function revealDisguise(player, mob)
    if mob:getLocalVar('SavingRyaafRevealed') ~= 0 then
        return false
    end

    mob:setLocalVar('SavingRyaafRevealed', 1)
    mob:setAnimation(xi.animation.NONE)
    mob:hideName(false)
    mob:setUntargetable(false)
    mob:setMobMod(xi.mobMod.NO_AGGRO, 0)
    mob:setMobMod(xi.mobMod.NO_MOVE, 0)
    mob:updateEnmity(player)
    return true
end

ryaaf.revealRoom = function(player, roomIndex)
    local instance = player and player:getInstance()
    if
        not instance or
        instance:getZone():getID() ~= xi.zone.PERIQIA or
        instance:getName() ~= 'saving_private_ryaaf' or
        instance:failed() or
        instance:completed() or
        roomIndex < 1 or
        roomIndex > #ryaaf.rooms
    then
        return false
    end

    local actorId = instance:getLocalVar(string.format('SavingRyaafRoom%d', roomIndex))
    if dialogue[actorId] then
        local npc = GetNPCByID(actorId, instance)
        return npc and revealCaptive(player, npc) or false
    end

    local mob = GetMobByID(actorId, instance)
    return mob and revealDisguise(player, mob) or false
end

ryaaf.applyLayout = function(instance, layoutIndex)
    local layout = ryaaf.layouts[layoutIndex]
    if not layout then
        return false
    end

    instance:setLocalVar('SavingRyaafLayout', layoutIndex)
    instance:setProgress(0)

    local disguisedIndex = 1
    for roomIndex, occupant in ipairs(layout) do
        local room    = ryaaf.rooms[roomIndex]
        local actorId = captiveIds[occupant]

        if occupant == 'undead' then
            actorId = disguisedIds[disguisedIndex]
            disguisedIndex = disguisedIndex + 1

            local mob = GetMobByID(actorId, instance)
            if mob then
                mob:disengage()
                mob:setLocalVar('SavingRyaafRevealed', 0)
                mob:setSpawn(room.x, room.y, room.z, room.disguisedRot)
                mob:setPos(room.x, room.y, room.z, room.disguisedRot)
                mob:setAnimation(33)
                mob:hideName(true)
                mob:setUntargetable(true)
                mob:setMobMod(xi.mobMod.NO_AGGRO, 1)
                mob:setMobMod(xi.mobMod.NO_MOVE, 1)
            end
        else
            local npc = GetNPCByID(actorId, instance)
            if npc then
                npc:setLocalVar('SavingRyaafRevealed', 0)
                npc:setLocalVar('SavingRyaafRescued', 0)
                npc:setStatus(xi.status.NORMAL)
                npc:setUntargetable(true)
                npc:setPos(room.x, room.y, room.z, room.captiveRot)
                npc:setAnimation(33)
            end
        end

        instance:setLocalVar(string.format('SavingRyaafRoom%d', roomIndex), actorId)
    end

    return true
end

local content = InstanceAssault:new(
{
    zoneID           = xi.zone.PERIQIA,
    assaultID        = xi.assault.mission.SAVING_PRIVATE_RYAAF,
    instanceName     = 'saving_private_ryaaf',
    assaultArea      = xi.assault.assaultArea.PERIQIA,
    requiredOrders   = xi.keyItem.PERIQIA_ASSAULT_ORDERS,

    -- Packet-direct 0x00E actor positions after the third rescue.
    runeOfReleasePos = { x = 18.000, y = -15.595, z = 547.000, rot = 64 },
    ancientBoxPos    = { x = 16.000, y = -15.315, z = 544.999, rot = 64 },
    releasePos       = { x = 8, z = 7 }, -- I-7 (A is zero in the shared message)

    suggestedLevel    = 70,
    basePoints        = 1100,
    pointsByPartySize = { 1100, 1100, 1100, 990, 880, 770 },
    requiredProgress  = 3,

    entranceParams   =
    {
        -- Caedarva EventView SHA-256 0d2ee8444efd6448c1d81dc01204d056a2fb3ce262ccdc961682e8737f64ece4
        -- proves the commander's event 143 vector and option 4.  The party-member
        -- event 147 baseline is provisional until a multi-client entry capture.
        entryEvent   = { 143, 33, -4, 0, 70, 3, 1, 3, 3871 },
        confirmEvent = { 143, 4 },
        memberEvent  = { 147, 0 },
    },
})

content.mobs =
{
    { baseID = 17006635, offset = 22 }, -- 15 Chigoes + 8 Experimental Undead
}

content.npcs =
{
    { baseID = 17006811, offset = 6 }, -- three captives + four bridge switches
    { baseID = 17006840, offset = 3 }, -- packet-observed _1k1 through _1k4
}

content.loot =
{
    appraisalReward =
    {
        {
            -- FFXIclopedia's historical sample rates, rounded to 10,000.  The
            -- complete retail capture proves Polearm can occur, not these rates.
            { itemId = xi.item.UNAPPRAISED_AXE,     weight = 300 },
            { itemId = xi.item.UNAPPRAISED_POLEARM, weight = 1970 },
            { itemId = xi.item.UNAPPRAISED_SHIELD,  weight = 2730 },
            { itemId = xi.item.UNAPPRAISED_BOX,     weight = 5000 },
        },
    },

    bonusLoot =
    {
        -- Hi-Potion +3 is packet-observed; guaranteed frequency and all other
        -- slot probabilities remain the FFXIclopedia playable baseline.
        { { itemId = xi.item.HI_POTION_P3,   weight = 10000 } },
        {
            { itemId = xi.item.HI_RERAISER, weight = 1710 },
            { itemId = xi.item.NONE,        weight = 8290 },
        },
        {
            { itemId = xi.item.HI_POTION_TANK, weight = 2140 },
            { itemId = xi.item.NONE,           weight = 7860 },
        },
        {
            { itemId = xi.item.ETHER_TANK, weight = 2570 },
            { itemId = xi.item.NONE,       weight = 7430 },
        },
    },
}

function content:onInstanceCreated(instance)
    InstanceAssault.onInstanceCreated(self, instance)

    -- Packet NPC DB SHA-256 0e594ea983783b3ee5cdcf5e883084701c8bab0d06eb58197c04bbeda1a140c1
    -- binds historical IDs 17006840-43 (_1k1-_1k4) to animation 9, status 0,
    -- flags 6147.  LSB defines animation 9 as CLOSE_DOOR.  No switch operation
    -- is implemented: the run visits every room while switches remain visible.
    for doorId = 17006840, 17006843 do
        local door = GetNPCByID(doorId, instance)
        if door then
            door:setAnimation(xi.animation.CLOSE_DOOR)
        end
    end

    ryaaf.applyLayout(instance, math.random(1, #ryaaf.layouts))
end

function content:onEventFinish(player, csid, option, npc)
    -- Failure event 102 has no Rune event target, so the instance callback must
    -- perform the same packet-proven zone-79 exit as Rune completion.
    xi.assault.instanceOnEventFinish(player, csid, xi.zone.CAEDARVA_MIRE)
end

return content:register()
