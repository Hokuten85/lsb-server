-----------------------------------
-- Area: Walk_of_Echoes
-----------------------------------
zones = zones or {}

zones[xi.zone.WALK_OF_ECHOES] =
{
    text =
    {
        ITEM_CANNOT_BE_OBTAINED       = 6387, -- You cannot obtain the <item>. Come back after sorting your inventory.
        ITEM_OBTAINED                 = 6395, -- Obtained: <item>.
        GIL_OBTAINED                  = 6396, -- Obtained <number> gil.
        KEYITEM_OBTAINED              = 6398, -- Obtained key item: <keyitem>.
        NOTHING_OUT_OF_ORDINARY       = 6409, -- There is nothing out of the ordinary here.
        CARRIED_OVER_POINTS           = 7006, -- You have carried over <number> login point[/s].
        LOGIN_CAMPAIGN_UNDERWAY       = 7007, -- The [/January/February/March/April/May/June/July/August/September/October/November/December] <number> Login Campaign is currently underway!
        LOGIN_NUMBER                  = 7008, -- In celebration of your most recent login (login no. <number>), we have provided you with <number> points! You currently have a total of <number> points.
        MEMBERS_LEVELS_ARE_RESTRICTED = 7028, -- Your party is unable to participate because certain members' levels are restricted.
        CANNOT_PROGRESS_MISSION       = 7052, -- You are unable to make further progress in Rhapsodies of Vana'diel due to an event occurring in the [Chains of Promathia/Treasures of Aht Urhgan/Wings of the Goddess/Seekers of Adoulin/Rise of the Zilart] missions.
        CANNOT_PROGRESS_QUEST         = 7053, -- You are unable to make further progress in Rhapsodies of Vana'diel due to an event occurring in the quest [Champion of the Dawn/A Forbidden Reunion].
        -- July 2026 installed-client extraction: UpdateExtractor/res_current2/dialog-table-182.xml
        -- SHA-256 800e17baa10dd03691f0888e1509b5f5ad77a645bfc818776c3207054fb9abee.
        -- These are consumed by the shared battlefield entry path used by packet-proven battlefield 388.
        MEMBERS_OF_YOUR_PARTY         = 7624, -- Currently, <number> members of your party (including yourself) have clearance to enter the battlefield.
        MEMBERS_OF_YOUR_ALLIANCE      = 7625, -- Currently, <number> members of your alliance (including yourself) have clearance to enter the battlefield.
        TIME_LIMIT_FOR_THIS_BATTLE_IS = 7627, -- The time limit for this battle is <number> minutes.
        ENTERING_THE_BATTLEFIELD_FOR  = 7689, -- Entering the battlefield for [When Wills Collide/Maiden of the Dusk/Champion of the Dawn/A Forbidden Reunion/]!
        PARTY_MEMBERS_HAVE_FALLEN     = 7663, -- All party members have fallen in battle. Now leaving the battlefield.
        THE_PARTY_WILL_BE_REMOVED     = 7670, -- If all party members' HP are still zero after # minute[/s], the party will be removed from the battlefield.
        GATHERED_DAWNDROPS_LIGHT      = 7983, -- The gathered dawndrops unleash a brilliant light, melding together to form <keyitem>!
        RETRACED_ALL_JUNCTIONS        = 7984, -- You have retraced all junctions of eventualities. Hasten back to where Cait Sith and Lilisette await.
        -- A Forbidden Reunion's 2021 capture emitted historical dialog ID 8233
        -- (full.log SHA-256 b1e5c840fe3320df78a32431bfba07e9102b02a8353b2fe87f912155371824d4).
        -- The July 2026 installed-client dialog table above maps this text to 8257;
        -- using the historical ID now displays unrelated Cait Sith dialogue.
        ATOMOS_UNLOCKED               = 8258, -- You are now able to summon Atomos.
    },
    mob =
    {
        -- NPC DB capture SHA-256 49829dc8c2b7d5fa90608817f763935acc3b6e1ff79ee5be3a430acc36f923ac.
        CAIT_SITH_CHAMPION = 17523197,
        -- Historical capture NPC DB SHA-256
        -- 2a0bdd9b50670ab57a0f973c6f3b2efc0f0e5c7a60435d3b1e31fa256485508c.
        -- Combat actors precede the later client entity-ID shift, so these IDs remain stable.
        LILISETTE_FORBIDDEN = 17523198,
        GLOOMTALON          = 17523201,
        GLOOMSCALE          = 17523202,
    },
    npc =
    {
    },
}

return zones[xi.zone.WALK_OF_ECHOES]
