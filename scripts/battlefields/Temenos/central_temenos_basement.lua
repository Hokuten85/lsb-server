-----------------------------------
-- Area: Temenos
-- Name: Central Temenos 1st Floor
-- !addkeyitem white_card
-- !addkeyitem cosmo_cleanse
-- !pos 580.000 -2.375 104.000 37
-----------------------------------
local ID = zones[xi.zone.TEMENOS]
-----------------------------------

if not xi.limbus.isEnabled() then
    return xi.limbus.disabledContent('central_temenos_basement')
end

local content = Limbus:new({
    zoneId           = xi.zone.TEMENOS,
    battlefieldId    = xi.battlefield.id.CENTRAL_TEMENOS_BASEMENT,
    maxPlayers       = 18,
    timeLimit        = utils.minutes(15),
    index            = 7,
    area             = 8,
    entryNpc         = 'Matter_Diffusion_Module',
    requiredKeyItems = { xi.keyItem.COSMO_CLEANSE, xi.keyItem.WHITE_CARD, message = ID.text.YOU_INSERT_THE_CARD_POLISHED },
    requiredItems    = { xi.item.METAL_CHIP },
    name             = 'CENTRAL_TEMENOS_BASEMENT',
    lootCrateId      = ID.npc.CB_LOOT_CRATE,
    timeExtension    = 5,
})

content.groups =
{
    {
        mobs    = { 'Temenos_Aern' },
        mobMods = { [xi.mobMod.DETECTION] = xi.detects.HEARING },
        mixins =
        {
            require('scripts/mixins/families/aern'),
            require('scripts/mixins/job_special'),
        },

        setup = function(battlefield, mobs)
            local remainingAern = #mobs

            for _, mob in ipairs(mobs) do
                mob:setLocalVar('ALLOW_DROPS', 1)
                -- Analysis/claim/options SHA-256: 3bcb4a661dd56a568344066cf7ecdb5b60d63cb80c434e774974705f6bf2b53d,
                -- b04e80136fc6c53a832da53562ee61af4d5d699be2c8cbcba0e3065efb63edbc,
                -- a82bc3ef748c1e04be573b0079a0c0187a5701a60cbb2ff6aef7e9680e1881d6.
                -- Packets prove at least three reraises and reject 12 seconds; the three-reraise
                -- cap is wiki-seeded and 10 seconds is packet-constrained. Keep the shared 40% roll.
                mob:setLocalVar('AERN_RERAISE_MAX', 3)
                mob:setLocalVar('AERN_RERAISE_DELAY_MS', 10000)
                mob:removeListener('DESPAWN_AERN_TIME')

                -- When the last Aern despawns then spawn the Temenos Ghrah
                mob:addListener('DESPAWN', 'DESPAWN_AERN_GHRAH', function(mobArg)
                    remainingAern = remainingAern - 1

                    if remainingAern <= 0 then
                        local boss = mob:getZone():queryEntitiesByName('Temenos_Ghrah')[1]
                        boss:setSpawn(mob:getXPos(), mob:getYPos(), mob:getZPos())
                        boss:spawn()
                    end
                end)

                mob:addListener('ITEM_DROPS', 'ITEM_DROPS_AERN', function(mobArg, loot)
                    local quantity = math.min(3, mob:getLocalVar('AERN_RERAISES'))

                    loot:addItem(xi.item.ANCIENT_BEASTCOIN, xi.drop_rate.GUARANTEED, quantity)

                    -- Analysis/claim/options SHA-256: 1bb0a21ac755f58bb4ab31bf76d313b8c37947af3793e1052915ad1d04a069f0,
                    -- 3fc9f679ab162115b27b16efec4f262ee28c4b3c6ec89930543c08a0aa322392,
                    -- dbe0cbe057da5bf3536d72f5870ba4575e25a9f827bd38b9bbd5afbd72e80bb7.
                    -- Packets prove the optional-one structure and four-coin cap, not its rate.
                    -- UNCOMMON is the approved provisional 10% base and LSB applies TH once when
                    -- processing this non-fixed loot entry. The base drop list supplies coin one.
                    if quantity < 3 then
                        loot:addItem(xi.item.ANCIENT_BEASTCOIN, xi.drop_rate.UNCOMMON)
                    end
                end)
            end

            -- Aern are split into groups and 6 of the 10 random groups are assigned a time extension to a random mob
            local groups =
            {
                {  1,  2 },
                {  3,  4 },
                {  5,  6 },
                {  7,  8 },
                {  9, 10 },
                { 11, 12 },
                { 13, 14, 15 },
                { 16, 17, 18 },
                { 19, 20, 21, 22 },
                { 23, 24, 25, 26, 27 },
            }

            groups = utils.shuffle(groups)

            for i = 1, 6, 1 do
                local group = groups[i]
                local mob   = mobs[group[math.random(1, #group)]]

                -- Award time extension once the aern fully despawns and is no longer reraising
                mob:addListener('DESPAWN', 'DESPAWN_AERN_TIME', function(mobArg)
                    local mobBattlefield = mob:getBattlefield()

                    if mobBattlefield then
                        content:extendTimeLimit(ID, mobBattlefield)
                    end
                end)
            end
        end,
    },

    {
        spawned = false,
        mobs    = { 'Aerns_Avatar' },
        mixins  = { require('scripts/mixins/families/avatar') },
    },

    {
        spawned = false,
        mobs =
        {
            'Aerns_Wynav',
            'Aerns_Euvhi',
            'Aerns_Elemental',
        },
    },

    {
        mobs    = { 'Temenos_Ghrah' },
        spawned = false,
        mixins  = { require('scripts/mixins/job_special') },
        death   = function(battlefield, mob, count)
            npcUtil.showCrate(GetNPCByID(ID.npc.CB_LOOT_CRATE))
        end,
    }
}

content.loot =
{
    [ID.npc.CB_LOOT_CRATE] =
    {
        {
            quantity = 7,
            { itemId = xi.item.ANCIENT_BEASTCOIN, weight = 1000 },
        },

        -- Three retail clears produced seven, seven, and eight Beastcoins.
        {
            { itemId = xi.item.NONE,              weight = xi.loot.weight.NORMAL },
            { itemId = xi.item.ANCIENT_BEASTCOIN, weight = xi.loot.weight.NORMAL },
        },

        {
            { itemId = xi.item.NONE,       weight = xi.loot.weight.VERY_HIGH },
            { itemId = xi.item.METAL_CHIP, weight = xi.loot.weight.NORMAL    },
        },
    }
}

return content:register()
