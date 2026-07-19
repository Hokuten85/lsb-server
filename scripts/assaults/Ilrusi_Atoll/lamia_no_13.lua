-----------------------------------
-- Assault: Lamia No.13
-- Instance: 5501
--
-- Retail packet evidence:
-- D:/ffxi-evidence/analysis/toau-lamia-no13-analysis-v1.1.0-lsb1be4e2a-20260718.json
-- SHA-256: 90e0616aa4bc8c051fe7547ddb081d332b432e7e8740ccbf8930ab89803770ec
-- Two runs bind entry, effect-17 removal/reapplication, Lamia defeat, Rune event
-- 100, exit event 102, and the observed lockbox items below.  BG Wiki permanent
-- revision 718228 supplies the objective, level, points, NPC roles, and H-8 Rune
-- baseline.  Rates and unsupported dispel-like abilities remain evidence leads.
xi.assault.lamiaNo13 = xi.assault.lamiaNo13 or {}

local lamiaId = 17002517
local fallenNpcIds =
{
    17002518, -- Fallen Volunteer (WAR)
    17002519, -- Fallen Imperial Wizard (BLM)
    17002520, -- Fallen Imperial Trooper (DRK)
}

xi.assault.lamiaNo13.isFallenNpc = function(target)
    local instance = target and target:getInstance()
    return
        target ~= nil and
        instance ~= nil and
        instance:getID() == xi.assault.instance.LAMIA_NO_13 and
        target:getLocalVar('LamiaNo13FallenNpc') == 1
end

xi.assault.lamiaNo13.applyCharm = function(target, lamia)
    if not xi.assault.lamiaNo13.isFallenNpc(target) then
        return false
    end

    target:disengage()
    target:delStatusEffect(xi.effect.CHARM_II)
    target:setAllegiance(xi.allegiance.MOB)
    target:setLocalVar('LamiaNo13Charmed', 1)
    target:addStatusEffect(xi.effect.CHARM_II, { duration = 1800, origin = lamia })
    return true
end

xi.assault.lamiaNo13.tryRemoveCharm = function(target)
    if
        not xi.assault.lamiaNo13.isFallenNpc(target) or
        not target:hasStatusEffect(xi.effect.CHARM_II)
    then
        return false
    end

    target:delStatusEffect(xi.effect.CHARM_II)
    target:setLocalVar('LamiaNo13Charmed', 0)
    target:setAllegiance(xi.allegiance.PLAYER)
    target:disengage()

    local lamia = GetMobByID(lamiaId, target:getInstance())
    if lamia and lamia:isAlive() then
        target:addEnmity(lamia, 0, 1)
        target:updateEnmity(lamia)
    end

    return true
end

local content = InstanceAssault:new(
{
    zoneID           = xi.zone.ILRUSI_ATOLL,
    assaultID        = xi.assault.mission.LAMIA_NO_13,
    instanceID       = xi.assault.instance.LAMIA_NO_13,
    assaultArea      = xi.assault.assaultArea.ILRUSI_ATOLL,
    requiredOrders   = xi.ki.ILRUSI_ASSAULT_ORDERS,

    -- H-8 from BG Wiki; InstanceAssault uses zero-based letter coordinates.
    releasePos       = { x = 7, z = 8 },

    suggestedLevel   = 70,
    basePoints       = 1200,

    entranceParams   =
    {
        instanceID   = xi.assault.instance.LAMIA_NO_13,
        -- Incoming event 222 parameters observed immediately before both zone-55 runs.
        entryEvent   = { 222, 4, 295, 595, 70, 4, 1, 627210, 2063 },
        confirmEvent = { 222, 4 },
        -- TODO: Confirm party-member event 227 and option 0 with a multi-client
        -- capture; the two evidence runs only bind the commander's event 222 flow.
        memberEvent  = { 227, 0 },
    },
})

content.mobs =
{
    { baseID = lamiaId, offset = 3 },
}

content.loot =
{
    -- The capture did not expose the appraisal category reliably.  These four
    -- equal provisional weights are the BG Wiki-listed categories and must be
    -- replaced by the accumulating probability ledger when enough runs exist.
    appraisalReward =
    {
        {
            { itemId = xi.item.UNAPPRAISED_BOX,      weight = 2500 },
            { itemId = xi.item.UNAPPRAISED_NECKLACE, weight = 2500 },
            { itemId = xi.item.UNAPPRAISED_FOOTWEAR, weight = 2500 },
            { itemId = xi.item.UNAPPRAISED_BOW,      weight = 2500 },
        },
    },

    -- One opened lockbox emitted these three ordered item slots (4119, 4173,
    -- 13688).  Keep the initial pass deterministic and evidence-exact.
    -- TODO: Replace each deterministic slot with a condition-aware probability
    -- table after independently initiated runs observe alternate outcomes.
    bonusLoot =
    {
        { { itemId = xi.item.HI_POTION_P3,   weight = 10000 } },
        { { itemId = xi.item.HI_RERAISER,    weight = 10000 } },
        { { itemId = xi.item.HI_POTION_TANK, weight = 10000 } },
    },
}

function content:onInstanceCreated(instance)
    InstanceAssault.onInstanceCreated(self, instance)

    local lamia = GetMobByID(lamiaId, instance)
    if not lamia then
        return
    end

    for _, fallenNpcId in ipairs(fallenNpcIds) do
        local fallenNpc = GetMobByID(fallenNpcId, instance)
        if fallenNpc then
            fallenNpc:setLocalVar('LamiaNo13FallenNpc', 1)
            xi.assault.lamiaNo13.applyCharm(fallenNpc, lamia)

            fallenNpc:addListener('ROAM_TICK', 'LAMIA_NO13_FALLEN_ROAM', function(npc)
                if
                    npc:getLocalVar('LamiaNo13Charmed') == 0 and
                    not npc:getTarget() and
                    lamia:isAlive()
                then
                    npc:addEnmity(lamia, 0, 1)
                    npc:updateEnmity(lamia)
                end
            end)
        end
    end

    lamia:addListener('DEATH', 'LAMIA_NO13_COMPLETE', function(mob)
        local mobInstance = mob:getInstance()
        for _, fallenNpcId in ipairs(fallenNpcIds) do
            local fallenNpc = GetMobByID(fallenNpcId, mobInstance)
            if fallenNpc and fallenNpc:isAlive() then
                fallenNpc:delStatusEffect(xi.effect.CHARM_II)
                fallenNpc:setLocalVar('LamiaNo13Charmed', 0)
                fallenNpc:setAllegiance(xi.allegiance.PLAYER)
                fallenNpc:disengage()
            end
        end

        -- Both packet runs order Lamia defeat before Rune interaction/event 100.
        if not mobInstance:completed() then
            mobInstance:complete()
        end
    end)
end

return content:register()
