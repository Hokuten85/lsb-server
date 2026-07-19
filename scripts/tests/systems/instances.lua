describe('Instances', function()
    it('Waking the Colossus spawns Alexander', function()
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.ALZADAAL_UNDERSEA_RUINS })

        player:createInstance(7702)
        xi.test.world:tick(xi.tick.TIME)

        local instance = player:getInstance()
        assert(instance and instance:getID() == 7702)

        for _, mob in pairs(instance:getMobs()) do
            if mob:getName() == 'Alexander_WTC' then
                return
            end
        end

        assert(false, 'Alexander_WTC not spawned')
    end)

    it('Distorter of Time creates its packet-observed encounter actors', function()
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.BATALLIA_DOWNS_S })

        player:addMission(xi.mission.log_id.WOTG, xi.mission.id.wotg.DISTORTER_OF_TIME)
        player:addKeyItem(xi.ki.UMBRA_BUG)
        player:createInstance(9302)
        xi.test.world:tick(xi.tick.TIME)

        local instance = player:getInstance()
        assert(instance and instance:getID() == 9302)

        local mobs = {}
        for _, mob in pairs(instance:getMobs()) do
            mobs[mob:getName()] = mob
        end

        local lilisette = mobs.Lilisette
        local caitSith  = mobs.Cait_Sith_Ceithir
        local atomos    = mobs.Atomos

        assert(lilisette and lilisette:isSpawned())
        assert(caitSith and caitSith:isSpawned())
        assert(atomos and not atomos:isSpawned())

        -- Retail mission-24 0x00E observations pin these entity positions, while
        -- Cait Sith's nine-spell list is deliberately scoped to this instance.
        assert(lilisette:getXPos() == 80 and lilisette:getYPos() == 0.5 and lilisette:getZPos() == 434)
        assert(caitSith:getXPos() == 72 and caitSith:getYPos() == 0.5 and caitSith:getZPos() == 448)
        assert(lilisette:getRotPos() == 176 and caitSith:getRotPos() == 32)
        assert(caitSith:getSpellListId() == 568)

        -- Instance registration zones the character on a four-second test timer.
        -- Let that transition finish before driving the encounter's elapsed clock.
        xi.test.world:skipTime(5)
        assert(player:getZoneID() == xi.zone.RUHOTZ_SILVERMINES)

        -- Force the packet-derived Atomos cycle without waiting for its provisional
        -- random interval.  It must act while untargetable, infuse Cait Sith, then
        -- remain spawned with retail's low 0x06 state bits asserted.
        SpawnMob(atomos:getID(), instance)
        atomos:setAllegiance(xi.allegiance.MOB)
        atomos:setUntargetable(true)
        atomos:setLocalVar('soulVacuumLilisetteId', lilisette:getID())
        atomos:setLocalVar('soulInfusionCaitSithId', caitSith:getID())
        assert(atomos:isSpawned())
        assert(atomos:getUntargetable())
        atomos:useMobAbility(xi.mobSkill.SOUL_VACUUM, player, 0)
        xi.test.world:tickEntity(atomos)
        xi.test.world:skipTime(3)
        assert(player:hasStatusEffect(xi.effect.STR_DOWN))

        -- Exercise the target-finder exception which permits an untargetable actor's
        -- own self-centered action while continuing to reject external targeting.
        atomos:clearActionQueue()
        atomos:resetAI()
        atomos:useMobAbility(xi.mobSkill.SOUL_INFUSION, atomos, 0)
        xi.test.world:tickEntity(atomos)
        xi.test.world:skipTime(3)
        assert(caitSith:hasStatusEffect(xi.effect.STR_BOOST))
        assert(atomos:isSpawned())
        assert(atomos:getUntargetable())
    end)
end)
