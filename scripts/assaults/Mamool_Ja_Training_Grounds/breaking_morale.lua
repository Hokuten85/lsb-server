-----------------------------------
-- Assault: Breaking Morale
-- Instance: 6603
-- Objective: Deliver Mamool Ja supplies to Quhaaja
-----------------------------------
-- Evidence boundary:
-- * PacketViewer full-log SHA-256
--   48962f60bebe95c4d70e7309575760e8af588bc51eaafceafb4718664340ad46
--   binds instance/zone identity, entry, actors, two crate items, Illusion,
--   Trainer catches, two-package completion, 933 AP, and one reward realization.
-- * Caplog SHA-256
--   1fbbf30c7377358f1c7a58b2b8d805eb33c45ef32efbe753af5a33792b72f948
--   corroborates the 15-minute mission and player-visible sequence.
-- * BG Wiki oldid 745481 and FFXIclopedia provide the remaining fixed supply
--   mapping, minimum-one completion rule, confiscation restoration, Illusion
--   damage, and reward catalog.  Unobserved probabilities remain provisional.

local breakingMorale = require('scripts/zones/Mamool_Ja_Training_Grounds/globals/breaking_morale')

local content = InstanceAssault:new(
{
    zoneID         = xi.zone.MAMOOL_JA_TRAINING_GROUNDS,
    assaultID      = xi.assault.mission.BREAKING_MORALE,
    instanceID     = xi.assault.instance.BREAKING_MORALE,
    assaultArea    = xi.assault.assaultArea.MAMOOL_JA_TRAINING_GROUNDS,
    requiredOrders = xi.ki.MAMOOL_JA_ASSAULT_ORDERS,

    -- Incoming 0x00E packets after retail completion bind these exact actors.
    runeOfReleasePos = { x = 18.000, y = 2.017, z = -136.000, rot = 65 },
    ancientBoxPos    = { x = 20.000, y = 2.030, z = -136.000, rot = 65 },
    releasePos       = { x = 7, z = 6 }, -- H-6; shared message uses A=0

    suggestedLevel = 60,
    basePoints     = 1333, -- all eight supplies; runtime scoring derives partial runs

    entranceParams =
    {
        instanceID   = xi.assault.instance.BREAKING_MORALE,
        -- Direct Runic Seal event 511 capture.  The leader selected option 0.
        -- A multi-client member event was not captured and remains a lead.
        entryEvent   = { 511, 1, -4, 0, 60, 1, 1, 3935, 0 },
        confirmEvent = { 511, 0 },
        memberEvent  = { 511, 0 },
    },
})

content.mobs =
{
    { baseID = 17047610, offset = 17 }, -- 7 Recruits + 11 Trainers
}

content.npcs =
{
    { baseID = 17047812, offset = 9 }, -- Viscous Liquid + 8 crates + Quhaaja
}

content.loot =
{
    appraisalReward =
    {
        {
            -- The capture proves ??? Box can occur.  Community references list
            -- all three categories but do not provide defensible probabilities.
            { itemId = xi.item.UNAPPRAISED_BOX,     weight = 3334 },
            { itemId = xi.item.UNAPPRAISED_POLEARM, weight = 3333 },
            { itemId = xi.item.UNAPPRAISED_SWORD,   weight = 3333 },
        },
    },

    bonusLoot =
    {
        {
            -- Hi-Potion +2 and Hi-Potion Tank are packet-observed.  The 20%
            -- playable baselines below deliberately do not claim retail rates.
            { itemId = xi.item.HI_POTION_P2, weight = 2000 },
            { itemId = xi.item.NONE,         weight = 8000 },
        },
        {
            { itemId = xi.item.HI_POTION_TANK, weight = 2000 },
            { itemId = xi.item.NONE,           weight = 8000 },
        },
        {
            { itemId = xi.item.RERAISER, weight = 2000 },
            { itemId = xi.item.NONE,     weight = 8000 },
        },
    },
}

function content:calculateBasePoints(instance, partySize)
    local delivered = math.min(math.max(instance:getLocalVar(breakingMorale.deliveredVar), 0), 8)

    -- Retail awarded 933 before leader/first-clear bonuses for 2/8 packages in
    -- a three-person run.  floor(800 + delivered*200/3) exactly yields 933 and
    -- the community maximum 1333; multiplying a rounded 66 would yield 932.
    return math.floor(800 + delivered * 200 / 3)
end

function content:onInstanceCreated(instance)
    InstanceAssault.onInstanceCreated(self, instance)
    instance:setLocalVar(breakingMorale.deliveredVar, 0)

    -- Reset all content actors because the same zone entities are reused by
    -- successive instances.  The two unobserved crates are wiki-backed actors.
    for npcId = 17047812, 17047821 do
        local npc = GetNPCByID(npcId, instance)
        if npc then
            npc:setStatus(xi.status.NORMAL)
        end
    end
end

function content:onEventFinish(player, csid, option, npc)
    if csid == 104 then
        breakingMorale.finishTrainerCatch(player)
    end

    -- Failure event 102 has no Rune event target, so the instance callback also
    -- performs the packet-proven exit to Bhaflau Thickets.
    xi.assault.instanceOnEventFinish(player, csid, xi.zone.BHAFLAU_THICKETS)
end

return content:register()
