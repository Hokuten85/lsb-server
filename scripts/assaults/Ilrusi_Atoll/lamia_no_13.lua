-- Evidence: docs/retail-evidence/assault.md#lamia-no-13
-----------------------------------
-- Assault: Lamia No.13
-- Instance: 5501
--
-- Retail packet evidence:
-- Analysis artifact toau-lamia-no13-analysis-v1.1.0-lsb1be4e2a-20260718.json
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
        instance:getZone():getID() == xi.zone.ILRUSI_ATOLL and
        instance:getName() == 'lamia_no_13' and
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

    -- TODO: Confirm the exact retail allegiance transition and initial hate
    -- values with a correlated action/claim/video capture.  The focused packet
    -- report proves target changes but exposes neither allegiance nor a full
    -- enmity list; this minimum enmity keeps the released NPC combat-capable.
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
    instanceName     = 'lamia_no_13',
    assaultArea      = xi.assault.assaultArea.ILRUSI_ATOLL,
    requiredOrders   = xi.keyItem.ILRUSI_ASSAULT_ORDERS,

    -- H-8 from BG Wiki; InstanceAssault uses zero-based letter coordinates.
    releasePos       = { x = 7, z = 8 },

    -- Packet-direct positions from run 2 observations 2348 (Rune) and 2355
    -- (Lockbox), normalized from 0x00E's legacy X/Z/Y wire axes to LSB X/Y/Z.
    -- Source raw SHA-256 d874689c881d88d03b51ae2c08ad8181350b718fface455663b9817cfc133a81;
    -- normalized SHA-256 d313d06e3dabedd45148f915c27dc141dd9b6e42c279bdf414196de86a4071e8.
    -- These override the unrelated generic SQL positions.
    runeOfReleasePos = { x = 60.000, y = -3.978, z = -145.000, rot = 64 },
    ancientBoxPos    = { x = 63.000, y = -3.927, z = -144.999, rot = 64 },

    suggestedLevel   = 70,
    basePoints       = 1200,

    entranceParams   =
    {
        -- Event 222's seventh numeric field varied (627210/647460) between two
        -- runs by the same player, so it is an allocation/session value rather
        -- than a Lamia constant.  Zero is the conservative client default until
        -- its construction rule is decoded; never freeze a captured token here.
        entryEvent   = { 222, 4, 295, 595, 70, 4, 1, 0, 2063 },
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
    -- BG Wiki oldid 718228 establishes these four appraisal categories, but
    -- neither it nor the two captures establishes their relative rates.  Equal
    -- provisional weights keep the lockbox playable and are an explicit lead,
    -- not a packet-derived probability claim.
    appraisalReward =
    {
        {
            { itemId = xi.item.UNAPPRAISED_BOX,      weight = 2500 },
            { itemId = xi.item.UNAPPRAISED_NECKLACE, weight = 2500 },
            { itemId = xi.item.UNAPPRAISED_FOOTWEAR, weight = 2500 },
            { itemId = xi.item.UNAPPRAISED_BOW,      weight = 2500 },
        },
    },

    -- Run 1 proves that at least three ordinary treasure slots can be emitted
    -- (4119, 4173, 13688).  BG Wiki oldid 718228 supplies the four-item candidate
    -- set, but no source establishes slot-specific weights.  Use three identical
    -- provisional groups with an explicit no-drop outcome instead of turning
    -- the one captured result into three guaranteed drops.  Run 2's item 4101
    -- occurred 620 observations before completion and is Lamia's Water Crystal
    -- mob drop, not an Ancient Lockbox candidate.
    -- TODO: Replace these best-guess groups with condition-aware probabilities
    -- from the accumulating post-completion treasure ledger.
    bonusLoot =
    {
        {
            { itemId = xi.item.HI_ETHER_TANK,  weight = 2000 },
            { itemId = xi.item.HI_POTION_P3,   weight = 2000 },
            { itemId = xi.item.HI_POTION_TANK, weight = 2000 },
            { itemId = xi.item.HI_RERAISER,    weight = 2000 },
            { itemId = xi.item.NONE,           weight = 2000 },
        },
        {
            { itemId = xi.item.HI_ETHER_TANK,  weight = 2000 },
            { itemId = xi.item.HI_POTION_P3,   weight = 2000 },
            { itemId = xi.item.HI_POTION_TANK, weight = 2000 },
            { itemId = xi.item.HI_RERAISER,    weight = 2000 },
            { itemId = xi.item.NONE,           weight = 2000 },
        },
        {
            { itemId = xi.item.HI_ETHER_TANK,  weight = 2000 },
            { itemId = xi.item.HI_POTION_P3,   weight = 2000 },
            { itemId = xi.item.HI_POTION_TANK, weight = 2000 },
            { itemId = xi.item.HI_RERAISER,    weight = 2000 },
            { itemId = xi.item.NONE,           weight = 2000 },
        },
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
