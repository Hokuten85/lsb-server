-----------------------------------
-- Assault: Wamoura Farm Raid
-- Instance: 6306
-- Objective: Defeat every Ranch Wamouracampa or its evolved Ranch Wamoura
-----------------------------------
-- Evidence boundary:
-- * Packet analysis artifact SHA-256
--   21d26ebbad3037e2ce5b52562b8df4b34895b09ac287e5a96a29c06de56dc305
--   binds the 2019 Eclosion actor envelope and Rune/Lockbox entities, positions,
--   headings, and event 100/102 transaction.
-- * BG Wiki permanent revision 718265 is the preferred playable baseline for
--   the 17 objectives, level 70, 30-minute limit, and reward categories.
-- * FFXIclopedia's walkthrough and a player-authored SE forum guide instead say
--   16 objectives.  Keep the denominator and entry/reward details as explicit
--   leads until a complete current-retail entry plus widescan capture resolves
--   that conflict; do not describe those values as packet-proven.

local content = InstanceAssault:new(
{
    zoneID           = xi.zone.LEBROS_CAVERN,
    assaultID        = xi.assault.mission.WAMOURA_FARM_RAID,
    instanceID       = xi.assault.instance.WAMOURA_FARM_RAID,
    assaultArea      = xi.assault.assaultArea.LEBROS_CAVERN,
    requiredOrders   = xi.ki.LEBROS_ASSAULT_ORDERS,

    -- Packet-direct incoming 0x00E positions.  The dormant zone instance script
    -- had these actors reversed; event 100 is emitted by the Rune (17035479).
    runeOfReleasePos = { x = 410.415, y = -41.128, z = 300.743, rot = 243 },
    ancientBoxPos    = { x = 414.297, y = -40.642, z = 301.524, rot = 247 },
    releasePos       = { x = 7, z = 8 },

    suggestedLevel   = 70,
    basePoints       = 1166,
    -- BG Wiki's current baseline is intentionally content-scoped because the
    -- five-member 933 value cannot be reproduced by the shared floor formula.
    pointsByPartySize = { 1166, 1166, 1166, 1049, 933, 816 },
    requiredProgress = 17,

    entranceParams   =
    {
        instanceID   = xi.assault.instance.WAMOURA_FARM_RAID,
        -- Standard Lebros event layout plus mission 27/level 70 is provisional:
        -- the available capture begins after entry and cannot bind this vector.
        entryEvent   = { 203, 27, -4, 0, 70, 0, 1 },
        confirmEvent = { 203, 4 },
        memberEvent  = { 208, 0 },
    },
})

-- These ranges contain the 17 canonical Campa spawn rows while deliberately
-- skipping their dormant Wamoura replacement rows (64, 66, 75 and 79).  Each
-- replacement is registered with the instance in SQL and is spawned only by
-- Eclosion, at the parent actor's observed position and heading.
content.mobs =
{
    { baseID = 17035359, offset = 4 }, -- 59-63
    { baseID = 17035365, offset = 0 },
    { baseID = 17035367, offset = 7 }, -- 67-74
    { baseID = 17035376, offset = 2 }, -- 76-78
}

content.loot =
{
    appraisalReward =
    {
        {
            -- BG oldid 718265 lists four categories but no relative rates.
            { itemId = xi.item.UNAPPRAISED_BOX,    weight = 2500 },
            { itemId = xi.item.UNAPPRAISED_AXE,     weight = 2500 },
            { itemId = xi.item.UNAPPRAISED_POLEARM, weight = 2500 },
            { itemId = xi.item.UNAPPRAISED_SWORD,   weight = 2500 },
        },
    },

    -- BG oldid 718265 lists Hi-Ether Tank twice, Hi-Potion +3, and Hi-Potion
    -- Tank, but publishes neither rates nor reliable slot multiplicity.  Preserve
    -- the duplicate as a lead rather than silently doubling Ether's weight.  One
    -- explicitly provisional roll keeps the lockbox playable with minimal invented
    -- structure until the post-completion treasure ledger establishes slots/rates.
    bonusLoot =
    {
        {
            { itemId = xi.item.HI_ETHER_TANK,  weight = 2500 },
            { itemId = xi.item.HI_POTION_P3,   weight = 2500 },
            { itemId = xi.item.HI_POTION_TANK, weight = 2500 },
            { itemId = xi.item.NONE,           weight = 2500 },
        },
    },
}

return content:register()
