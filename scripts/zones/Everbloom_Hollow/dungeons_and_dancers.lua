-----------------------------------
-- Dungeons and Dancers shared instance logic
-----------------------------------
-- Retail packet source SHA-256:
-- 974ccf94637d0fb4975796a311fdf3530eac361d807b77be4530088975dfac44
-- Normalized observation SHA-256:
-- 4e193ae057ef1474873f97cb58936aef93566b60a570fe32762ce6665c5a326e
-- Permanent community baseline:
-- https://www.bg-wiki.com/index.php?title=Dungeons_and_Dancers&oldid=732849
-----------------------------------
local ID = zones[xi.zone.EVERBLOOM_HOLLOW]
-----------------------------------
local dungeons = {}

dungeons.instanceName = 'dungeons_and_dancers'

-- Historical qms in the 2021 capture are five physical IDs lower than the
-- current DAT rows.  Mapping by exact position/type produces these current IDs.
-- Each 0x034 tuple and its following option-1 0x05B are packet-observed.
local directWalls =
{
    [17129742] = { event = 25, params = { 0, 2147483647, 6, 3, 0, 0, 0, 0 }, door = 17129695 }, -- historical qm 17129737 / _kee 17129690
    [17129728] = { event = 12, params = { 0, 2147483647, 6, 3, 0, 0, 0, 0 }, door = 17129682 }, -- historical qm 17129723 / _ke1 17129677
    [17129744] = { event = 27, params = { 2760, 1, 6, 3, 0, 0, 0, 0 }, door = 17129696 },      -- historical qm 17129739 / _kef 17129691
    [17129735] = { event = 19, params = { 1, 947, 6, 3, 0, 0, 0, 0 }, door = 17129685 },       -- historical qm 17129730 / _ke4 17129680
    [17129733] = { event = 17, params = { 1, 947, 6, 3, 0, 0, 0, 0 }, door = 17129684 },       -- historical qm 17129728 / _ke3 17129679
    [17129737] = { event = 20, params = { 2, 1, 6, 3, 0, 0, 0, 0 }, door = 17129687 },         -- historical qm 17129732 / _ke6 17129682
    [17129741] = { event = 24, params = { 2, 1, 6, 3, 0, 0, 0, 0 }, door = 17129689 },         -- historical qm 17129736 / _ke8 17129684
}

local function getDungeonsInstance(entity)
    local instance = entity and entity:getInstance()

    if
        instance and
        instance:getZone():getID() == xi.zone.EVERBLOOM_HOLLOW and
        instance:getName() == dungeons.instanceName
    then
        return instance
    end

    return nil
end

local function ratstailCount(player)
    local count = 0
    for _, item in ipairs(player:findItems(xi.item.RATSTAIL_EXPLOSIVE, xi.inv.TEMP_ITEMS)) do
        -- Retail represents each explosive as a distinct quantity-one record,
        -- but sum quantities so an unexpected stacked record cannot bypass the
        -- personal cap or make an item-consumption check disagree with storage.
        count = count + item:getQuantity()
    end

    return count
end

local function wallVar(doorId)
    return 'dungeonsWall' .. doorId
end

function dungeons.getDirectWall(actorId)
    return directWalls[actorId]
end

function dungeons.onDirectWallTrigger(player, npc)
    local instance = getDungeonsInstance(npc)
    local wall     = directWalls[npc:getID()]

    if
        not instance or
        not wall or
        instance:getLocalVar(wallVar(wall.door)) == 1
    then
        return
    end

    if ratstailCount(player) == 0 then
        player:messageSpecial(ID.text.DUNGEONS_NO_RATSTAILS, xi.item.RATSTAIL_EXPLOSIVE, xi.item.JAR_OF_FIRESAND, 6, 3)
        return
    end

    player:startEvent(wall.event, unpack(wall.params))
end

function dungeons.onDirectWallEventFinish(player, csid, option, npc)
    local instance = getDungeonsInstance(npc)
    local wall     = directWalls[npc:getID()]

    if
        not instance or
        not wall or
        csid ~= wall.event or
        option ~= 1 or
        instance:getLocalVar(wallVar(wall.door)) == 1 or
        ratstailCount(player) == 0
    then
        return
    end

    -- Incoming 0x01E observations after every successful event remove one
    -- separate item-2760 temporary slot.  The state guard makes repeated 0x05B
    -- traffic idempotent instead of charging a retransmission twice.
    player:delItem(xi.item.RATSTAIL_EXPLOSIVE, 1, xi.inv.TEMP_ITEMS)
    instance:setLocalVar(wallVar(wall.door), 1)

    local door = GetNPCByID(wall.door, instance)
    if door then
        -- Subsequent 0x00E observations prove persistent animation 8; closed
        -- observations use animation 9.
        door:setAnimation(8)
    end
end

function dungeons.onDetonatorTrigger(player, npc)
    local instance = getDungeonsInstance(npc)
    if not instance then
        return
    end

    if instance:getLocalVar('dungeonsGreenArmed') == 1 then
        player:messageSpecial(ID.text.DUNGEONS_FIRESAND_ATTACHED, 1, xi.item.JAR_OF_FIRESAND, 6, 3)
    elseif instance:getLocalVar('dungeonsDetonatorTutorial') == 0 then
        player:startEvent(31)
    else
        -- Retail event 33 asks to attach firesand.  No 0x020 ever creates item
        -- 947, so the firesand supply is intentionally virtual.
        player:startEvent(33, 2760, 1, 6, 3, 0, 0, 0, 0)
    end
end

