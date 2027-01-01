-- Evidence: docs/retail-evidence/assault.md#breaking-morale
local breakingMorale = require('scripts/zones/Mamool_Ja_Training_Grounds/globals/breaking_morale')
local viscousScript  = require('scripts/zones/Mamool_Ja_Training_Grounds/npcs/Viscous_Liquid')
local quhaajaScript  = require('scripts/zones/Mamool_Ja_Training_Grounds/npcs/Quhaaja')
local trainerScript  = require('scripts/zones/Mamool_Ja_Training_Grounds/mobs/Mamool_Ja_Trainer')

describe('Breaking Morale instance', function()
    local recruitIDs =
    {
        17047610,
        17047611,
        17047613,
        17047614,
        17047618,
        17047619,
        17047621,
    }

    local function near(actual, expected)
        return math.abs(actual - expected) < 0.01
    end

    local function createAssault()
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.BATALLIA_DOWNS_S })
        player:setLevel(99)
        player:createInstance(xi.zone.MAMOOL_JA_TRAINING_GROUNDS, 'breaking_morale')
        xi.test.world:tick(xi.tick.TIME)

        local instance = player:getInstance()
        assert(instance and instance:getZone():getID() == xi.zone.MAMOOL_JA_TRAINING_GROUNDS and instance:getName() == 'breaking_morale')
        xi.test.world:skipTime(5)
        assert(player:getZoneID() == xi.zone.MAMOOL_JA_TRAINING_GROUNDS)

        return player, instance
    end

    it('registers the retail actor, entry, level, and completion envelope', function()
        local _, instance = createAssault()
        local content     = xi.assault.contents[xi.assault.mission.BREAKING_MORALE]
        assert(content)
        assert(content.suggestedLevel == 60)
        assert(content.basePoints == 1333)

        -- Direct Runic Seal event 511 capture.
        local expectedEntry = { 511, 1, -4, 0, 60, 1, 1, 3935, 0 }
        for index, value in ipairs(expectedEntry) do
            assert(content.entranceParams.entryEvent[index] == value)
        end

        for mobID = 17047610, 17047627 do
            local mob = GetMobByID(mobID, instance)
            assert(mob and mob:isSpawned())
            assert(not (near(mob:getXPos(), 0) and near(mob:getYPos(), 0) and near(mob:getZPos(), 0)))
        end

        -- Incoming 0x00E directly identifies every Recruit as level 70-71,
        -- correcting the dormant SQL's all-77/78 placeholder range.
        for _, mobID in ipairs(recruitIDs) do
            local mob = GetMobByID(mobID, instance)
            assert(mob:getName() == 'Mamool_Ja_Recruit')
            assert(mob:getMainLvl() >= 70 and mob:getMainLvl() <= 71)
        end

        local rune = GetNPCByID(17047809, instance)
        local box  = GetNPCByID(17047808, instance)
        assert(near(rune:getXPos(), 18) and near(rune:getYPos(), 2.017) and near(rune:getZPos(), -136))
        assert(rune:getRotPos() == 65)
        assert(near(box:getXPos(), 20) and near(box:getYPos(), 2.030) and near(box:getZPos(), -136))
        assert(box:getRotPos() == 65)
    end)

    it('makes repeated crate interaction idempotent and completes after delivery confirmation', function()
        local player, instance = createAssault()
        local crate            = GetNPCByID(17047813, instance)

        player:addStatusEffect(xi.effect.ILLUSION, { power = 1624, duration = 900, origin = player, subPower = 30 })
        assert(breakingMorale.acquireSupply(player, crate))
        assert(not breakingMorale.acquireSupply(player, crate))
        assert(player:getLocalVar(breakingMorale.carriedVar) == 0x01)
        assert(player:hasItem(xi.item.FIGHTING_FISH_TANK, xi.inv.TEMP_ITEMS))
        assert(not player:hasStatusEffect(xi.effect.ILLUSION))
        assert(crate:getStatus() == xi.status.DISAPPEAR)

        quhaajaScript.onEventFinish(player, 105, 0, GetNPCByID(17047821, instance))
        assert(instance:getLocalVar(breakingMorale.deliveredVar) == 1)
        assert(not player:hasItem(xi.item.FIGHTING_FISH_TANK, xi.inv.TEMP_ITEMS))
        assert(not instance:completed())

        quhaajaScript.onEventFinish(player, 106, 0, GetNPCByID(17047821, instance))
        assert(not instance:completed())
        quhaajaScript.onEventFinish(player, 106, 1, GetNPCByID(17047821, instance))
        assert(instance:completed())
        assert(GetNPCByID(17047809, instance):getStatus() == xi.status.NORMAL)
        assert(GetNPCByID(17047808, instance):getStatus() == xi.status.NORMAL)
    end)

    it('confiscates supplies, restores their crates, and uses the captured prison vector', function()
        local player, instance = createAssault()
        local crate            = GetNPCByID(17047814, instance)

        assert(breakingMorale.acquireSupply(player, crate))
        assert(player:hasItem(xi.item.WILD_RABBIT_TAIL, xi.inv.TEMP_ITEMS))
        local trainer = GetMobByID(17047612, instance)
        trainerScript.onMobEngage(trainer, player)
        assert(player:getLocalVar('BreakingMoraleCatchPending') == trainer:getID())
        player.events:expect({ eventId = 104, finishOption = 0 })
        assert(player:getLocalVar('BreakingMoraleCatchPending') == 0)
        assert(not breakingMorale.finishTrainerCatch(player))

        assert(player:getLocalVar(breakingMorale.carriedVar) == 0)
        assert(not player:hasItem(xi.item.WILD_RABBIT_TAIL, xi.inv.TEMP_ITEMS))
        assert(crate:getStatus() == xi.status.NORMAL)

        local pos = player:getPos()
        assert(near(pos.x, 51.827) and near(pos.y, 1.776) and near(pos.z, -293.913))
        assert(pos.rot == 66)
    end)

    it('reproduces captured partial scoring and Illusion identity', function()
        local player, instance = createAssault()
        local content          = xi.assault.contents[xi.assault.mission.BREAKING_MORALE]

        instance:setLocalVar(breakingMorale.deliveredVar, 0)
        assert(content:calculateBasePoints(instance, 3) == 800)
        instance:setLocalVar(breakingMorale.deliveredVar, 2)
        assert(content:calculateBasePoints(instance, 3) == 933)
        instance:setLocalVar(breakingMorale.deliveredVar, 8)
        assert(content:calculateBasePoints(instance, 3) == 1333)

        viscousScript.onEventFinish(player, 103, 1, GetNPCByID(17047812, instance))
        xi.test.world:skipTime(1)
        xi.test.world:tickEntity(player)
        assert(player:hasStatusEffect(xi.effect.ILLUSION))
        assert(player:getCostume() == 1624)
    end)
end)
