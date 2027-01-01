-----------------------------------
-- Area: Everbloom_Hollow
-----------------------------------
zones = zones or {}

zones[xi.zone.EVERBLOOM_HOLLOW] =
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

        -- Incoming 0x036 observations from packet artifact SHA-256
        -- c33ef97da0f8fc30ca7a10af8f3cd60d0044cc8d080df3d73be13b719e826d9b.
        -- The general-fallen messages used historical actor 17129623, which is not
        -- the same actor in current DAT/SQL; retain their IDs without forging a sender.
        NATION_ZAZARG_DEFEATED        = 7359,
        NATION_ROMAA_BOSS             = 7366,
        NATION_GWAJBOJ_APPEAR         = 7368,
        NATION_GWAJBOJ_BATTLE_DANCE   = 7369,
        NATION_GWAJBOJ_INVINCIBLE     = 7370,
        NATION_GWAJBOJ_DEFEATED       = 7371,
        NATION_RONGELOUTS_FALLEN      = 7373,
        NATION_ZAZARG_FALLEN          = 7374,

        -- Current-DAT equivalents of retail 0x02A message observations 40153,
        -- 40154, 40157, 40158, 40165, 40167, and 40170.  Packet SHA
        -- 974ccf94637d0fb4975796a311fdf3530eac361d807b77be4530088975dfac44;
        -- normalized SHA 4e193ae057ef1474873f97cb58936aef93566b60a570fe32762ce6665c5a326e.
        DUNGEONS_FIRESAND_ATTACHED     = 7406,
        DUNGEONS_NO_RESPONSE           = 7407,
        DUNGEONS_DISTANT_EXPLOSION     = 7410,
        DUNGEONS_SWITCH_ACTIVATED      = 7411,
        DUNGEONS_RATSTAILS_ON_GROUND   = 7418,
        DUNGEONS_RATSTAIL_OBTAINED     = 7420,
        DUNGEONS_NO_RATSTAILS          = 7423,
    },
    mob =
    {
        NATION_ALLY_OFFSET  = GetFirstID('Rongelouts_N_Distaud'),
        NATION_BOSS         = GetFirstID('One-eyed_Gwajboj'),
        NATION_ENEMY_OFFSET = GetFirstID('Orcish_Gladiator'),
        DUNGEONS_GIDDY_BOMB = GetFirstID('Giddy_Bomb'),
        DUNGEONS_GOBLIN     = GetFirstID('Goblin_Reaver'),
    },
    npc =
    {
        -- These are current physical-zone rows.  Historical 2021 qms after the
        -- architecture block are five IDs lower; the two early drop qms are four
        -- IDs lower.  The instance loader deliberately preserves these physical
        -- packet actors while using overlay 662.
        DUNGEONS_DROP_OFFSET = GetFirstID('qm1'),
        DUNGEONS_DOOR_MASTER = GetFirstID('DOOR_MASTER'),
        DUNGEONS_QM_OFFSET   = GetFirstID('qm3'),
        DUNGEONS_SWITCH      = GetFirstID('Switch'),
        DUNGEONS_EXIT        = GetFirstID('qm30'),
    },
}

return zones[xi.zone.EVERBLOOM_HOLLOW]