function dungeons.onDetonatorEventFinish(player, csid, option, npc)
    local instance = getDungeonsInstance(npc)
    if not instance then
        return
    end

    if csid == 31 then
        instance:setLocalVar('dungeonsDetonatorTutorial', 1)
    elseif
        csid == 33 and
        option == 1 and
        instance:getLocalVar('dungeonsGreenArmed') == 0
    then
        instance:setLocalVar('dungeonsGreenArmed', 1)
        player:messageSpecial(ID.text.DUNGEONS_FIRESAND_ATTACHED, 1, xi.item.JAR_OF_FIRESAND, 6, 3)
    end
end

function dungeons.onSwitchTrigger(player, npc)
    local instance = getDungeonsInstance(npc)
    if not instance then
        return
    end

    local switchOffset = npc:getID() - ID.npc.DUNGEONS_SWITCH

    if switchOffset ~= 1 then
        -- Red (offset 0) and blue (offset 2) were explicitly observed returning
        -- no response.  Their unrecorded detonator routes remain capture leads.
        player:messageSpecial(ID.text.DUNGEONS_NO_RESPONSE, switchOffset, xi.item.JAR_OF_FIRESAND, 6, 3)
    elseif instance:getLocalVar('dungeonsGreenActivated') == 1 then
        player:messageSpecial(ID.text.DUNGEONS_SWITCH_ACTIVATED, 1, xi.item.JAR_OF_FIRESAND, 6, 3)
    elseif instance:getLocalVar('dungeonsGreenArmed') == 1 then
        player:startEvent(36, 1, xi.item.JAR_OF_FIRESAND, 6, 3, 0, 0, 0, 0)
    else
        player:messageSpecial(ID.text.DUNGEONS_NO_RESPONSE, 1, xi.item.JAR_OF_FIRESAND, 6, 3)
    end
end

function dungeons.onSwitchEventFinish(player, csid, option, npc)
    local instance = getDungeonsInstance(npc)
    if
        not instance or
        npc:getID() ~= ID.npc.DUNGEONS_SWITCH + 1 or
        csid ~= 36 or
        option ~= 1 or
        instance:getLocalVar('dungeonsGreenArmed') == 0 or
        instance:getLocalVar('dungeonsGreenActivated') == 1
    then
        return
    end

    instance:setLocalVar('dungeonsGreenActivated', 1)

    local greenWall = GetNPCByID(17129686, instance)
    if greenWall then
        -- `_ke5` changed from animation 9 to 8 after retail event 36 and stayed
        -- open on every later 0x00E observation.
        greenWall:setAnimation(8)
    end

    player:messageSpecial(ID.text.DUNGEONS_DISTANT_EXPLOSION, 1, xi.item.JAR_OF_FIRESAND, 6, 3)
end

function dungeons.onGoblinDeath(mob)
    local instance = getDungeonsInstance(mob)
    local offset   = mob:getID() - ID.mob.DUNGEONS_GOBLIN

    if not instance or offset < 0 or offset > 1 then
        return
    end

    -- The historical paired ground actors 17129630/31 drifted to current
    -- qm1/qm2 17129634/35.  Both captured kills of Goblin 17129611 used the
    -- second actor, event 100, and a fixed count of three.
    local dropId = ID.npc.DUNGEONS_DROP_OFFSET + offset
    local drop   = GetNPCByID(dropId, instance)

    instance:setLocalVar('dungeonsDrop' .. offset, 3)
    if drop then
        drop:setPos(mob:getXPos(), mob:getYPos(), mob:getZPos(), mob:getRotPos())
        drop:setStatus(xi.status.NORMAL)
    end
end

function dungeons.onDropTrigger(player, npc)
    local instance = getDungeonsInstance(npc)
    if not instance then
        return
    end

    local offset = npc:getID() - ID.npc.DUNGEONS_DROP_OFFSET
    local count  = instance:getLocalVar('dungeonsDrop' .. offset)
    if count <= 0 then
        return
    end

    -- Retail sends both this 0x02A and event 100 `(count,count,6,3)`.
    player:messageSpecial(ID.text.DUNGEONS_RATSTAILS_ON_GROUND, xi.item.RATSTAIL_EXPLOSIVE, count, 6, 3)
    player:startEvent(100, count, count, 6, 3, 0, 0, 0, 0)
end

function dungeons.onDropEventFinish(player, csid, option, npc)
    local instance = getDungeonsInstance(npc)
    if not instance or csid ~= 100 or option ~= 101 then
        -- Option 999 is the observed non-mutating decline.
        return
    end

    local offset = npc:getID() - ID.npc.DUNGEONS_DROP_OFFSET
    local var    = 'dungeonsDrop' .. offset
    local count  = instance:getLocalVar(var)

    if count <= 0 or ratstailCount(player) >= 3 then
        return
    end

    if player:addTempItem(xi.item.RATSTAIL_EXPLOSIVE) then
        player:messageSpecial(ID.text.DUNGEONS_RATSTAIL_OBTAINED, xi.item.RATSTAIL_EXPLOSIVE, count, 6, 3)
        count = count - 1
        instance:setLocalVar(var, count)

        if count == 0 then
            npc:setStatus(xi.status.DISAPPEAR)
        end
    end
end

function dungeons.onExitTrigger(player, npc)
    if getDungeonsInstance(npc) then
        player:startEvent(38)
    end
end

function dungeons.onExitEventFinish(player, csid, option, npc)
    local instance = getDungeonsInstance(npc)
    if
        instance and
        csid == 38 and
        option == 1 and
        instance:getLocalVar('dungeonsExitUsed') == 0
    then
        -- BG Wiki oldid 732849 independently states that one participant finding
        -- the exit ends the mission for the party.
        instance:setLocalVar('dungeonsExitUsed', 1)
        instance:complete()
    end
end

return dungeons
