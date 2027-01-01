describe('Troll Fugitives instance', function()
    local trollIDs =
    {
        17035310,
        17035311,
        17035312,
        17035313,
        17035314,
        17035315,
        17035316,
        17035317,
        17035318,
        17035319,
        17035320,
        17035321,
        17035322,
        17035323,
        17035324,
    }

    -- Exact incoming 0x00E level vector from packet artifact
    -- 9be45f96ec4122b0e73d0ecb5bfadb6cea8756f7686a33acf4e6c1b87d81ac85.
    -- One run proves these observations and the level-76 floor; it does not
    -- prove that each actor is permanently fixed to the captured value.
    local capturedLevels =
    {
        [17035310] = 78,
        [17035311] = 78,
        [17035312] = 76,
        [17035313] = 77,
        [17035314] = 76,
        [17035315] = 76,
        [17035316] = 76,
        [17035317] = 77,
        [17035318] = 76,
        [17035319] = 78,
        [17035320] = 78,
        [17035321] = 78,
        [17035322] = 76,
        [17035323] = 78,
        [17035324] = 76,
    }

    local function near(actual, expected)
        return math.abs(actual - expected) < 0.001
    end

    local function createAssault()
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.BATALLIA_DOWNS_S })
        player:setLevel(99)
        player:createInstance(xi.zone.LEBROS_CAVERN, 'troll_fugitives')
        xi.test.world:tick(xi.tick.TIME)

        local instance = player:getInstance()
        assert(instance and instance:getZone():getID() == xi.zone.LEBROS_CAVERN and instance:getName() == 'troll_fugitives')
        xi.test.world:skipTime(5)
        assert(player:getZoneID() == xi.zone.LEBROS_CAVERN)

        return player, instance
    end

    local function getTroll(instance, mobID)
        local mob = GetMobByID(mobID, instance)
        assert(mob and mob:getName() == 'Broken_Troll_Soldier')

        return mob
    end

    local function killTroll(player, mob)
        mob:addEnmity(player, 10, 10)
        mob:takeDamage(2000000000, player)
        xi.test.world:tickEntity(mob)
        xi.test.world:skipTime(1)
        xi.test.world:tickEntity(mob)
        xi.test.world:tick()
        assert(mob:isDead())
    end

    it('registers the exact retail actor set and completion envelope', function()
        local player, instance = createAssault()
        local content          = xi.assault.contents[xi.assault.mission.TROLL_FUGITIVES]
        assert(content)
        assert(content.requiredProgress == 15)
        assert(content.basePoints == 1000)
        assert(content.suggestedLevel == 70)
        assert(content.loot.bonusLoot[2][1].itemId == xi.item.HI_RERAISER)

        local entry = content.entranceParams.entryEvent
        local expectedEntry = { 203, 23, -4, 0, 70, 2, 1, 4095, 131162 }
        assert(#entry == #expectedEntry)
        for index, value in ipairs(expectedEntry) do
            assert(entry[index] == value)
        end

        assert(content.entranceParams.confirmEvent[1] == 203)
        assert(content.entranceParams.confirmEvent[2] == 4)

        for _, mobID in ipairs(trollIDs) do
            local mob = getTroll(instance, mobID)
            local capturedLevel = capturedLevels[mobID]
            assert(capturedLevel and capturedLevel >= 76 and capturedLevel <= 78)
            assert(mob:isSpawned())
            assert(mob:getMainLvl() >= 76 and mob:getMainLvl() <= 80)
            assert(mob:getHPP() >= 24 and mob:getHPP() <= 75)
        end

        local rune = GetNPCByID(17035479, instance)
        local box  = GetNPCByID(17035478, instance)
        assert(rune and box)
        assert(near(rune:getXPos(), -381.000) and near(rune:getYPos(), -10.000) and near(rune:getZPos(), 86.000))
        assert(rune:getRotPos() == 192)
        assert(near(box:getXPos(), -379.000) and near(box:getYPos(), -10.000) and near(box:getZPos(), 86.000))
        assert(box:getRotPos() == 192)

        instance:setProgress(14)
        assert(not instance:completed())
        instance:setProgress(15)
        assert(instance:completed())
    end)

    it('assigns wounded HP once instead of healing on engagement', function()
        local player, instance = createAssault()
        local mob              = getTroll(instance, trollIDs[1])
        local reducedHP        = math.max(1, math.floor(mob:getMaxHP() * 0.1))
        mob:setHP(reducedHP)
        local hpBeforeEngage = mob:getHP()

        mob:addEnmity(player, 10, 10)
        xi.test.world:tickEntity(mob)
        assert(mob:getHP() <= hpBeforeEngage)
    end)

    it('credits only deaths and unlocks after all 15 distinct kills', function()
        local player, instance = createAssault()
        local cleanupMob       = getTroll(instance, trollIDs[1])

        DespawnMob(cleanupMob:getID(), instance)
        xi.test.world:skipTime(4)
        xi.test.world:tickEntity(cleanupMob)
        assert(instance:getProgress() == 0)

        -- Use the remaining 14 actors, then restore the cleanup actor to prove
        -- that each death supplies exactly one objective credit.
        for index = 2, #trollIDs do
            killTroll(player, getTroll(instance, trollIDs[index]))
            assert(instance:getProgress() == index - 1)
        end

        assert(not instance:completed())
        SpawnMob(cleanupMob:getID(), instance)
        xi.test.world:tickEntity(cleanupMob)
        killTroll(player, cleanupMob)
        assert(instance:getProgress() == 15)
        assert(instance:completed())

        local rune = GetNPCByID(17035479, instance)
        local box  = GetNPCByID(17035478, instance)
        assert(rune:getStatus() == xi.status.NORMAL)
        assert(box:getStatus() == xi.status.NORMAL)

        DespawnMob(cleanupMob:getID(), instance)
        assert(instance:getProgress() == 15)
    end)
end)
