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

    it('uses the equipped main weapon magic accuracy skill', function()
        local cases =
        {
            { id = xi.item.BLURRED_KNIFE, job = xi.job.THF, skill = 242, macc = 188, su = 2 },
            { id = xi.item.BLURRED_KNIFE_P1, job = xi.job.THF, skill = 242, macc = 188, su = 2 },
            { id = xi.item.LEISILONU_P1, job = xi.job.THF, skill = 162, macc = 126, su = 0 },
            { id = xi.item.ENRICHING_SWORD, job = xi.job.RDM, skill = 242, macc = 201, su = 2 },
            { id = xi.item.ODIUM, job = xi.job.THF, skill = 242, macc = 188, su = 0 },
            { id = xi.item.APHOTIC_KUKRI, job = xi.job.THF, skill = 162, macc = 126, su = 0 },
            { id = xi.item.HEPATIZON_RAPIER, job = xi.job.RDM, skill = 242, macc = 201, su = 2 },
        }

        for _, case in ipairs(cases) do
            player = xi.test.world:spawnPlayer(
                { job = case.job, level = 99, zone = xi.zone.SOUTHERN_SAN_DORIA })
            assert(player:addItem(case.id))
            if case.su > 0 then
                player:setMod(xi.mod.SUPERIOR_LEVEL, case.su)
            end

            player:equipItem(case.id, nil, xi.slot.MAIN)
            local equipped = player:getEquippedItem(xi.slot.MAIN)
            assert(equipped and equipped:getID() == case.id)
            assert(player:getILvlSkill() == case.skill)
            assert(player:getILvlParry() == case.skill)
            local macc = player:getILvlMacc()
            assert(macc == case.macc, string.format(
                'weapon item %d magic accuracy skill expected %d, got %d', case.id, case.macc, macc))
        end
    end)

    -- BEGIN RETAIL-AUDIT GENERATED WEAPON PROMOTIONS
    it('loads evidence-generated retail weapon skills', function()
        -- plan semantic: 7fa14782490e66f07047564d5a5ea2001714bdb9704ae5af06d2d466f08d42c5
        -- dossier artifact: 29a9ffaaab81cab51fda7555bd162d1197f059612c309fc284d3c49d6e0c27b3
        -- dossier semantic: 95f9692ab85de57adcdb9151c802c0193a78f193856ef18c38a4251636179f4d
        -- DAT envelope: 0c110745a5388c7f33e4ef701f4934815be3831ca2c55bfad7083e9edcc47445
        -- BG source artifact: 0b2cc72b5883f7e5abd3feed12cbb875877f1ff55ba91a7b46a586489862fbdb
        -- BG identity database: 371662eace3c7c24ec2f05fbdbbfbdc8aafed6dbb21b0c2711544c55152e8db7
        -- T05 comparison: b949a6cffd2e016b0bd48782907b3cc7e213378af2bbe52f5d5960092f3d0ad8
        -- current LSB revision: 9f3e143166a5ab42bc2965f12d79de5d1ec21f11
        local cases =
        {
            { id = xi.item.CREPUSCULAR_SCYTHE, job = xi.job.DRK, skill = 248, su = 0 },
            { id = xi.item.ICE_BRAND_20663, job = xi.job.RDM, skill = 269, su = 0 },
            { id = xi.item.FLAMETONGUE_20664, job = xi.job.WAR, skill = 269, su = 0 },
            { id = xi.item.MPU_GANDRING_21590, job = xi.job.RDM, skill = 277, su = 0 },
            { id = xi.item.AIR_KNIFE_21593, job = xi.job.THF, skill = 269, su = 0 },
            { id = xi.item.AUGE_KNIFE, job = xi.job.RDM, skill = 255, su = 4 },
            { id = xi.item.DADUCHOS_KNIFE, job = xi.job.RDM, skill = 255, su = 4 },
            { id = xi.item.TELOPANOS_KNIFE, job = xi.job.RDM, skill = 255, su = 5 },
            { id = xi.item.ONION_SWORD_III_21602, job = xi.job.WAR, skill = 269, su = 0 },
            { id = xi.item.SAVE_THE_QUEEN_III_21603, job = xi.job.PLD, skill = 269, su = 0 },
            { id = xi.item.SAVE_THE_QUEEN_III, job = xi.job.PLD, skill = 269, su = 0 },
            { id = xi.item.PRIME_SWORD, job = xi.job.RDM, skill = 252, su = 0 },
            { id = xi.item.CALIBURNUS, job = xi.job.RDM, skill = 252, su = 0 },
            { id = xi.item.CALIBURNUS_21644, job = xi.job.RDM, skill = 260, su = 0 },
            { id = xi.item.CALIBURNUS_21645, job = xi.job.RDM, skill = 269, su = 0 },
            { id = xi.item.CALIBURNUS_21646, job = xi.job.RDM, skill = 277, su = 0 },
            { id = xi.item.HELHEIM, job = xi.job.WAR, skill = 277, su = 0 },
            { id = xi.item.PRIME_BLADE, job = xi.job.WAR, skill = 252, su = 0 },
            { id = xi.item.HELHEIM_21651, job = xi.job.WAR, skill = 252, su = 0 },
            { id = xi.item.HELHEIM_21652, job = xi.job.WAR, skill = 260, su = 0 },
            { id = xi.item.HELHEIM_21653, job = xi.job.WAR, skill = 269, su = 0 },
            { id = xi.item.BRAVE_BLADE_III, job = xi.job.PLD, skill = 269, su = 0 },
            { id = xi.item.BRAVE_BLADE_III_21677, job = xi.job.PLD, skill = 269, su = 0 },
            { id = xi.item.PRIME_PICKAXE, job = xi.job.BST, skill = 252, su = 0 },
            { id = xi.item.SPALIRISOS, job = xi.job.BST, skill = 252, su = 0 },
            { id = xi.item.AUGE_AXE, job = xi.job.BST, skill = 255, su = 4 },
            { id = xi.item.DADUCHOS_AXE, job = xi.job.BST, skill = 255, su = 4 },
            { id = xi.item.TELOPANOS_AXE, job = xi.job.BST, skill = 255, su = 5 },
            { id = xi.item.PRIME_GREAT_AXE, job = xi.job.WAR, skill = 252, su = 0 },
            { id = xi.item.LAPHRIA, job = xi.job.WAR, skill = 252, su = 0 },
            { id = xi.item.LAPHRIA_21783, job = xi.job.WAR, skill = 260, su = 0 },
            { id = xi.item.LAPHRIA_21784, job = xi.job.WAR, skill = 269, su = 0 },
            { id = xi.item.LAPHRIA_21785, job = xi.job.WAR, skill = 277, su = 0 },
            { id = xi.item.DRASTIC_AXE_21789, job = xi.job.WAR, skill = 269, su = 0 },
            { id = xi.item.AUGE_CHOPPER, job = xi.job.WAR, skill = 255, su = 4 },
            { id = xi.item.DADUCHOS_CHOPPER, job = xi.job.WAR, skill = 255, su = 4 },
            { id = xi.item.TELOPANOS_CHOPPER, job = xi.job.WAR, skill = 255, su = 5 },
            { id = xi.item.PRIME_SCYTHE, job = xi.job.DRK, skill = 252, su = 0 },
            { id = xi.item.FOENARIA, job = xi.job.DRK, skill = 252, su = 0 },
            { id = xi.item.FOENARIA_21835, job = xi.job.DRK, skill = 260, su = 0 },
            { id = xi.item.FOENARIA_21836, job = xi.job.DRK, skill = 269, su = 0 },
            { id = xi.item.FOENARIA_21837, job = xi.job.DRK, skill = 277, su = 0 },
            { id = xi.item.AUGE_SCYTHE, job = xi.job.DRK, skill = 255, su = 4 },
            { id = xi.item.DADUCHOS_SCYTHE, job = xi.job.DRK, skill = 255, su = 4 },
            { id = xi.item.TELOPANOS_SCYTHE, job = xi.job.DRK, skill = 255, su = 5 },
            { id = xi.item.PRIME_LANCE, job = xi.job.DRG, skill = 252, su = 0 },
            { id = xi.item.GAE_BUIDE, job = xi.job.DRG, skill = 252, su = 0 },
            { id = xi.item.AUGE_HALBERD, job = xi.job.DRG, skill = 255, su = 4 },
            { id = xi.item.DADUCHOS_HALBERD, job = xi.job.DRG, skill = 255, su = 4 },
            { id = xi.item.TELOPANOS_HALBERD, job = xi.job.DRG, skill = 255, su = 5 },
            { id = xi.item.KUNIMITSU, job = xi.job.NIN, skill = 248, su = 0 },
            { id = xi.item.TSURU, job = xi.job.NIN, skill = 242, su = 0 },
            { id = xi.item.YAGYU_DARKBLADE, job = xi.job.NIN, skill = 269, su = 0 },
            { id = xi.item.GENSHITANTO, job = xi.job.NIN, skill = 252, su = 0 },
            { id = xi.item.DOKOKU, job = xi.job.NIN, skill = 252, su = 0 },
            { id = xi.item.DOKOKU_21930, job = xi.job.NIN, skill = 260, su = 0 },
            { id = xi.item.DOKOKU_21931, job = xi.job.NIN, skill = 269, su = 0 },
            { id = xi.item.DOKOKU_21932, job = xi.job.NIN, skill = 277, su = 0 },
            { id = xi.item.YAGYU_DARKBLADE_21936, job = xi.job.NIN, skill = 269, su = 0 },
            { id = xi.item.AUGE_KATANA, job = xi.job.SAM, skill = 255, su = 4 },
            { id = xi.item.DADUCHOS_KATANA, job = xi.job.SAM, skill = 255, su = 4 },
            { id = xi.item.TELOPANOS_KATANA, job = xi.job.SAM, skill = 255, su = 5 },
            { id = xi.item.ZANMATO_P2_21952, job = xi.job.SAM, skill = 269, su = 0 },
            { id = xi.item.ZANMATO_P2, job = xi.job.SAM, skill = 269, su = 0 },
            { id = xi.item.GENSHITO, job = xi.job.SAM, skill = 252, su = 0 },
            { id = xi.item.LORG_MOR, job = xi.job.WHM, skill = 277, su = 0 },
            { id = xi.item.PRIME_MAUL, job = xi.job.WHM, skill = 252, su = 0 },
            { id = xi.item.LORG_MOR_22000, job = xi.job.WHM, skill = 252, su = 0 },
            { id = xi.item.LORG_MOR_22001, job = xi.job.WHM, skill = 260, su = 0 },
            { id = xi.item.LORG_MOR_22002, job = xi.job.WHM, skill = 269, su = 0 },
            { id = xi.item.PRIME_STAFF, job = xi.job.BLM, skill = 252, su = 0 },
            { id = xi.item.OPASHORO, job = xi.job.BLM, skill = 252, su = 0 },
            { id = xi.item.AUGE_SWORD, job = xi.job.WAR, skill = 255, su = 4 },
            { id = xi.item.DADUCHOS_SWORD, job = xi.job.WAR, skill = 255, su = 4 },
            { id = xi.item.TELOPANOS_SWORD, job = xi.job.WAR, skill = 255, su = 5 },
            { id = xi.item.AUGE_CLAYMORE, job = xi.job.WAR, skill = 255, su = 4 },
            { id = xi.item.DADUCHOS_CLAYMORE, job = xi.job.WAR, skill = 255, su = 4 },
            { id = xi.item.TELOPANOS_CLAYMORE, job = xi.job.WAR, skill = 255, su = 5 },
        }

        for _, case in ipairs(cases) do
            player = xi.test.world:spawnPlayer(
                { job = case.job, level = 99, zone = xi.zone.SOUTHERN_SAN_DORIA })
            local item = player:addItem(case.id)
            assert(item, string.format('failed to add weapon item %d', case.id))
            if case.su > 0 then
                player:setMod(xi.mod.SUPERIOR_LEVEL, case.su)
            end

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

    it('loads evidence-generated retail weapon modifiers', function()
        local cases =
        {
            { id = xi.item.ICE_BRAND_20663, job = xi.job.RDM, mods = {
                { mod = xi.mod.INT, value = 40 },
                { mod = xi.mod.MAGIC_DAMAGE, value = 257 },
            } },
            { id = xi.item.FLAMETONGUE_20664, job = xi.job.WAR, mods = {
                { mod = xi.mod.STR, value = 40 },
            } },
            { id = xi.item.AIR_KNIFE_21593, job = xi.job.THF, mods = {
                { mod = xi.mod.AGI, value = 40 },
                { mod = xi.mod.ACC, value = 50 },
                { mod = xi.mod.EVA, value = 50 },
                { mod = xi.mod.HASTE_GEAR, value = 1000 },
            } },
            { id = xi.item.AUGE_KNIFE, job = xi.job.RDM, mods = {
                { mod = xi.mod.ACC, value = 30 },
                { mod = xi.mod.RACC, value = 30 },
                { mod = xi.mod.MACC, value = 30 },
                { mod = xi.mod.HASTE_GEAR, value = 300 },
            } },
            { id = xi.item.DADUCHOS_KNIFE, job = xi.job.RDM, mods = {
                { mod = xi.mod.ACC, value = 31 },
                { mod = xi.mod.RACC, value = 31 },
                { mod = xi.mod.MACC, value = 31 },
                { mod = xi.mod.HASTE_GEAR, value = 400 },
            } },
            { id = xi.item.TELOPANOS_KNIFE, job = xi.job.RDM, mods = {
                { mod = xi.mod.ACC, value = 32 },
                { mod = xi.mod.RACC, value = 32 },
                { mod = xi.mod.MACC, value = 32 },
                { mod = xi.mod.HASTE_GEAR, value = 500 },
            } },
            { id = xi.item.ONION_SWORD_III_21602, job = xi.job.WAR, mods = {
                { mod = xi.mod.DEX, value = 40 },
                { mod = xi.mod.ACC, value = 50 },
            } },
            { id = xi.item.SAVE_THE_QUEEN_III_21603, job = xi.job.PLD, mods = {
                { mod = xi.mod.MND, value = 40 },
                { mod = xi.mod.ACC, value = 50 },
                { mod = xi.mod.ENMITY, value = 10 },
                { mod = xi.mod.MACC, value = 50 },
            } },
            { id = xi.item.SAVE_THE_QUEEN_III, job = xi.job.PLD, mods = {
                { mod = xi.mod.MND, value = 30 },
                { mod = xi.mod.ACC, value = 40 },
                { mod = xi.mod.MACC, value = 40 },
            } },
            { id = xi.item.CALIBURNUS_21644, job = xi.job.RDM, mods = {
                { mod = xi.mod.DEX, value = 25 },
                { mod = xi.mod.MND, value = 25 },
                { mod = xi.mod.ATT, value = 50 },
                { mod = xi.mod.ACC, value = 25 },
                { mod = xi.mod.MACC, value = 25 },
                { mod = xi.mod.MAGIC_DAMAGE, value = 232 },
            } },
            { id = xi.item.CALIBURNUS_21645, job = xi.job.RDM, mods = {
                { mod = xi.mod.DEX, value = 30 },
                { mod = xi.mod.MND, value = 30 },
                { mod = xi.mod.ATT, value = 60 },
                { mod = xi.mod.ACC, value = 30 },
                { mod = xi.mod.MACC, value = 30 },
                { mod = xi.mod.MAGIC_DAMAGE, value = 248 },
            } },
            { id = xi.item.CALIBURNUS_21646, job = xi.job.RDM, mods = {
                { mod = xi.mod.DEX, value = 35 },
                { mod = xi.mod.MND, value = 35 },
                { mod = xi.mod.ATT, value = 70 },
                { mod = xi.mod.ACC, value = 35 },
                { mod = xi.mod.MACC, value = 35 },
                { mod = xi.mod.MAGIC_DAMAGE, value = 263 },
            } },
            { id = xi.item.HELHEIM, job = xi.job.WAR, mods = {
                { mod = xi.mod.STR, value = 35 },
                { mod = xi.mod.VIT, value = 35 },
                { mod = xi.mod.ACC, value = 35 },
                { mod = xi.mod.MACC, value = 35 },
                { mod = xi.mod.STORETP, value = 10 },
            } },
            { id = xi.item.HELHEIM_21652, job = xi.job.WAR, mods = {
                { mod = xi.mod.STR, value = 25 },
                { mod = xi.mod.VIT, value = 25 },
                { mod = xi.mod.ACC, value = 25 },
                { mod = xi.mod.MACC, value = 25 },
                { mod = xi.mod.STORETP, value = 5 },
            } },
            { id = xi.item.HELHEIM_21653, job = xi.job.WAR, mods = {
                { mod = xi.mod.STR, value = 30 },
                { mod = xi.mod.VIT, value = 30 },
                { mod = xi.mod.ACC, value = 30 },
                { mod = xi.mod.MACC, value = 30 },
                { mod = xi.mod.STORETP, value = 7 },
            } },
            { id = xi.item.BRAVE_BLADE_III, job = xi.job.PLD, mods = {
                { mod = xi.mod.STR, value = 30 },
                { mod = xi.mod.ACC, value = 40 },
                { mod = xi.mod.MDEF, value = 10 },
                { mod = xi.mod.MACC, value = 40 },
            } },
            { id = xi.item.BRAVE_BLADE_III_21677, job = xi.job.PLD, mods = {
                { mod = xi.mod.STR, value = 40 },
                { mod = xi.mod.ACC, value = 50 },
                { mod = xi.mod.MDEF, value = 11 },
                { mod = xi.mod.MACC, value = 50 },
            } },
            { id = xi.item.AUGE_AXE, job = xi.job.BST, mods = {
                { mod = xi.mod.ACC, value = 30 },
                { mod = xi.mod.MACC, value = 30 },
                { mod = xi.mod.HASTE_GEAR, value = 300 },
            } },
            { id = xi.item.DADUCHOS_AXE, job = xi.job.BST, mods = {
                { mod = xi.mod.ACC, value = 31 },
                { mod = xi.mod.MACC, value = 31 },
                { mod = xi.mod.HASTE_GEAR, value = 400 },
            } },
            { id = xi.item.TELOPANOS_AXE, job = xi.job.BST, mods = {
                { mod = xi.mod.ACC, value = 32 },
                { mod = xi.mod.MACC, value = 32 },
                { mod = xi.mod.HASTE_GEAR, value = 500 },
            } },
            { id = xi.item.LAPHRIA_21783, job = xi.job.WAR, mods = {
                { mod = xi.mod.STR, value = 25 },
                { mod = xi.mod.VIT, value = 25 },
                { mod = xi.mod.ACC, value = 25 },
                { mod = xi.mod.MACC, value = 25 },
                { mod = xi.mod.DOUBLE_ATTACK, value = 5 },
            } },
            { id = xi.item.LAPHRIA_21784, job = xi.job.WAR, mods = {
                { mod = xi.mod.STR, value = 30 },
                { mod = xi.mod.VIT, value = 30 },
                { mod = xi.mod.ACC, value = 30 },
                { mod = xi.mod.MACC, value = 30 },
                { mod = xi.mod.DOUBLE_ATTACK, value = 7 },
            } },
            { id = xi.item.LAPHRIA_21785, job = xi.job.WAR, mods = {
                { mod = xi.mod.STR, value = 35 },
                { mod = xi.mod.VIT, value = 35 },
                { mod = xi.mod.ACC, value = 35 },
                { mod = xi.mod.MACC, value = 35 },
                { mod = xi.mod.DOUBLE_ATTACK, value = 10 },
            } },
            { id = xi.item.DRASTIC_AXE_21789, job = xi.job.WAR, mods = {
                { mod = xi.mod.VIT, value = 40 },
                { mod = xi.mod.ACC, value = 50 },
            } },
            { id = xi.item.AUGE_CHOPPER, job = xi.job.WAR, mods = {
                { mod = xi.mod.ACC, value = 30 },
                { mod = xi.mod.MACC, value = 30 },
                { mod = xi.mod.HASTE_GEAR, value = 300 },
            } },
            { id = xi.item.DADUCHOS_CHOPPER, job = xi.job.WAR, mods = {
                { mod = xi.mod.ACC, value = 31 },
                { mod = xi.mod.MACC, value = 31 },
                { mod = xi.mod.HASTE_GEAR, value = 400 },
            } },
            { id = xi.item.TELOPANOS_CHOPPER, job = xi.job.WAR, mods = {
                { mod = xi.mod.ACC, value = 32 },
                { mod = xi.mod.MACC, value = 32 },
                { mod = xi.mod.HASTE_GEAR, value = 500 },
            } },
            { id = xi.item.FOENARIA_21835, job = xi.job.DRK, mods = {
                { mod = xi.mod.STR, value = 25 },
                { mod = xi.mod.INT, value = 25 },
                { mod = xi.mod.ACC, value = 25 },
                { mod = xi.mod.MACC, value = 25 },
                { mod = xi.mod.TRIPLE_ATTACK, value = 3 },
            } },
            { id = xi.item.FOENARIA_21836, job = xi.job.DRK, mods = {
                { mod = xi.mod.STR, value = 30 },
                { mod = xi.mod.INT, value = 30 },
                { mod = xi.mod.ACC, value = 30 },
                { mod = xi.mod.MACC, value = 30 },
                { mod = xi.mod.TRIPLE_ATTACK, value = 4 },
            } },
            { id = xi.item.FOENARIA_21837, job = xi.job.DRK, mods = {
                { mod = xi.mod.STR, value = 35 },
                { mod = xi.mod.INT, value = 35 },
                { mod = xi.mod.ACC, value = 35 },
                { mod = xi.mod.MACC, value = 35 },
                { mod = xi.mod.TRIPLE_ATTACK, value = 6 },
            } },
            { id = xi.item.AUGE_SCYTHE, job = xi.job.DRK, mods = {
                { mod = xi.mod.ACC, value = 30 },
                { mod = xi.mod.MACC, value = 30 },
                { mod = xi.mod.HASTE_GEAR, value = 300 },
            } },
            { id = xi.item.DADUCHOS_SCYTHE, job = xi.job.DRK, mods = {
                { mod = xi.mod.ACC, value = 31 },
                { mod = xi.mod.MACC, value = 31 },
                { mod = xi.mod.HASTE_GEAR, value = 400 },
            } },
            { id = xi.item.TELOPANOS_SCYTHE, job = xi.job.DRK, mods = {
                { mod = xi.mod.ACC, value = 32 },
                { mod = xi.mod.MACC, value = 32 },
                { mod = xi.mod.HASTE_GEAR, value = 500 },
            } },
            { id = xi.item.AUGE_HALBERD, job = xi.job.DRG, mods = {
                { mod = xi.mod.ACC, value = 30 },
                { mod = xi.mod.MACC, value = 30 },
                { mod = xi.mod.HASTE_GEAR, value = 300 },
            } },
            { id = xi.item.DADUCHOS_HALBERD, job = xi.job.DRG, mods = {
                { mod = xi.mod.ACC, value = 31 },
                { mod = xi.mod.MACC, value = 31 },
                { mod = xi.mod.HASTE_GEAR, value = 400 },
            } },
            { id = xi.item.TELOPANOS_HALBERD, job = xi.job.DRG, mods = {
                { mod = xi.mod.ACC, value = 32 },
                { mod = xi.mod.MACC, value = 32 },
                { mod = xi.mod.HASTE_GEAR, value = 500 },
            } },
            { id = xi.item.KUNIMITSU, job = xi.job.NIN, mods = {
                { mod = xi.mod.HP, value = 75 },
                { mod = xi.mod.DEX, value = 15 },
                { mod = xi.mod.AGI, value = 15 },
                { mod = xi.mod.ATT, value = 30 },
                { mod = xi.mod.ACC, value = 40 },
                { mod = xi.mod.RACC, value = 40 },
                { mod = xi.mod.MACC, value = 40 },
                { mod = xi.mod.EVA, value = 20 },
                { mod = xi.mod.STORETP, value = 5 },
                { mod = xi.mod.MAGIC_DAMAGE, value = 217 },
                { mod = xi.mod.HASTE_GEAR, value = 200 },
            } },
            { id = xi.item.YAGYU_DARKBLADE, job = xi.job.NIN, mods = {
                { mod = xi.mod.DEX, value = 30 },
                { mod = xi.mod.ACC, value = 40 },
                { mod = xi.mod.RACC, value = 40 },
                { mod = xi.mod.MACC, value = 40 },
            } },
            { id = xi.item.DOKOKU_21930, job = xi.job.NIN, mods = {
                { mod = xi.mod.DEX, value = 25 },
                { mod = xi.mod.AGI, value = 25 },
                { mod = xi.mod.ACC, value = 25 },
                { mod = xi.mod.MACC, value = 25 },
                { mod = xi.mod.STORETP, value = 5 },
                { mod = xi.mod.MAGIC_DAMAGE, value = 232 },
            } },
            { id = xi.item.DOKOKU_21931, job = xi.job.NIN, mods = {
                { mod = xi.mod.DEX, value = 30 },
                { mod = xi.mod.AGI, value = 30 },
                { mod = xi.mod.ACC, value = 30 },
                { mod = xi.mod.MACC, value = 30 },
                { mod = xi.mod.STORETP, value = 7 },
                { mod = xi.mod.MAGIC_DAMAGE, value = 248 },
            } },
            { id = xi.item.DOKOKU_21932, job = xi.job.NIN, mods = {
                { mod = xi.mod.DEX, value = 35 },
                { mod = xi.mod.AGI, value = 35 },
                { mod = xi.mod.ACC, value = 35 },
                { mod = xi.mod.MACC, value = 35 },
                { mod = xi.mod.STORETP, value = 10 },
                { mod = xi.mod.MAGIC_DAMAGE, value = 263 },
            } },
            { id = xi.item.YAGYU_DARKBLADE_21936, job = xi.job.NIN, mods = {
                { mod = xi.mod.DEX, value = 40 },
                { mod = xi.mod.ACC, value = 50 },
                { mod = xi.mod.RACC, value = 50 },
                { mod = xi.mod.MACC, value = 50 },
            } },
            { id = xi.item.AUGE_KATANA, job = xi.job.SAM, mods = {
                { mod = xi.mod.ACC, value = 30 },
                { mod = xi.mod.RACC, value = 30 },
                { mod = xi.mod.MACC, value = 30 },
                { mod = xi.mod.HASTE_GEAR, value = 300 },
            } },
            { id = xi.item.DADUCHOS_KATANA, job = xi.job.SAM, mods = {
                { mod = xi.mod.ACC, value = 31 },
                { mod = xi.mod.RACC, value = 31 },
                { mod = xi.mod.MACC, value = 31 },
                { mod = xi.mod.HASTE_GEAR, value = 400 },
            } },
            { id = xi.item.TELOPANOS_KATANA, job = xi.job.SAM, mods = {
                { mod = xi.mod.ACC, value = 32 },
                { mod = xi.mod.RACC, value = 32 },
                { mod = xi.mod.MACC, value = 32 },
                { mod = xi.mod.HASTE_GEAR, value = 500 },
            } },
            { id = xi.item.ZANMATO_P2_21952, job = xi.job.SAM, mods = {
                { mod = xi.mod.STR, value = 40 },
                { mod = xi.mod.ACC, value = 50 },
            } },
            { id = xi.item.ZANMATO_P2, job = xi.job.SAM, mods = {
                { mod = xi.mod.STR, value = 30 },
                { mod = xi.mod.ACC, value = 40 },
            } },
            { id = xi.item.LORG_MOR, job = xi.job.WHM, mods = {
                { mod = xi.mod.STR, value = 35 },
                { mod = xi.mod.MND, value = 35 },
                { mod = xi.mod.ACC, value = 35 },
                { mod = xi.mod.MACC, value = 35 },
                { mod = xi.mod.MAGIC_DAMAGE, value = 263 },
            } },
            { id = xi.item.LORG_MOR_22001, job = xi.job.WHM, mods = {
                { mod = xi.mod.STR, value = 25 },
                { mod = xi.mod.MND, value = 25 },
                { mod = xi.mod.ACC, value = 25 },
                { mod = xi.mod.MACC, value = 25 },
                { mod = xi.mod.MAGIC_DAMAGE, value = 232 },
            } },
            { id = xi.item.LORG_MOR_22002, job = xi.job.WHM, mods = {
                { mod = xi.mod.STR, value = 30 },
                { mod = xi.mod.MND, value = 30 },
                { mod = xi.mod.ACC, value = 30 },
                { mod = xi.mod.MACC, value = 30 },
                { mod = xi.mod.MAGIC_DAMAGE, value = 248 },
            } },
            { id = xi.item.AUGE_SWORD, job = xi.job.WAR, mods = {
                { mod = xi.mod.ACC, value = 30 },
                { mod = xi.mod.MACC, value = 30 },
                { mod = xi.mod.HASTE_GEAR, value = 300 },
            } },
            { id = xi.item.DADUCHOS_SWORD, job = xi.job.WAR, mods = {
                { mod = xi.mod.ACC, value = 31 },
                { mod = xi.mod.MACC, value = 31 },
                { mod = xi.mod.HASTE_GEAR, value = 400 },
            } },
            { id = xi.item.TELOPANOS_SWORD, job = xi.job.WAR, mods = {
                { mod = xi.mod.ACC, value = 32 },
                { mod = xi.mod.MACC, value = 32 },
                { mod = xi.mod.HASTE_GEAR, value = 500 },
            } },
            { id = xi.item.AUGE_CLAYMORE, job = xi.job.WAR, mods = {
                { mod = xi.mod.ACC, value = 30 },
                { mod = xi.mod.MACC, value = 30 },
                { mod = xi.mod.HASTE_GEAR, value = 300 },
            } },
            { id = xi.item.DADUCHOS_CLAYMORE, job = xi.job.WAR, mods = {
                { mod = xi.mod.ACC, value = 31 },
                { mod = xi.mod.MACC, value = 31 },
                { mod = xi.mod.HASTE_GEAR, value = 400 },
            } },
            { id = xi.item.TELOPANOS_CLAYMORE, job = xi.job.WAR, mods = {
                { mod = xi.mod.ACC, value = 32 },
                { mod = xi.mod.MACC, value = 32 },
                { mod = xi.mod.HASTE_GEAR, value = 500 },
            } },
        }

        for _, case in ipairs(cases) do
            player = xi.test.world:spawnPlayer(
                { job = case.job, level = 99, zone = xi.zone.SOUTHERN_SAN_DORIA })
            local item = player:addItem(case.id)
            assert(item, string.format('failed to add weapon item %d', case.id))
            for _, modifier in ipairs(case.mods) do
                local actual = item:getMod(modifier.mod)
                assert(actual == modifier.value, string.format(
                    'weapon item %d modifier %d expected %d, got %d',
                    case.id, modifier.mod, modifier.value, actual))
            end
        end
    end)

    -- END RETAIL-AUDIT GENERATED WEAPON PROMOTIONS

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

    it('changing job back re-equips gear from the last inventory slot', function()
        player:gotoMogHouse(xi.zone.WINDURST_WOODS)
        if player:isInEvent() then
            player.events:finish()
        end

        while player:getFreeSlotsCount() > 1 do
            player:addItem(xi.item.BRONZE_CAP)
        end

        player:addItem(xi.item.BRONZE_SWORD)
        player:equipItem(xi.item.BRONZE_SWORD, nil, xi.slot.MAIN)
        assert(player:getEquippedItem(xi.slot.MAIN))

        player.actions:changeJob(xi.job.WHM)
        assert(player:getEquippedItem(xi.slot.MAIN) == nil)

        player.actions:changeJob(xi.job.WAR)

        local weapon = player:getEquippedItem(xi.slot.MAIN)
        assert(weapon, 'main hand not re-equipped')
        assert(weapon:getID() == xi.item.BRONZE_SWORD)
    end)

    it('changing support job keeps a dual-wield offhand when the main job still dual wields', function()
        player = xi.test.world:spawnPlayer({ job = xi.job.NIN, level = 75, zone = xi.zone.SOUTHERN_SAN_DORIA })
        player:gotoMogHouse(xi.zone.WINDURST_WOODS)
        if player:isInEvent() then
            player.events:finish()
        end

        player:changesJob(xi.job.WAR)
        player:setsLevel(37)
        player:unlockJob(xi.job.WHM)

        player:addItem(xi.item.KUNAI)
        player:addItem(xi.item.BRONZE_KNIFE)
        player:equipItem(xi.item.KUNAI, nil, xi.slot.MAIN)
        player:equipItem(xi.item.BRONZE_KNIFE, nil, xi.slot.SUB)
        assert(player:getEquippedItem(xi.slot.SUB), 'offhand not equipped')

        player.actions:changeJob(0, xi.job.WHM)

        assert(player:getEquippedItem(xi.slot.SUB), 'offhand wrongly removed on a support job change')
    end)

    it('changing support job drops a dual-wield offhand when Dual Wield came from the old support job', function()
        player:gotoMogHouse(xi.zone.WINDURST_WOODS)
        if player:isInEvent() then
            player.events:finish()
        end

        player:changesJob(xi.job.NIN)
        player:setsLevel(37)
        player:unlockJob(xi.job.WHM)

        player:addItem(xi.item.BRONZE_DAGGER)
        player:addItem(xi.item.BRASS_DAGGER)
        player:equipItem(xi.item.BRONZE_DAGGER, nil, xi.slot.MAIN)
        player:equipItem(xi.item.BRASS_DAGGER, nil, xi.slot.SUB)
        assert(player:getEquippedItem(xi.slot.SUB), 'offhand not equipped')

        player.actions:changeJob(0, xi.job.WHM)

        assert(player:getEquippedItem(xi.slot.SUB) == nil, 'offhand kept without Dual Wield')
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

    describe('augment repeating a base mod', function()
        -- She-Slime Earring is HP+2, the augment adds HP+5
        local addAugmentedEarring = function()
            local earring = player:addItem(xi.item.SHE_SLIME_EARRING)
            assert(earring)
            earring:setExData(
                {
                    augmentKind    = xi.augment.kind.HAS_AUGMENTS,
                    augmentSubKind = xi.augment.subKind.STANDARD,
                    augments       =
                    {
                        { id = 1, value = 4 },
                    },
                })
        end

        it('adds the item total once on equip', function()
            addAugmentedEarring()
            local baseHP = player:getMod(xi.mod.HP)

            player:equipItem(xi.item.SHE_SLIME_EARRING, nil, xi.slot.EAR1)

            player.assert:hasModifier(xi.mod.HP, baseHP + 7)
        end)

        it('removes exactly what it added on unequip', function()
            addAugmentedEarring()
            local baseHP = player:getMod(xi.mod.HP)

            player:equipItem(xi.item.SHE_SLIME_EARRING, nil, xi.slot.EAR1)
            player:unequipItem(xi.slot.EAR1)

            player.assert:hasModifier(xi.mod.HP, baseHP)
        end)
    end)
end)
