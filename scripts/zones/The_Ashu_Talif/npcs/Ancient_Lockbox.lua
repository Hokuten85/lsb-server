-----------------------------------
-- Area: The Ashu Talif
--  NPC: Ancient Lockbox (Targeting the Captain)
-----------------------------------
local entity = {}

local observedReward =
{
    xi.item.GOLD_BEASTCOIN,
    xi.item.CHRYSOBERYL,
    xi.item.MOONSTONE,
    xi.item.KOGA_SHURIKEN,
}

entity.onTrigger = function(player, npc)
    local instance = player:getInstance()
    if
        not instance or
        not instance:completed() or
        npc:getLocalVar('targetingCaptainOpen') ~= 0
    then
        return
    end

    npc:setLocalVar('targetingCaptainOpen', 1)
    npc:setUntargetable(true)
    npc:entityAnimationPacket(xi.animationString.OPEN_CRATE_GLOW)

    -- Both independent retail runs exposed the same four names from a lockbox.
    -- Use the canonical LSB IDs (748/801/802/18712); an earlier raw 0x0D2 offset
    -- interpretation produced 789/813/751 for the first three, which conflicts
    -- with both caplog text and item_basic.sql.  No weights are inferred from two
    -- same-condition observations.  Until the bonus-box appraisal origins/rates
    -- are captured, every earned lockbox uses this deterministic playable baseline.
    -- Full-log SHA-256 values:
    -- 79fee0f8632cef05b36144d51138e0f5a60e239435be72b2ee0456e7f030d8ee
    -- 980b6b8b096c989289d81dfdb77366d417f1d6a7b5ec36fa21fbe0e55913c889
    for _, itemId in ipairs(observedReward) do
        player:addTreasure(itemId)
    end

    npc:timer(15000, function(crate)
        crate:entityAnimationPacket(xi.animationString.STATUS_DISAPPEAR)
    end)

    npc:timer(16000, function(crate)
        crate:setStatus(xi.status.DISAPPEAR)
    end)
end

return entity
