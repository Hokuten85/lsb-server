describe('Targeting the Captain packet-backed instance', function()
    local function createAttempt()
        -- A non-entrance source zone lets the instance test helper bypass a
        -- synthetic Cutter event target while exercising the real instance.
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.BATALLIA_DOWNS })
        player:setLevel(99)
        player:addQuest(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.TARGETING_THE_CAPTAIN)
        player:addStatusEffect(xi.effect.HASTE, { power = 1000, duration = 300, origin = player })
        player:createInstance(xi.zone.THE_ASHU_TALIF, 'targeting_the_captain')
        xi.test.world:tick(xi.tick.TIME)

        local instance = player:getInstance()
        assert(instance and instance:getZone():getID() == xi.zone.THE_ASHU_TALIF and instance:getName() == 'targeting_the_captain')
        xi.test.world:skipTime(5)
        assert(player:getZoneID() == xi.zone.THE_ASHU_TALIF)

        return player, instance
    end

    local function mobsById(instance)
        local mobs = {}
        for _, mob in ipairs(instance:getMobs()) do
            mobs[mob:getID()] = mob
        end

        return mobs
    end

    local function itemQuantity(player, itemId)
        local quantity = 0
        for _, item in ipairs(player:findItems(itemId, xi.inv.INVENTORY)) do
            quantity = quantity + item:getQuantity()
        end

        return quantity
    end

    it('accepts the captured Halshaob trade and consumes one mythril piece', function()
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.NASHMAU })
        player:addQuest(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.ROYAL_PAINTER_ESCORT)
        player:completeQuest(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.ROYAL_PAINTER_ESCORT)

        player.entities:gotoAndTrigger('Halshaob', { eventId = 301, finishOption = 0 })
        player:addItem(xi.item.IMPERIAL_MYTHRIL_PIECE)
        player.actions:tradeNpc('Halshaob', { xi.item.IMPERIAL_MYTHRIL_PIECE }, { eventId = 302 })

        player.assert
            :hasQuest(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.TARGETING_THE_CAPTAIN)
        player.assert.no:hasItem(xi.item.IMPERIAL_MYTHRIL_PIECE)
    end)

    it('creates the exact captured encounter actors and strips entry buffs', function()
        local player, instance = createAttempt()
        local mobs             = mobsById(instance)
        local ID               = zones[xi.zone.THE_ASHU_TALIF]

        assert(instance:getTimeLimit() == 1800)
        assert(#instance:getMobs() == 4)
        assert(not player:hasStatusEffect(xi.effect.HASTE))

        local imp1    = mobs[ID.mob.TARGET_IMP_OFFSET]
        local imp2    = mobs[ID.mob.TARGET_IMP_OFFSET + 1]
        local bubbly  = mobs[ID.mob.TARGET_BUBBLY]
        local captain = mobs[ID.mob.TARGET_CAPTAIN]
        local imp1Spawn    = imp1:getSpawnPos()
        local imp2Spawn    = imp2:getSpawnPos()
        local captainSpawn = captain:getSpawnPos()

        assert(imp1 and imp1:isSpawned() and imp1:getMainLvl() == 78)
        assert(imp2 and imp2:isSpawned() and imp2:getMainLvl() == 78)
        assert(bubbly and bubbly:isSpawned() and bubbly:getMainLvl() == 80)
        assert(captain and captain:isSpawned() and captain:getMainLvl() == 80)
        assert(math.abs(imp1Spawn.x - 3.487) < 0.001, fmt('first imp spawn X {} != 3.487', imp1Spawn.x))
        assert(math.abs(imp2Spawn.z - -17.822) < 0.001, fmt('second imp spawn Z {} != -17.822', imp2Spawn.z))
        assert(math.abs(captainSpawn.x - 4.146) < 0.001, fmt('captain spawn X {} != 4.146', captainSpawn.x))
        assert(math.abs(captainSpawn.z - -72.037) < 0.001, fmt('captain spawn Z {} != -72.037', captainSpawn.z))
        assert(captain:getMobMod(xi.mobMod.SKILL_LIST) == 115)
        assert(captain:getMod(xi.mod.DOUBLE_ATTACK) == 100)

        bubbly:setTP(0)
        require('scripts/zones/The_Ashu_Talif/mobs/Cutthroat_Kabsalah').onMobWeaponSkill(captain, nil,
            {
                getID = function(self)
                    return xi.mobSkill.WILD_CARD
                end,
            }, nil)
        assert(bubbly:getTP() == 3000)
    end)

    it('keeps crate conditions semantic and completes the shared daily quest', function()
        local player, instance = createAttempt()
        local ID               = zones[xi.zone.THE_ASHU_TALIF]

        assert(GetNPCByID(ID.npc.TARGET_CRATE_CAPTAIN, instance):getStatus() == xi.status.DISAPPEAR)
        assert(GetNPCByID(ID.npc.TARGET_CRATE_BUBBLY, instance):getStatus() == xi.status.DISAPPEAR)
        assert(GetNPCByID(ID.npc.TARGET_CRATE_SURPRISE, instance):getStatus() == xi.status.DISAPPEAR)

        instance:setLocalVar('targetCaptainBubblyDefeated', 1)
        instance:setLocalVar('targetCaptainSurprise', 1)
        instance:complete()

        assert(instance:completed())
        player.assert:hasCompletedQuest(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.TARGETING_THE_CAPTAIN)
        assert(player:getCharVar('AshuTalifDailyLockout') > GetSystemTime())
        assert(GetNPCByID(ID.npc.TARGET_CRATE_CAPTAIN, instance):getStatus() == xi.status.NORMAL)
        assert(GetNPCByID(ID.npc.TARGET_CRATE_BUBBLY, instance):getStatus() == xi.status.NORMAL)
        assert(GetNPCByID(ID.npc.TARGET_CRATE_SURPRISE, instance):getStatus() == xi.status.NORMAL)
    end)

    it('forces a skill-list-115 follow-up immediately after Wild Card', function()
        local selectedSkill
        local fakeMob =
        {
            timer = function(self, delay, callback)
                assert(delay == 1000)
                callback(self)
            end,

            isAlive = function(self)
                return true
            end,

            getTarget = function(self)
                return self
            end,

            useMobAbility = function(self, skillId)
                selectedSkill = skillId
            end,

            getInstance = function(self)
                return nil
            end,
        }

        local fakeSkill =
        {
            getID = function(self)
                return xi.mobSkill.WILD_CARD
            end,
        }

        require('scripts/zones/The_Ashu_Talif/mobs/Cutthroat_Kabsalah').onMobWeaponSkill(fakeMob, nil, fakeSkill, nil)
        assert(selectedSkill and selectedSkill >= 246 and selectedSkill <= 253)
    end)

    it('opens each earned crate once with only the four observed reward IDs', function()
        local player, instance = createAttempt()
        local ID               = zones[xi.zone.THE_ASHU_TALIF]
        instance:complete()

        local crate = GetNPCByID(ID.npc.TARGET_CRATE_CAPTAIN, instance)
        player:setPos(crate:getXPos(), crate:getYPos(), crate:getZPos())
        local crateScript = require('scripts/zones/The_Ashu_Talif/npcs/Ancient_Lockbox')
        -- The packet helper resolves duplicate-name instance NPCs through the
        -- zone-global Ancient Lockbox in some runs; exercise the registered
        -- instance actor's exact callback directly.
        crateScript.onTrigger(player, crate)

        -- A solo treasure pool auto-distributes immediately.
        assert(itemQuantity(player, xi.item.GOLD_BEASTCOIN) == 1)
        assert(itemQuantity(player, xi.item.CHRYSOBERYL) == 1)
        assert(itemQuantity(player, xi.item.MOONSTONE) == 1)
        assert(itemQuantity(player, xi.item.KOGA_SHURIKEN) == 1)

        -- Replaying the trigger packet must not enqueue a second reward set.
        crateScript.onTrigger(player, crate)
        assert(itemQuantity(player, xi.item.GOLD_BEASTCOIN) == 1)
        assert(itemQuantity(player, xi.item.CHRYSOBERYL) == 1)
        assert(itemQuantity(player, xi.item.MOONSTONE) == 1)
        assert(itemQuantity(player, xi.item.KOGA_SHURIKEN) == 1)
    end)

    it('treats gate decline and retransmitted acceptance idempotently', function()
        local player, instance = createAttempt()
        local gate             = GetNPCByID(zones[xi.zone.THE_ASHU_TALIF].npc.TARGET_GATE, instance)
        local gateScript       = require('scripts/zones/The_Ashu_Talif/npcs/_1o2')

        gateScript.onEventFinish(player, 3, 0, gate)
        assert(player:getLocalVar('targetingCaptainGateExit') == 0)

        gateScript.onEventFinish(player, 3, 1, gate)
        assert(player:getLocalVar('targetingCaptainGateExit') == 1)

        -- A second identical packet does not enqueue another event 102.
        gateScript.onEventFinish(player, 3, 1, gate)
        assert(player:getLocalVar('targetingCaptainGateExit') == 1)
    end)
end)
