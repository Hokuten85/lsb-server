-- Evidence: docs/retail-evidence/assault.md#breaking-morale
-----------------------------------
-- Breaking Morale shared mechanics
-----------------------------------
-- PacketViewer full-log SHA-256:
-- 48962f60bebe95c4d70e7309575760e8af588bc51eaafceafb4718664340ad46
-- Directly binds crate 17047813 -> item 222, crate 17047814 -> item 542,
-- Illusion removal on pickup, Trainer event 104/confiscation, and the prison
-- vector.  BG Wiki/FFXIclopedia supply the unobserved six fixed crate contents
-- and the rule that confiscated supplies return to their original crates.
-----------------------------------
local ID = zones[xi.zone.MAMOOL_JA_TRAINING_GROUNDS]

local breakingMorale = {}

breakingMorale.carriedVar = 'BreakingMoraleSupplies'
breakingMorale.deliveredVar = 'BreakingMoraleDelivered'

breakingMorale.supplies =
{
    [17047813] = { itemId = xi.item.FIGHTING_FISH_TANK,       mask = 0x01 },
    [17047814] = { itemId = xi.item.WILD_RABBIT_TAIL,          mask = 0x02 },
    [17047815] = { itemId = xi.item.DIVINATION_SPHERE,         mask = 0x04 },
    [17047816] = { itemId = xi.item.GOBLIN_DIE,                mask = 0x08 },
    [17047817] = { itemId = xi.item.GILT_GLASSES,              mask = 0x10 },
    [17047818] = { itemId = xi.item.TORN_EPISTLE,              mask = 0x20 },
    [17047819] = { itemId = xi.item.PIECE_OF_ATTOHWA_GINSENG,  mask = 0x40 },
    [17047820] = { itemId = xi.item.MAMOOL_JA_COLLAR,           mask = 0x80 },
}

local function forEachCarried(player, callback)
    local carried = player:getLocalVar(breakingMorale.carriedVar)
    local count   = 0

    for npcId, supply in pairs(breakingMorale.supplies) do
        if bit.band(carried, supply.mask) ~= 0 then
            callback(npcId, supply)
            count = count + 1
        end
    end

    return count
end

breakingMorale.acquireSupply = function(player, npc)
    local instance = player:getInstance()
    local supply   = breakingMorale.supplies[npc:getID()]
    if
        not instance or
        instance:getZone():getID() ~= xi.zone.MAMOOL_JA_TRAINING_GROUNDS or
        instance:getName() ~= 'breaking_morale' or
        not supply or
        npc:getStatus() ~= xi.status.NORMAL
    then
        return false
    end

    local carried = player:getLocalVar(breakingMorale.carriedVar)
    if bit.band(carried, supply.mask) ~= 0 then
        return false
    end

    -- Set the guard before changing visible state.  The audited run contains a
    -- repeated 0x01A for crate 17047814; this makes that retry idempotent.
    player:setLocalVar(breakingMorale.carriedVar, bit.bor(carried, supply.mask))
    if not player:addTempItem(supply.itemId) then
        player:setLocalVar(breakingMorale.carriedVar, carried)
        return false
    end

    player:delStatusEffect(xi.effect.ILLUSION)
    npc:setStatus(xi.status.DISAPPEAR)
    player:messageSpecial(ID.text.TEMP_ITEM_OBTAINED, supply.itemId)
    return true
end

breakingMorale.deliverSupplies = function(player)
    local instance = player:getInstance()
    if
        not instance or
        instance:getZone():getID() ~= xi.zone.MAMOOL_JA_TRAINING_GROUNDS or
        instance:getName() ~= 'breaking_morale'
    then
        return 0
    end

    local count = forEachCarried(player, function(_, supply)
        if player:hasItem(supply.itemId, xi.inv.TEMP_ITEMS) then
            player:delItem(supply.itemId, 1, xi.inv.TEMP_ITEMS)
        end
    end)

    player:setLocalVar(breakingMorale.carriedVar, 0)
    instance:setLocalVar(
        breakingMorale.deliveredVar,
        instance:getLocalVar(breakingMorale.deliveredVar) + count)

    -- FFXIclopedia's walkthrough says Recruits disengage once Quhaaja accepts
    -- the package.  This is community baseline behavior, not directly isolated
    -- by the audited packet run.
    if count > 0 then
        for _, mob in pairs(instance:getMobs()) do
            mob:clearEnmityForEntity(player)
        end
    end

    return count
end

breakingMorale.confiscateSupplies = function(player)
    local instance = player:getInstance()
    if
        not instance or
        instance:getZone():getID() ~= xi.zone.MAMOOL_JA_TRAINING_GROUNDS or
        instance:getName() ~= 'breaking_morale'
    then
        return 0
    end

    local count = forEachCarried(player, function(npcId, supply)
        if player:hasItem(supply.itemId, xi.inv.TEMP_ITEMS) then
            player:delItem(supply.itemId, 1, xi.inv.TEMP_ITEMS)
        end

        -- Wiki baseline: Trainers return every confiscated package to the same
        -- chest.  The capture proves removal/message, but not this respawn step.
        local crate = GetNPCByID(npcId, instance)
        if crate then
            crate:setStatus(xi.status.NORMAL)
        end
    end)

    player:setLocalVar(breakingMorale.carriedVar, 0)
    return count
end

breakingMorale.finishTrainerCatch = function(player)
    local instance = player:getInstance()
    if
        not instance or
        instance:getZone():getID() ~= xi.zone.MAMOOL_JA_TRAINING_GROUNDS or
        instance:getName() ~= 'breaking_morale' or
        player:getLocalVar('BreakingMoraleCatchPending') == 0
    then
        return false
    end

    player:setLocalVar('BreakingMoraleCatchPending', 0)
    local confiscated = breakingMorale.confiscateSupplies(player)
    player:delStatusEffect(xi.effect.ILLUSION)
    player:disengage()

    for _, mob in pairs(instance:getMobs()) do
        mob:clearEnmityForEntity(player)
    end

    -- Three independent outgoing 0x015 packets after Trainer event 104 bind
    -- this exact prison destination and rotation.
    player:setPos(51.827, 1.776, -293.913, 66)
    player:messageText(player, ID.text.STRANGE_MAGIC, true)
    if confiscated > 0 then
        player:messageText(player, ID.text.SUPPLIES_MISSING, true)
    end

    return true
end

return breakingMorale
