-- Evidence: docs/retail-evidence/assault.md#wamoura-farm-raid
describe('Wamoura Farm Raid instance', function()
    local campaIDs =
    {
        17035359,
        17035360,
        17035361,
        17035362,
        17035363,
        17035365,
        17035367,
        17035368,
        17035369,
        17035370,
        17035371,
        17035372,
        17035373,
        17035374,
        17035376,
        17035377,
        17035378,
    }

    local wamouraIDs =
    {
        17035364,
        17035366,
        17035375,
        17035379,
    }

    local function near(actual, expected)
        return math.abs(actual - expected) < 0.001
    end

    local function createRaid()
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.BATALLIA_DOWNS_S })
        player:setLevel(99)
        player:createInstance(xi.zone.LEBROS_CAVERN, 'wamoura_farm_raid')
        xi.test.world:tick(xi.tick.TIME)

        local instance = player:getInstance()
        assert(instance and instance:getZone():getID() == xi.zone.LEBROS_CAVERN and instance:getName() == 'wamoura_farm_raid')
        xi.test.world:skipTime(5)
        assert(player:getZoneID() == xi.zone.LEBROS_CAVERN)

        return player, instance
    end

    local function getInstanceMob(instance, mobID)
        -- Instance copies intentionally reuse retail IDs and target IDs.  Always
        -- resolve through the CInstance instead of a zone-global or target-ID map.
        local mob = GetMobByID(mobID, instance)
        assert(mob, string.format('instance-local mob %u is not registered', mobID))
        assert(mob:getID() == mobID)

        return mob
    end

    local function killInstanceMob(player, mob)
        mob:addEnmity(player, 10, 10)
        mob:takeDamage(2000000000, player)
        xi.test.world:tickEntity(mob)
        xi.test.world:skipTime(1)
        xi.test.world:tickEntity(mob)
        xi.test.world:tick()
        assert(mob:isDead())
    end

    local function resolveEclosion(parent)
        -- A zero cast-time override makes the scripted finish callback, and
        -- therefore each evidence-backed timer's origin, deterministic in xi_test.
        parent:useMobAbility(xi.mobSkill.ECLOSION, parent, 0)
        xi.test.world:tickEntity(parent)
        assert(parent:getLocalVar('usedEclosion') == 1)
        assert(parent:getLocalVar('eclosionTime') == 0)
    end

    it('registers the complete wiki baseline and packet-observed completion NPCs', function()
        local player, instance = createRaid()
        local content          = xi.assault.contents[xi.assault.mission.WAMOURA_FARM_RAID]
        local expectedPoints   = { 1166, 1166, 1166, 1049, 933, 816 }
        assert(content)
        assert(content.requiredProgress == 17)
        assert(#content.pointsByPartySize == #expectedPoints)
        for partySize, expected in ipairs(expectedPoints) do
            assert(content.pointsByPartySize[partySize] == expected)
        end

        local objectiveActorCount = 0
        for _, mob in pairs(instance:getMobs()) do
            if mob:getName() == 'Ranch_Wamouracampa' or mob:getName() == 'Ranch_Wamoura' then
                objectiveActorCount = objectiveActorCount + 1
            end
        end

        assert(objectiveActorCount == 21)
        for _, mobID in ipairs(campaIDs) do
            local mob = getInstanceMob(instance, mobID)
            assert(mob:getName() == 'Ranch_Wamouracampa')
            assert(mob:isSpawned())
        end

        for _, mobID in ipairs(wamouraIDs) do
            local mob = getInstanceMob(instance, mobID)
            assert(mob:getName() == 'Ranch_Wamoura')
            assert(not mob:isSpawned())
        end

        local rune = GetNPCByID(17035479, instance)
        local box  = GetNPCByID(17035478, instance)
        assert(rune and box)

        -- Incoming 0x00E observations bind both identity and coordinate assignment.
        assert(near(rune:getXPos(), 410.415) and near(rune:getYPos(), -41.128) and near(rune:getZPos(), 300.743))
        assert(rune:getRotPos() == 243)
        assert(near(box:getXPos(), 414.297) and near(box:getYPos(), -40.642) and near(box:getZPos(), 301.524))
        assert(box:getRotPos() == 247)

        instance:setProgress(16)
        assert(not instance:completed())
        instance:setProgress(17)
        assert(instance:completed())
    end)

    it('schedules only the four parents and transforms through the roam callback', function()
        local _, instance = createRaid()
        local parents     = {}

        for _, childID in ipairs(wamouraIDs) do
            parents[childID - 1] = true
        end

        for _, id in ipairs(campaIDs) do
            local mob = getInstanceMob(instance, id)
            assert((mob:getLocalVar('eclosionTime') > GetSystemTime()) == (parents[id] == true))
        end

        local parent = getInstanceMob(instance, 17035363)
        local child  = getInstanceMob(instance, 17035364)
        parent:setLocalVar('eclosionTime', GetSystemTime())
        for _ = 1, 10 do
            xi.test.world:skipTime(1)
            xi.test.world:tickEntity(parent)
            if child:isSpawned() then
                break
            end
        end

        assert(parent:getLocalVar('usedEclosion') == 1)
        assert(parent:getLocalVar('eclosionTime') == 0)
        assert(child:isSpawned())
        assert(instance:getProgress() == 0)
    end)

    it('preserves the packet-observed Eclosion replacement envelope', function()
        local player, instance = createRaid()
        local parent           = getInstanceMob(instance, 17035363)
        local child            = getInstanceMob(instance, 17035364)
        assert(parent:isSpawned())
        assert(not child:isSpawned())

        local parentPos = parent:getPos()
        local parentRot = parent:getRotPos()
        resolveEclosion(parent)

        -- The packet-bound child timer begins when Eclosion finishes and appears
        -- two seconds later.
        assert(not child:isSpawned())
        xi.test.world:skipTime(1)
        xi.test.world:tickEntity(parent)
        assert(not child:isSpawned())
        xi.test.world:skipTime(1)
        xi.test.world:tickEntity(parent)
        assert(child:isSpawned())
        local childSpawn = child:getSpawnPos()
        assert(near(childSpawn.x, parentPos.x) and near(childSpawn.y, parentPos.y) and near(childSpawn.z, parentPos.z),
            fmt('child spawn [{}, {}, {}] != parent [{}, {}, {}]', childSpawn.x, childSpawn.y,
                childSpawn.z, parentPos.x, parentPos.y, parentPos.z))
        assert(childSpawn.rot == parentRot, fmt('child spawn rotation {} != parent {}', childSpawn.rot, parentRot))
        assert(instance:getProgress() == 0)

        -- The retired parent changes raw 0x00E status byte 0x20 to 7 at +13s
        -- after skill finish; the adjacent retail general-flag bytes remain
        -- 0x81,0x08,0x00.  Status 7 is deliberately opaque in server code.
        xi.test.world:skipTime(11)
        xi.test.world:tickEntity(parent)
        player.packets:clear()
        player:sendEntityUpdateToPlayer(parent, xi.entityUpdate.ENTITY_UPDATE, xi.updateType.UPDATE_HP)
        local updatePacket
        for _, packet in ipairs(player.packets:getIncoming()) do
            if packet.type == 0x00E then
                updatePacket = packet
            end
        end

        assert(updatePacket, 'expected parent 0x00E status update')
        assert(parent:getUntargetable())
        assert(updatePacket.data[0x20] == 7)
        assert(updatePacket.data[0x21] == 0x81)
        assert(updatePacket.data[0x22] == 0x08)
        assert(updatePacket.data[0x23] == 0x00)

        -- Scripted retirement never credits the objective.  xi_test executes a
        -- timer on the first scheduler tick strictly beyond its deadline, so
        -- bracket the production +229000ms deadline at +228s and +230s.  LSB's
        -- normal DespawnMob path then spends three seconds in its fade state.
        xi.test.world:skipTime(215)
        xi.test.world:tickEntity(parent)
        assert(parent:isSpawned())
        xi.test.world:skipTime(2)
        xi.test.world:tickEntity(parent)
        assert(parent:getCurrentAction() == xi.action.category.DESPAWN)
        xi.test.world:skipTime(3)
        xi.test.world:tickEntity(parent)
        assert(not parent:isSpawned())
        assert(instance:getProgress() == 0)

        -- Killing the replacement credits exactly one objective, and neither
        -- duplicate cleanup nor the retired parent can add another credit.
        killInstanceMob(player, child)
        assert(instance:getProgress() == 1)
        DespawnMob(child:getID(), instance)
        assert(instance:getProgress() == 1)
    end)

    it('does not turn cleanup or duplicate callbacks into objective credit', function()
        local player, instance = createRaid()
        local killedCampa      = getInstanceMob(instance, 17035359)
        local cleanupCampa     = getInstanceMob(instance, 17035360)

        killInstanceMob(player, killedCampa)
        assert(instance:getProgress() == 1)
        DespawnMob(killedCampa:getID(), instance)
        assert(instance:getProgress() == 1)

        DespawnMob(cleanupCampa:getID(), instance)
        assert(instance:getProgress() == 1)
    end)

    it('isolates matching objective actors across simultaneous instance copies', function()
        local playerA, instanceA = createRaid()
        local playerB, instanceB = createRaid()
        local parentA            = getInstanceMob(instanceA, 17035363)
        local childA             = getInstanceMob(instanceA, 17035364)
        local parentB            = getInstanceMob(instanceB, 17035363)
        local childB             = getInstanceMob(instanceB, 17035364)

        -- Reused IDs are expected; the instance argument is what supplies identity.
        assert(parentA:getID() == parentB:getID())
        assert(parentA:getTargID() == parentB:getTargID())
        assert(childA:getID() == childB:getID())
        assert(childA:getTargID() == childB:getTargID())
        assert(parentA:isSpawned() and parentB:isSpawned())
        assert(not childA:isSpawned() and not childB:isSpawned())

        resolveEclosion(parentA)
        xi.test.world:skipTime(2)
        xi.test.world:tickEntity(parentA)

        assert(childA:isSpawned())
        assert(not childB:isSpawned())
        assert(parentB:isSpawned())
        assert(instanceA:getProgress() == 0)
        assert(instanceB:getProgress() == 0)

        killInstanceMob(playerA, childA)
        assert(instanceA:getProgress() == 1)
        assert(instanceB:getProgress() == 0)
        assert(not childB:isSpawned())
        assert(parentB:isSpawned())
    end)
end)
