-----------------------------------
-- Area: Appolyon
-- Name: SE Apollyon
-- !addkeyitem black_card
-- !addkeyitem cosmo_cleanse
-- !additem 1909
-- !additem 1910
-- !additem 1987
-- !additem 1988
-- !pos 600 -0.5 -600 38
-----------------------------------
local ID = zones[xi.zone.APOLLYON]
-----------------------------------

if not xi.limbus.isEnabled() then
    return xi.limbus.disabledContent('central_apollyon')
end

local content = Limbus:new({
    zoneId           = xi.zone.APOLLYON,
    battlefieldId    = xi.battlefield.id.CENTRAL_APOLLYON,
    maxPlayers       = 18,
    timeLimit        = utils.minutes(30),
    index            = 4,
    area             = 5,
    entryNpcs        = { '_12i', '_127' },
    requiredKeyItems = { xi.keyItem.COSMO_CLEANSE, { xi.keyItem.RED_CARD, xi.keyItem.BLACK_CARD }, message = ID.text.YOU_INSERT_THE_CARD_POLISHED },
    requiredItems    = { xi.item.SMALT_CHIP, xi.item.SMOKY_CHIP, xi.item.CHARCOAL_CHIP, xi.item.MAGENTA_CHIP },
    name             = 'CENTRAL_APOLLYON',
    lootCrateId      = ID.npc.CENTRAL_LOOT_CRATE,

    -- Packet analysis legacy-limbus-completion-titles-v3-current-lsb-20260718.json
    -- (SHA-256 34e19e5fb28559aed274246ab97953bb045cb001608b4c2962b86eb9c24c3e61)
    -- bounds source artifact e289397c1abe3326da191879d0e3954e34b4495731899ba31909dc232a8e1716
    -- / observation ef2a728e165fb4a0b2dd1ef8a868909306a01a8369f82ffee40ee3e7c93669c0:
    -- CLISTATUS changes 467 -> 468 across reward 19039, win 19061, event end 19127,
    -- and following status 19596.  This uses LSB's completion-scoped title seam; the
    -- capture does not distinguish boss-death timing from event-finish timing.
    title = xi.title.APOLLYON_RAVAGER,
})

function content:onEntryEventUpdate(player, csid, option, npc)
    if Battlefield.onEntryEventUpdate(self, player, csid, option, npc) then
        if npc:getName() == '_12i' then
            self.exitLocation = 1
            self.lossEventParams  = { [5] = 1 }
        else
            self.exitLocation = 0
            self.lossEventParams  = {}
        end
    end
end

content.groups =
{
    {
        mobs       = { 'Proto-Omega' },
        stationary = true,
        death      = function(battlefield, mob, count)
            npcUtil.showCrate(GetNPCByID(ID.npc.CENTRAL_LOOT_CRATE))
        end,
    },

    {
        mobs    = { 'Gunpod' },
        spawned = false,
    }
}

content.loot =
{
    [ID.npc.CENTRAL_LOOT_CRATE] =
    {
        {
            quantity = 5,
            { itemId = xi.item.ANCIENT_BEASTCOIN,          weight = 10000 },
        },

        {
            quantity = 2,
            { itemId = xi.item.PIECE_OF_OMEGAS_EYE,        weight =  3250 }, -- Homam Zucchetto (Head)
            { itemId = xi.item.SEGMENT_OF_OMEGAS_FORELEG,  weight =  2250 }, -- Homam Manopolas (Hands)
            { itemId = xi.item.SEGMENT_OF_OMEGAS_HIND_LEG, weight =  2250 }, -- Homam Cosciales (Legs)
            { itemId = xi.item.SEGMENT_OF_OMEGAS_TAIL,     weight =  2250 }, -- Homam Gambieras (Feet)
        },

        {
            { itemId = xi.item.NONE,                       weight =  7500 },
            { itemId = xi.item.PIECE_OF_OMEGAS_HEART,      weight =  2500 }, -- Homam Corazza (Body)
        },
    },
}

return content:register()
