-----------------------------------
-- Area: Everbloom_Hollow
-----------------------------------
zones = zones or {}

zones[xi.zone.EVERBLOOM_HOLLOW] =
{
    text =
    {
        ITEM_CANNOT_BE_OBTAINED       = 6386, -- You cannot obtain the <item>. Come back after sorting your inventory.
        ITEM_OBTAINED                 = 6394, -- Obtained: <item>.
        GIL_OBTAINED                  = 6395, -- Obtained <number> gil.
        KEYITEM_OBTAINED              = 6397, -- Obtained key item: <keyitem>.
        CARRIED_OVER_POINTS           = 7005, -- You have carried over <number> login point[/s].
        LOGIN_CAMPAIGN_UNDERWAY       = 7006, -- The [/January/February/March/April/May/June/July/August/September/October/November/December] <number> Login Campaign is currently underway!
        LOGIN_NUMBER                  = 7007, -- In celebration of your most recent login (login no. <number>), we have provided you with <number> points! You currently have a total of <number> points.
        MEMBERS_LEVELS_ARE_RESTRICTED = 7027, -- Your party is unable to participate because certain members' levels are restricted.

        -- Incoming 0x036 observations from packet artifact SHA-256
        -- c33ef97da0f8fc30ca7a10af8f3cd60d0044cc8d080df3d73be13b719e826d9b.
        -- The general-fallen messages used historical actor 17129623, which is not
        -- the same actor in current DAT/SQL; retain their IDs without forging a sender.
        NATION_ZAZARG_DEFEATED        = 7358,
        NATION_ROMAA_BOSS             = 7365,
        NATION_GWAJBOJ_APPEAR         = 7367,
        NATION_GWAJBOJ_BATTLE_DANCE   = 7368,
        NATION_GWAJBOJ_INVINCIBLE     = 7369,
        NATION_GWAJBOJ_DEFEATED       = 7370,
        NATION_RONGELOUTS_FALLEN      = 7372,
        NATION_ZAZARG_FALLEN          = 7373,
    },
    mob =
    {
        NATION_ALLY_OFFSET  = GetFirstID('Rongelouts_N_Distaud'),
        NATION_BOSS         = GetFirstID('One-eyed_Gwajboj'),
        NATION_ENEMY_OFFSET = GetFirstID('Orcish_Gladiator'),
    },
    npc =
    {
    },
}

return zones[xi.zone.EVERBLOOM_HOLLOW]
