-----------------------------------
-- Area: Mamool Ja Training Grounds
-- NPC: Viscous Liquid (Breaking Morale)
-----------------------------------
local ID = zones[xi.zone.MAMOOL_JA_TRAINING_GROUNDS]
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    player:startEvent(103)
end

entity.onEventFinish = function(player, csid, option, npc)
    if csid == 103 and option == 1 then
        -- PacketViewer 0x063 proves effect 258 and 0x00D proves costume 1624.
        -- FFXIclopedia supplies the 30 HP/tick damage baseline.  The short delay
        -- mirrors Mamook's established CS-unlock race workaround.
        player:timer(100, function(playerArg)
            playerArg:addStatusEffect(xi.effect.ILLUSION, { power = 1624, duration = 900, origin = playerArg, subPower = 30 })
        end)

        player:messageText(player, ID.text.PECULIAR_SENSATION, true)
    end
end

return entity
