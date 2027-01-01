-- Evidence: docs/retail-evidence/assault.md#wamoura-farm-raid
-----------------------------------
-- Eclosion
-- Morphs a Wamouracampa into a Wamoura
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    local mobID    = mob:getID()
    local instance = mob:getInstance()

    -- The packet timing below is scoped to Wamoura Farm Raid.  Preserve the
    -- established open-world lifecycle until equivalent evidence exists for it.
    if
        not instance or
        instance:getZone():getID() ~= xi.zone.LEBROS_CAVERN or
        instance:getName() ~= 'wamoura_farm_raid'
    then
        mob:timer(4000, function(mobArg)
            mobArg:setStatus(xi.status.INVISIBLE)
            DespawnMob(mobID)
            DisallowRespawn(mobID, true)

            local wamoura = GetMobByID(mobID + 1)
            if not wamoura then
                return
            end

            SpawnMob(mobID + 1)
            wamoura:setPos(mobArg:getXPos(), mobArg:getYPos(), mobArg:getZPos(), mobArg:getRotPos())

            wamoura:addListener('DESPAWN', 'WAMOURA_DESPAWN', function(wamouraMob)
                GetMobByID(mobID):setRespawnTime(GetMobRespawnTime(mobID))
                DisallowRespawn(mobID, false)
            end)
        end)

        skill:setMsg(xi.msg.basic.NONE)

        return 0
    end

    -- Retail packet evidence (2019-11-22 capture, normalized observation SHA-256
    -- fc653e5655036bd2b255b66dab9f38c8a21eacbe7fe0e09aad7085683493d664)
    -- shows the Wamoura child appearing two seconds after Eclosion finishes with
    -- the parent's position/heading.  Resolve and spawn against this instance so
    -- one Assault copy cannot transform an actor in another copy of the zone.
    mob:timer(2000, function(mobArg)
        local mobInstance = mobArg:getInstance()
        local wamoura     = GetMobByID(mobID + 1, mobInstance)
        if not wamoura then
            return
        end

        wamoura:setSpawn(mobArg:getXPos(), mobArg:getYPos(), mobArg:getZPos(), mobArg:getRotPos())
        SpawnMob(mobID + 1, mobInstance)
    end)

    -- The same run retains the old Campa actor, then changes byte 0x20 of its
    -- 0x00E entity update from status 1 to the otherwise-undocumented status 7
    -- at +13 seconds.  Its adjacent flags change from 0x00000081 to 0x00000881;
    -- LSB's 0x800 entity flag is UNTARGETABLE, so express that observed client
    -- behavior through entity state instead of manufacturing a packet byte.
    -- Keep status 7 opaque: it is not xi.status.INVISIBLE (3), and the capture
    -- does not establish broader status-7 semantics.
    mob:timer(13000, function(mobArg)
        mobArg:setUntargetable(true)
        mobArg:setStatus(xi.status.STATUS_7)
    end)

    -- Its first explicit despawn is observed at +229 seconds.  Instance mobs do
    -- not need the old global DisallowRespawn toggle, which targeted the zone's
    -- base entity rather than this particular instance clone.
    mob:timer(229000, function(mobArg)
        local mobInstance = mobArg:getInstance()
        mobArg:setRespawnTime(0)
        DespawnMob(mobID, mobInstance)
    end)

    skill:setMsg(xi.msg.basic.NONE)

    return 0
end

return mobskillObject
