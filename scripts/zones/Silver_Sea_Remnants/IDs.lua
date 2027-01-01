-----------------------------------
-- Area: Silver_Sea_Remnants
-----------------------------------
zones = zones or {}

zones[xi.zone.SILVER_SEA_REMNANTS] =
{
    text =
    {
        ITEM_CANNOT_BE_OBTAINED       = 6387, -- You cannot obtain the <item>. Come back after sorting your inventory.
        ITEM_OBTAINED                 = 6395, -- Obtained: <item>.
        GIL_OBTAINED                  = 6396, -- Obtained <number> gil.
        KEYITEM_OBTAINED              = 6398, -- Obtained key item: <keyitem>.
        CARRIED_OVER_POINTS           = 7006, -- You have carried over <number> login point[/s].
        LOGIN_CAMPAIGN_UNDERWAY       = 7007, -- The [/January/February/March/April/May/June/July/August/September/October/November/December] <number> Login Campaign is currently underway!
        LOGIN_NUMBER                  = 7008, -- In celebration of your most recent login (login no. <number>), we have provided you with <number> points! You currently have a total of <number> points.
        MEMBERS_LEVELS_ARE_RESTRICTED = 7028, -- Your party is unable to participate because certain members' levels are restricted.
        -- Packet evidence report SHA256:
        -- 99875FDF769E9E3CAF7C4263411CB447672D54284C746EA133E3B2FFF965BD7D
        TEMP_ITEM                     = 7066, -- Obtained temporary item: <item>.
        CELL_OFFSET                   = 7232, -- Main Weapon/Sub-Weapon restriction removed.
        HAVE_TEMP_ITEM                = 7254, -- You already have that temporary item.
        MISSION_FAILED                = 7428, -- The mission has failed. Leaving area.
    },
    mob =
    {
    },
    npc =
    {
        -- Packet evidence report SHA256:
        -- 99875FDF769E9E3CAF7C4263411CB447672D54284C746EA133E3B2FFF965BD7D
        -- These are only the nine entities directly observed opening event 2.
        -- This is not a complete spawn pool, lifecycle rule, or initial-crate
        -- routing claim.
        PACKET_OBSERVED_EVENT2_CRATES =
        {
            17088787,
            17088788,
            17088789,
            17088790,
            17088791,
            17088804,
            17088806,
            17088811,
            17088818,
        },

        -- Retail 0x00E identifies this C1 crate in the central start room.
        -- The companion caplog shows ten direct cell-pool additions whose
        -- fixed/random envelope matches xi.salvage.onTriggerCrate.
        PACKET_OBSERVED_C1_CRATE = 17088823,

        -- Event-2 packets place this value in unused-looking slots.  Packet
        -- presence is proven; client presentation/selectability remains a lead.
        TEMP_BOX_EMPTY_ITEM = xi.item.CAGE_OF_S_REMNANTS_FIREFLIES,
    },
}

return zones[xi.zone.SILVER_SEA_REMNANTS]
