-----------------------------------
-- Assault: Troll Fugitives
-- Instance: 6302
-- Objective: Defeat all 15 Broken Troll Soldiers
-----------------------------------
-- Evidence boundary:
-- * PacketViewer full-log SHA-256
--   9be45f96ec4122b0e73d0ecb5bfadb6cea8756f7686a33acf4e6c1b87d81ac85
--   binds the entry vector, 15 actor IDs, observed levels, completion message,
--   Rune/Lockbox positions, event 100/102 exit, and one reward realization.
-- * Caplog SHA-256
--   d5233a2232939f668eb776d37427e045086ac924f292068f9d0bdda27533f285
--   corroborates the objective, 30-minute limit, H-9 release, two-person
--   leader reward of 1100 points, ??? axe, Hi-Potion +3 and Hi-Ether Tank.
-- * Community documentation supplies the 25-75% wounded-start envelope and
--   reward catalog.  It does not establish reward or wounded-HP probabilities.

local content = InstanceAssault:new(
{
    zoneID           = xi.zone.LEBROS_CAVERN,
    assaultID        = xi.assault.mission.TROLL_FUGITIVES,
    instanceID       = xi.assault.instance.TROLL_FUGITIVES,
    assaultArea      = xi.assault.assaultArea.LEBROS_CAVERN,
    requiredOrders   = xi.ki.LEBROS_ASSAULT_ORDERS,

    -- Incoming 0x00E binds identity and position: the legacy instance script
    -- placed both actors elsewhere and on opposite sides of the H-9 endpoint.
    runeOfReleasePos = { x = -381.000, y = -10.000, z = 86.000, rot = 192 },
    ancientBoxPos    = { x = -379.000, y = -10.000, z = 86.000, rot = 192 },
    releasePos       = { x = 7, z = 8 },

    suggestedLevel   = 70,
    basePoints       = 1000,
    requiredProgress = 15,

    entranceParams   =
    {
        instanceID   = xi.assault.instance.TROLL_FUGITIVES,
        -- Direct Runic Seal event 203 capture.  The final three values are the
        -- party/zone context present in retail's eight-parameter event packet.
        entryEvent   = { 203, 23, -4, 0, 70, 2, 1, 4095, 131162 },
        confirmEvent = { 203, 4 },
        memberEvent  = { 208, 0 },
    },
})

content.mobs =
{
    { baseID = 17035310, offset = 14 },
}

content.loot =
{
    appraisalReward =
    {
        {
            -- Preserve the pre-existing LSB catalog/weights.  The capture proves
            -- only that ??? Axe can be selected, not these probabilities.
            { itemId = xi.item.UNAPPRAISED_AXE,       weight = 3000 },
            { itemId = xi.item.UNAPPRAISED_POLEARM,   weight = 2000 },
            { itemId = xi.item.UNAPPRAISED_HEADPIECE, weight = 1000 },
            { itemId = xi.item.UNAPPRAISED_BOX,       weight = 4000 },
        },
    },

    bonusLoot =
    {
        {
            { itemId = xi.item.HI_POTION_P3, weight = 8000 },
            { itemId = xi.item.NONE,         weight = 2000 },
        },

        {
            -- Both community references name Hi-Reraiser; the legacy Lebros
            -- table incorrectly used the ordinary Reraiser.  No drop-rate claim
            -- is drawn from the single capture, which did not realize this slot.
            { itemId = xi.item.HI_RERAISER, weight = 2000 },
            { itemId = xi.item.NONE,        weight = 8000 },
        },

        {
            { itemId = xi.item.HI_POTION_TANK, weight = 1000 },
            { itemId = xi.item.NONE,           weight = 9000 },
        },

        {
            { itemId = xi.item.HI_ETHER_TANK, weight = 1000 },
            { itemId = xi.item.NONE,          weight = 9000 },
        },
    },
}

return content:register()
