-----------------------------------
-- Area: Ruhotz_Silvermines
-----------------------------------
zones = zones or {}

zones[xi.zone.RUHOTZ_SILVERMINES] =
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

        -- Fire in the Hole NPC-message IDs are decoded incoming 0x036 observations
        -- from retail-audit artifact
        -- fd3fa91c86b5d1a25051a0dd8a53ab8d8c80a4095bef0ef24428d59ebe7da17f;
        -- 7511 is intentionally omitted
        -- because one occurrence cannot establish its condition or chance.
        FIRE_START_1                  = 7500,
        FIRE_START_2                  = 7501,
        FIRE_STOP_1                   = 7502,
        FIRE_CLEAR_1                  = 7503,
        FIRE_STOP_2                   = 7504,
        FIRE_CLEAR_2                  = 7505,
        FIRE_STOP_3                   = 7506,
        FIRE_CLEAR_3                  = 7507,
        FIRE_STOP_4                   = 7508,
        FIRE_CLEAR_4                  = 7509,
        FIRE_STOP_5                   = 7510,
        FIRE_CLEAR_5                  = 7511,
        FIRE_ADELHEID_DEFEATED        = 7513,
    },
    mob =
    {
        SAPPHIRINE_QUADAV_OFFSET = GetFirstID('Sapphirine_Quadav'),
        DISTORTER_LILISETTE       = GetFirstID('Lilisette'),
        DISTORTER_CAIT_SITH       = GetFirstID('Cait_Sith_Ceithir'),
        DISTORTER_ATOMOS          = GetFirstID('Atomos'),
        FIRE_ADELHEID             = GetFirstID('Adelheid'),
        FIRE_QUADAV_TURRET        = GetFirstID('Quadav_Turret'),
        FIRE_QUADAV_OFFSET        = GetFirstID('Ancient_Quadav'),
    },
    npc =
    {
    },
}

return zones[xi.zone.RUHOTZ_SILVERMINES]
