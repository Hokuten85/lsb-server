-----------------------------------
-- Area: Throne_Room_[S]
-----------------------------------
zones = zones or {}

zones[xi.zone.THRONE_ROOM_S] =
{
    text =
    {
        ITEM_CANNOT_BE_OBTAINED       = 6386, -- You cannot obtain the <item>. Come back after sorting your inventory.
        ITEM_OBTAINED                 = 6394, -- Obtained: <item>.
        GIL_OBTAINED                  = 6395, -- Obtained <number> gil.
        KEYITEM_OBTAINED              = 6397, -- Obtained key item: <keyitem>.
        NOTHING_OUT_OF_ORDINARY       = 6408, -- There is nothing out of the ordinary here.
        CARRIED_OVER_POINTS           = 7005, -- You have carried over <number> login point[/s].
        LOGIN_CAMPAIGN_UNDERWAY       = 7006, -- The [/January/February/March/April/May/June/July/August/September/October/November/December] <number> Login Campaign is currently underway!
        LOGIN_NUMBER                  = 7007, -- In celebration of your most recent login (login no. <number>), we have provided you with <number> points! You currently have a total of <number> points.
        MEMBERS_LEVELS_ARE_RESTRICTED = 7027, -- Your party is unable to participate because certain members' levels are restricted.
        PARTY_MEMBERS_HAVE_FALLEN     = 7944, -- All party members have fallen in battle. Now leaving the battlefield.
        THE_PARTY_WILL_BE_REMOVED     = 7951, -- If all party members' HP are still zero after # minute[/s], the party will be removed from the battlefield.
        GATHERED_DAWNDROPS_LIGHT      = 8241, -- The gathered dawndrops unleash a brilliant light, melding together to form <keyitem>!
        RETRACED_ALL_JUNCTIONS        = 8242, -- You have retraced all junctions of eventualities. Hasten back to where Cait Sith and Lilisette await.
    },
    mob =
    {
        -- Retail packet evidence: ffxi-evidence/analysis/wotg-bonds-of-mythril-playable-scaffold-v1-20260719.json
        -- (SHA-256 1fdbed92a6955f0e1266a18e6d7849e45f012bfc88655276c7ee03297e6aab68).
        -- The capture identifies area-one Klara/Amon/Zeid as 17416214/17416215/17416216;
        -- the database repeats that contiguous trio for each of the three battlefield areas.
        BONDS_OF_MYTHRIL_KLARA = 17416214,
    },
    npc =
    {
    },
}

return zones[xi.zone.THRONE_ROOM_S]
