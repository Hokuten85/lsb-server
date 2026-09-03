describe('Equipment', function()
    ---@type CClientEntityPair
    local player

    before_each(function()
        player = xi.test.world:spawnPlayer(
            {
                job   = xi.job.WAR,
                level = 75,
                zone  = xi.zone.SOUTHERN_SAN_DORIA,
            })
    end)

    it('equips a weapon to main hand', function()
        player:addItem(xi.item.BRONZE_SWORD)
        player:equipItem(xi.item.BRONZE_SWORD, nil, xi.slot.MAIN)

        local weapon = player:getEquippedItem(xi.slot.MAIN)
        assert(weapon)
        assert(weapon:getID() == xi.item.BRONZE_SWORD)
    end)

    it('loads Tsuru retail weapon stats', function()
        -- Authenticated retained client DAT 75 record-only snapshot item 21926 (build/date/locale unknown)
        -- and BG-Wiki Tsuru page 144096 revision 665647
        -- independently agree on these static values.
        player = xi.test.world:spawnPlayer(
            {
                job   = xi.job.NIN,
                level = 99,
                zone  = xi.zone.SOUTHERN_SAN_DORIA,
            })

        local dmgBefore    = player:getMod(xi.mod.DMG)
        local enmityBefore = player:getMod(xi.mod.ENMITY)
        local item         = player:addItem(xi.item.TSURU)

        assert(item)
        assert(item:getMod(xi.mod.DMG) == -800)
        assert(item:getMod(xi.mod.ENMITY) == 15)
        assert(item:getMod(xi.mod.DMGPHYS) == 0)
        assert(item:getMod(xi.mod.DMGRANGE) == 0)

        player:equipItem(xi.item.TSURU, nil, xi.slot.MAIN)

        assert(player:getEquippedItem(xi.slot.MAIN):getID() == xi.item.TSURU)
        assert(player:getILvlSkill() == 242)
        assert(player:getILvlParry() == 242)
        assert(player:getILvlMacc() == 242)
        assert(player:getMod(xi.mod.DMG) == dmgBefore - 800)
        assert(player:getMod(xi.mod.ENMITY) == enmityBefore + 15)
    end)

    it('loads corroborated retail item-level weapon skills', function()
        -- These static values are independently declared by the authenticated retained client DAT 75
        -- record-only snapshot and both retained wikis. The original rows have page revisions beside SQL.
        -- The numeric-ID extension is bound to these immutable SHA-256 evidence identities:
        -- DAT raw: 20f37f29d912a02d82c1a33e2127adf9c8e1dbc6c95fcbf9bb66a3b95e7f12d8
        -- DAT projection: 7c90d07df2d46f78595d99ed30bb7186c395a11c667c4564e0e48bd673ad3c68
        -- BG identity: 4287a5e742d6c7c3dcd7e5109a599ff147f85cfaf0e92cf69b258cffd0adab16
        -- T05 FFXIclopedia comparison: b949a6cffd2e016b0bd48782907b3cc7e213378af2bbe52f5d5960092f3d0ad8
        -- Items without accepted BG triples are excluded.
        local cases =
        {
            { id = xi.item.CREPUSCULAR_SCYTHE, job = xi.job.DRK, skill = 248 },
            { id = xi.item.KUNIMITSU,           job = xi.job.NIN, skill = 248 },
            { id = xi.item.YAGYU_DARKBLADE,     job = xi.job.NIN, skill = 269 },
            { id = xi.item.GENSHITANTO,         job = xi.job.NIN, skill = 252 },
            { id = xi.item.DOKOKU,              job = xi.job.NIN, skill = 252 },
            { id = 20663, job = xi.job.RDM, skill = 269 }, -- Ice Brand
            { id = 20664, job = xi.job.WAR, skill = 269 }, -- Flametongue
            { id = 21590, job = xi.job.RDM, skill = 277 }, -- Mpu Gandring
            { id = 21593, job = xi.job.THF, skill = 269 }, -- Air Knife
            { id = 21602, job = xi.job.WAR, skill = 269 }, -- Onion Sword III
            { id = 21603, job = xi.job.PLD, skill = 269 }, -- Save the Queen III
            { id = 21641, job = xi.job.PLD, skill = 269 }, -- Save the Queen III
            { id = 21642, job = xi.job.RDM, skill = 252 }, -- Prime Sword
            { id = 21643, job = xi.job.RDM, skill = 252 }, -- Caliburnus stage 1
            { id = 21644, job = xi.job.RDM, skill = 260 }, -- Caliburnus stage 2
            { id = 21645, job = xi.job.RDM, skill = 269 }, -- Caliburnus stage 3
            { id = 21646, job = xi.job.RDM, skill = 277 }, -- Caliburnus stage 4
            { id = 21649, job = xi.job.WAR, skill = 277 }, -- Helheim final
            { id = 21650, job = xi.job.WAR, skill = 252 }, -- Prime Blade
            { id = 21651, job = xi.job.WAR, skill = 252 }, -- Helheim stage 1
            { id = 21652, job = xi.job.WAR, skill = 260 }, -- Helheim stage 2
            { id = 21653, job = xi.job.WAR, skill = 269 }, -- Helheim stage 3
            { id = 21676, job = xi.job.PLD, skill = 269 }, -- Brave Blade III
            { id = 21677, job = xi.job.PLD, skill = 269 }, -- Brave Blade III variant
            { id = 21726, job = xi.job.BST, skill = 252 }, -- Prime Pickaxe
            { id = 21727, job = xi.job.BST, skill = 252 }, -- Spalirisos stage 1
            { id = 21728, job = xi.job.BST, skill = 260 }, -- Spalirisos stage 2
            { id = 21729, job = xi.job.BST, skill = 269 }, -- Spalirisos stage 3
            { id = 21730, job = xi.job.BST, skill = 277 }, -- Spalirisos stage 4
            { id = 21781, job = xi.job.WAR, skill = 252 }, -- Prime Great Axe
            { id = 21782, job = xi.job.WAR, skill = 252 }, -- Laphria stage 1
            { id = 21783, job = xi.job.WAR, skill = 260 }, -- Laphria stage 2
            { id = 21784, job = xi.job.WAR, skill = 269 }, -- Laphria stage 3
            { id = 21785, job = xi.job.WAR, skill = 277 }, -- Laphria stage 4
            { id = 21789, job = xi.job.WAR, skill = 269 }, -- Drastic Axe
            { id = 21833, job = xi.job.DRK, skill = 252 }, -- Prime Scythe
            { id = 21834, job = xi.job.DRK, skill = 252 }, -- Foenaria stage 1
            { id = 21835, job = xi.job.DRK, skill = 260 }, -- Foenaria stage 2
            { id = 21836, job = xi.job.DRK, skill = 269 }, -- Foenaria stage 3
            { id = 21837, job = xi.job.DRK, skill = 277 }, -- Foenaria stage 4
            { id = 21887, job = xi.job.DRG, skill = 252 }, -- Prime Lance
            { id = 21888, job = xi.job.DRG, skill = 252 }, -- Gae Buide stage 1
            { id = 21889, job = xi.job.DRG, skill = 260 }, -- Gae Buide stage 2
            { id = 21890, job = xi.job.DRG, skill = 269 }, -- Gae Buide stage 3
            { id = 21891, job = xi.job.DRG, skill = 277 }, -- Gae Buide stage 4
            { id = 21930, job = xi.job.NIN, skill = 260 }, -- Dokoku stage 2
            { id = 21931, job = xi.job.NIN, skill = 269 }, -- Dokoku stage 3
            { id = 21932, job = xi.job.NIN, skill = 277 }, -- Dokoku stage 4
            { id = 21936, job = xi.job.NIN, skill = 269 }, -- Yagyu Darkblade variant
            { id = 21952, job = xi.job.SAM, skill = 269 }, -- Zanmato +2
            { id = 21980, job = xi.job.SAM, skill = 269 }, -- Zanmato +2 variant
            { id = 21982, job = xi.job.SAM, skill = 252 }, -- Genshito
            { id = 21998, job = xi.job.WHM, skill = 277 }, -- Lorg Mor final
            { id = 21999, job = xi.job.WHM, skill = 252 }, -- Prime Maul
            { id = 22000, job = xi.job.WHM, skill = 252 }, -- Lorg Mor stage 1
            { id = 22001, job = xi.job.WHM, skill = 260 }, -- Lorg Mor stage 2
            { id = 22002, job = xi.job.WHM, skill = 269 }, -- Lorg Mor stage 3
            { id = 22102, job = xi.job.BLM, skill = 252 }, -- Prime Staff
            { id = 22103, job = xi.job.BLM, skill = 252 }, -- Opashoro stage 1
            { id = 22104, job = xi.job.BLM, skill = 260 }, -- Opashoro stage 2
            { id = 22105, job = xi.job.BLM, skill = 269 }, -- Opashoro stage 3
            { id = 22106, job = xi.job.BLM, skill = 277 }, -- Opashoro stage 4
        }

        for _, case in ipairs(cases) do
            player = xi.test.world:spawnPlayer(
                {
                    job   = case.job,
                    level = 99,
                    zone  = xi.zone.SOUTHERN_SAN_DORIA,
                })

            local item = player:addItem(case.id)
            assert(item, string.format('failed to add weapon item %d', case.id))

            player:equipItem(case.id, nil, xi.slot.MAIN)

            local equipped = player:getEquippedItem(xi.slot.MAIN)
            assert(equipped, string.format('weapon item %d did not equip', case.id))
            assert(equipped:getID() == case.id, string.format(
                'weapon item %d equipped unexpected item %d', case.id, equipped:getID()))

            local skill = player:getILvlSkill()
            assert(skill == case.skill, string.format(
                'weapon item %d ilvl_skill expected %d, got %d', case.id, case.skill, skill))

            local parry = player:getILvlParry()
            assert(parry == case.skill, string.format(
                'weapon item %d ilvl_parry expected %d, got %d', case.id, case.skill, parry))

            local macc = player:getILvlMacc()
            assert(macc == case.skill, string.format(
                'weapon item %d ilvl_macc expected %d, got %d', case.id, case.skill, macc))
        end
    end)

    it('unequip empties the slot', function()
        player:addItem(xi.item.BRONZE_SWORD)
        player:equipItem(xi.item.BRONZE_SWORD, nil, xi.slot.MAIN)
        assert(player:getEquippedItem(xi.slot.MAIN))

        player:unequipItem(xi.slot.MAIN)

        assert(player:getEquippedItem(xi.slot.MAIN) == nil)
    end)

    it('swapping weapons replaces the previous one', function()
        player:addItem(xi.item.BRONZE_SWORD)
        player:addItem(xi.item.BRONZE_AXE)

        player:equipItem(xi.item.BRONZE_SWORD, nil, xi.slot.MAIN)
        assert(player:getEquippedItem(xi.slot.MAIN):getID() == xi.item.BRONZE_SWORD)

        player:equipItem(xi.item.BRONZE_AXE, nil, xi.slot.MAIN)
        assert(player:getEquippedItem(xi.slot.MAIN):getID() == xi.item.BRONZE_AXE)
    end)

    it('cannot equip an item you do not own', function()
        player:equipItem(xi.item.BRONZE_SWORD, nil, xi.slot.MAIN)
        assert(player:getEquippedItem(xi.slot.MAIN) == nil)
    end)

    it('cannot put a sword on your feet', function()
        player:addItem(xi.item.BRONZE_SWORD)
        player:equipItem(xi.item.BRONZE_SWORD, nil, xi.slot.FEET)
        assert(player:getEquippedItem(xi.slot.FEET) == nil)
    end)

    it('two-handed weapon clears the sub slot', function()
        player:addItem(xi.item.BRONZE_SWORD)
        player:addItem(xi.item.LAUAN_SHIELD)
        player:addItem(xi.item.GREATSWORD)

        player:equipItem(xi.item.BRONZE_SWORD, nil, xi.slot.MAIN)
        player:equipItem(xi.item.LAUAN_SHIELD, nil, xi.slot.SUB)
        assert(player:getEquippedItem(xi.slot.SUB))

        player:equipItem(xi.item.GREATSWORD, nil, xi.slot.MAIN)

        assert(player:getEquippedItem(xi.slot.MAIN):getID() == xi.item.GREATSWORD)
        assert(player:getEquippedItem(xi.slot.SUB) == nil)
    end)

    it('swapping the main weapon keeps a dual-wield offhand', function()
        player = xi.test.world:spawnPlayer({ job = xi.job.NIN, level = 75, zone = xi.zone.SOUTHERN_SAN_DORIA })
        player:addItem(xi.item.KUNAI)
        player:addItem(xi.item.WAKIZASHI)
        player:addItem(xi.item.BRONZE_KNIFE)
        player:equipItem(xi.item.KUNAI, nil, xi.slot.MAIN)
        player:equipItem(xi.item.BRONZE_KNIFE, nil, xi.slot.SUB)
        assert(player:getEquippedItem(xi.slot.SUB), 'offhand not equipped')

        player:equipItem(xi.item.WAKIZASHI, nil, xi.slot.MAIN) -- one-handed -> one-handed swap

        assert(player:getEquippedItem(xi.slot.MAIN):getID() == xi.item.WAKIZASHI, 'main did not swap')
        assert(player:getEquippedItem(xi.slot.SUB), 'offhand wrongly removed on a main swap')
        assert(player:getEquippedItem(xi.slot.SUB):getID() == xi.item.BRONZE_KNIFE, 'offhand changed')
    end)

    it('switching from a two-handed weapon with a grip to a one-handed weapon drops the grip', function()
        player:addItem(xi.item.GREATSWORD)
        player:addItem(xi.item.POLE_GRIP)
        player:addItem(xi.item.BRONZE_SWORD)
        player:equipItem(xi.item.GREATSWORD, nil, xi.slot.MAIN)
        player:equipItem(xi.item.POLE_GRIP, nil, xi.slot.SUB)
        assert(player:getEquippedItem(xi.slot.SUB):getID() == xi.item.POLE_GRIP, 'grip not equipped')

        player:equipItem(xi.item.BRONZE_SWORD, nil, xi.slot.MAIN) -- two-handed -> one-handed

        assert(player:getEquippedItem(xi.slot.MAIN):getID() == xi.item.BRONZE_SWORD, 'main did not swap')
        assert(player:getEquippedItem(xi.slot.SUB) == nil, 'grip should drop on a one-handed main')
    end)

    it('unequipping the main weapon entirely drops the dual-wield offhand', function()
        player = xi.test.world:spawnPlayer({ job = xi.job.NIN, level = 75, zone = xi.zone.SOUTHERN_SAN_DORIA })
        player:addItem(xi.item.KUNAI)
        player:addItem(xi.item.BRONZE_KNIFE)
        player:equipItem(xi.item.KUNAI, nil, xi.slot.MAIN)
        player:equipItem(xi.item.BRONZE_KNIFE, nil, xi.slot.SUB)
        assert(player:getEquippedItem(xi.slot.SUB), 'offhand not equipped')

        player.actions:equipSet({ { index = 0, kind = xi.slot.MAIN, container = xi.inv.INVENTORY } })

        assert(player:getEquippedItem(xi.slot.MAIN) == nil, 'main still equipped')
        assert(player:getEquippedItem(xi.slot.SUB) == nil, 'offhand should drop when the main is removed entirely')
    end)

    it('equipping the same item again is a no-op', function()
        player:addItem(xi.item.BRONZE_SWORD)
        player:equipItem(xi.item.BRONZE_SWORD, nil, xi.slot.MAIN)
        local first = player:getEquippedItem(xi.slot.MAIN)

        player:equipItem(xi.item.BRONZE_SWORD, nil, xi.slot.MAIN)

        assert(player:getEquippedItem(xi.slot.MAIN) == first)
    end)

    it('changing job unequips gear that does not match', function()
        player:addItem(xi.item.BRONZE_SWORD)
        player:equipItem(xi.item.BRONZE_SWORD, nil, xi.slot.MAIN)
        assert(player:getEquippedItem(xi.slot.MAIN))

        player:changeJob(xi.job.BLM)

        assert(player:getEquippedItem(xi.slot.MAIN) == nil)
    end)

    it('equipped ammo stack decrements on use', function()
        player:addItem(xi.item.FIRE_ARROW, 50)
        player:equipItem(xi.item.FIRE_ARROW, nil, xi.slot.AMMO)

        player:delItem(xi.item.FIRE_ARROW, 1)

        local ammo = player:getEquippedItem(xi.slot.AMMO)
        assert(ammo)
        assert(ammo:getQuantity() == 49)
    end)

    it('all visible armor slots accept their piece', function()
        local pieces =
        {
            { id = xi.item.BRONZE_CAP,      slot = xi.slot.HEAD },
            { id = xi.item.BRONZE_HARNESS,  slot = xi.slot.BODY },
            { id = xi.item.BRONZE_MITTENS,  slot = xi.slot.HANDS },
            { id = xi.item.BRONZE_SUBLIGAR, slot = xi.slot.LEGS },
            { id = xi.item.BRONZE_LEGGINGS, slot = xi.slot.FEET },
        }

        for _, piece in ipairs(pieces) do
            player:addItem(piece.id)
            player:equipItem(piece.id, nil, piece.slot)
            local equipped = player:getEquippedItem(piece.slot)
            assert(equipped, string.format('slot %d empty', piece.slot))
            assert(equipped:getID() == piece.id,
                string.format('slot %d has wrong item: %d', piece.slot, equipped:getID()))
        end
    end)
end)
