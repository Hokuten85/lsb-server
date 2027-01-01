-- Evidence: docs/retail-evidence/toau.md#arrapago-remnants
-----------------------------------
-- Salvage: Arrapago Remnants
-----------------------------------
local ID = zones[xi.zone.ARRAPAGO_REMNANTS]
-----------------------------------
local instanceObject = {}

instanceObject.afterInstanceRegister = function(player)
    local instance = player:getInstance()
    player:messageSpecial(ID.text.TIME_TO_COMPLETE, instance:getTimeLimit() / 60)
    player:messageSpecial(ID.text.SALVAGE_START, 1)
    player:addStatusEffect(xi.effect.ENCUMBRANCE_I, { power = 0xFFFF, duration = 6000, origin = player })
    player:addStatusEffect(xi.effect.OBLIVISCENCE, { duration = 6000, origin = player })
    player:addStatusEffect(xi.effect.OMERTA, { power = 0x3F, duration = 6000, origin = player })
    player:addStatusEffect(xi.effect.IMPAIRMENT, { power = 3, duration = 6000, origin = player })
    player:addStatusEffect(xi.effect.DEBILITATION, { power = 0x1FF, duration = 6000, origin = player })
    for i = 0, 15 do
        player:unequipItem(i)
    end
end

instanceObject.onInstanceCreated = function(instance)
    for _, v in pairs(ID.npc[1][1]) do
        local npc = GetNPCByID(v, instance)

        if npc then
            npc:setStatus(xi.status.NORMAL)
        end
    end

    -- Packet evidence artifact SHA256:
    -- 0B8F4BE2A13E5A5CA64803CE6091480AE76D0793EE3F3766C9EB795279CB960B
    -- Reset the reusable pool through this instance so simultaneous Salvage
    -- runs cannot share contents or visibility.  Only the entrance cell crate
    -- starts visible; crate spawn eligibility remains an unresolved lead.
    xi.salvage.resetTempBoxesForInstance(instance, xi.zone.ARRAPAGO_REMNANTS)

    local initialCrate = GetNPCByID(ID.npc.INITIAL_ARMOURY_CRATE, instance)
    if initialCrate then
        initialCrate:resetLocalVars()
        initialCrate:setAnimationSub(8)
        initialCrate:setStatus(xi.status.NORMAL)
    end

    instance:setStage(1)
    instance:setProgress(0)
end

instanceObject.onInstanceCreatedCallback = function(player, instance)
    if instance then
        player:setInstance(instance)
        player:setPos(0, 0, 0, 0, instance:getZone():getID())
    end
end

instanceObject.onInstanceTimeUpdate = function(instance, elapsed)
    xi.instance.updateInstanceTime(instance, elapsed, ID.text)
end

instanceObject.onInstanceFailure = function(instance)
    local chars = instance:getChars()

    for i, v in pairs(chars) do
        v:messageSpecial(ID.text.MISSION_FAILED, 10, 10)
        v:startEvent(1)
    end
end

instanceObject.onInstanceComplete = function(instance)
end

instanceObject.onTriggerAreaEnter = function(player, triggerArea, instance)
    local areaID = triggerArea:getTriggerAreaID()

    if areaID <= 11 then
        player:startEvent(199 + areaID)
    elseif
        areaID == 12 and
        instance:completed() and
        player:getLocalVar('arrapagoExitPrompt') == 0
    then
        -- Packet evidence artifact SHA256:
        -- 605D7D5CD603C6B5FA660A8F881F4125FF302243019553380625762BDD303963
        -- Event 211 is observed at the final telepad after Armored Chariot's
        -- defeat; accepting it is immediately followed by zone-exit event 1.
        player:startOptionalCutscene(211, { cs_option = 1 })
        player:setLocalVar('arrapagoExitPrompt', 1)
    end
end

instanceObject.onTriggerAreaLeave = function(player, triggerArea, instance)
    if triggerArea:getTriggerAreaID() == 12 then
        player:setLocalVar('arrapagoExitPrompt', 0)
    end
end

instanceObject.onInstanceProgressUpdate = function(instance, progress, elapsed)
    if instance:getStage() == 1 and progress == 10 then
        SpawnMob(ID.mob[1][2].rampart, instance)
    elseif instance:getStage() == 2 and progress == 2 then -- attempt to spawn slot
        GetNPCByID(ID.npc[2][2].SLOT, instance):setStatus(xi.status.NORMAL)
    elseif instance:getStage() == 2 and progress == 3 then -- attempt to spawn socket
        GetNPCByID(ID.npc[2][2].SOCKET, instance):setStatus(xi.status.NORMAL)
    elseif instance:getStage() == 3 and progress == 1 then
        SpawnMob(ID.mob[2][0].astrologer, instance)
    elseif instance:getStage() == 6 and progress == 1 then
        GetNPCByID(ID.npc[6].DOOR, instance):setLocalVar('start', GetSystemTime())
    elseif instance:getStage() == 7 and progress == 0 then
        local door = GetNPCByID(ID.npc[6].DOOR, instance)
        if door then
            door:setLocalVar('current', GetSystemTime())
            if door:getLocalVar('current') - door:getLocalVar('start') <= 420 then
                SpawnMob(ID.mob[6].treasure_hunter1, instance)
                SpawnMob(ID.mob[6].treasure_hunter2, instance)
                SpawnMob(ID.mob[6].qiqirn_mine_1, instance)
                SpawnMob(ID.mob[6].qiqirn_mine_2, instance)
            end
        end
    end
end

instanceObject.onEventUpdate = function(player, csid, option, npc)
end

instanceObject.onEventFinish = function(player, csid, option, npc)
    local instance = player:getInstance()

    if csid == 1 then
        -- Event 1 immediately follows the accepted packet-observed event 211.
        for _, member in pairs(instance:getChars()) do
            member:setPos(0, 0, 0, 0, xi.zone.ALZADAAL_UNDERSEA_RUINS)
        end
    elseif csid >= 200 and csid <= 203 and option == 1 then
        for id = ID.mob[2][csid - 199].mobs_start, ID.mob[2][csid - 199].mobs_end do
            SpawnMob(id, instance)
        end

        instance:setProgress(csid - 199)
        for id = ID.mob[1][2].rampart, ID.mob[1][2].mobs_end do
            DespawnMob(id, instance)
        end
    elseif csid == 204 and option == 1 then
        for i = 1, 2 do
            for id = ID.mob[3][i].mobs_start, ID.mob[3][i].mobs_end do
                SpawnMob(id, instance)
            end
        end

        instance:setProgress(csid - 203)
            for id = ID.mob[2][4].mobs_start, ID.mob[2][0].astrologer do
                DespawnMob(id, instance)
            end
        DespawnMob(ID.mob[2][2].princess, instance)
        DespawnMob(ID.mob[2][3].wahzil, instance)
    elseif (csid == 205 or csid == 206) and option == 1 then
        for id = ID.mob[4][csid - 204].mobs_start, ID.mob[4][csid - 204].mobs_end do
            SpawnMob(id, instance)
            SpawnMob(ID.mob[4][csid - 204].rampart2, instance)
        end

        instance:setProgress(csid - 204)
        for id = ID.mob[3][1].mobs_start, ID.mob[3].qiqirn_mine_2 do
            DespawnMob(id, instance)
        end
    elseif (csid == 207 or csid == 208) and option == 1 then
        for i = 1, 3 do
            for id = ID.mob[5][csid - 206][i].mobs_start, ID.mob[5][csid - 206][i].mobs_end do
                SpawnMob(id, instance)
            end
        end

        SpawnMob(ID.mob[5][csid - 206].rampart1, instance)
        SpawnMob(ID.mob[5][csid - 206].rampart2, instance)
        SpawnMob(ID.mob[5][csid - 206].rampart3, instance)
        instance:setProgress(csid - 206)
        for id = ID.mob[4][1].mobs_start, ID.mob[4].qiqirn_mine_1 do
            DespawnMob(id, instance)
        end
    elseif csid == 209 and option == 1 then
        for id = ID.mob[6][1].mobs_start, ID.mob[6][1].mobs_end do
            SpawnMob(id, instance)
        end

        SpawnMob(ID.mob[6].rampart1, instance)
        SpawnMob(ID.mob[6].rampart2, instance)
        instance:setProgress(csid - 208)
        for id = ID.mob[5][1][1].mobs_start, ID.mob[5][2].chariot do
            DespawnMob(id, instance)
        end
    elseif csid == 210 and option == 1 then
        SpawnMob(ID.mob[7][1].chariot, instance)
        instance:setProgress(csid - 209)
        for id = ID.mob[6].rampart1, ID.mob[6].rampart4 do
            DespawnMob(id, instance)
        end
    elseif csid == 211 and option == 1 then
        -- The captured response to event 211 is followed by exit event 1.
        for _, member in pairs(instance:getChars()) do
            member:startCutscene(1)
        end
    end
end

return instanceObject
