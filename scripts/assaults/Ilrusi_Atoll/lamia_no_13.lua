-----------------------------------
-- Assault: Lamia No. 13
-- Instance: 5501
-- Objective: Defeat Lamia No. 13.
-----------------------------------
--
-- This is an evidence-bound scaffold.  It intentionally contains only facts
-- that are supported by the current comparison record.  It is not a claim
-- that every retail interaction has been recovered.
--
-- Primary comparison records:
--   * Current-client event 222 payload SHA-256:
--     b21b1e4fdc63a366e4e66d878565d4b75294dc1a3801f0094b0aec179d3476c4
--   * Current-client/DAT dossier: xidat.event-cfg.zone054.v3
--   * Historical Lamia entry/packet report SHA-256:
--     05e52e30e471bacc9bce71ace49e82240a6523e8d5493776edad5c3e52501bc2
--   * Historical entry-parameter report SHA-256:
--     75916e6f317bd0b673b6b5fdb44ea5fbc848f8c716177690910e028131435bd8
--   * Current-LSB resolution: toau.lamia-no13.event222.current.v1
--   * Wiki baseline: BG Wiki Lamia No. 13 oldid 718228
--
-- Two historical leader event-start samples are retained verbatim here:
--   4,295,595,70,4,1,627210,2063
--   4,295,595,70,4,1,647460,2063
-- The seventh numeric value varies between those runs.  No construction rule
-- is known.  The current event-222 DAT uses no WorkLocal operands and does not
-- consume that value, so this scaffold uses zero as a framework-safe placeholder
-- rather than inventing a formula or freezing one observed token.  Replace it
-- only after a current-retail capture proves the server construction rule.
--
-- The framework requires entryEvent, confirmEvent, and memberEvent.  The
-- entry/confirm values are aligned to the observed leader event 222.  The
-- member event is the least-risk explicit placeholder (event 227, option 0)
-- based on the older implementation hypothesis; no member capture binds it.
-- Do not treat that member event as verified retail behavior.

local ID = zones[xi.zone.ILRUSI_ATOLL]

local content = InstanceAssault:new(
{
    zoneID           = xi.zone.ILRUSI_ATOLL,
    assaultID        = xi.assault.mission.LAMIA_NO_13,
    instanceID       = xi.assault.instance.LAMIA_NO_13,
    assaultArea      = xi.assault.assaultArea.ILRUSI_ATOLL,
    requiredOrders   = xi.ki.ILRUSI_ASSAULT_ORDERS,

    -- BG Wiki oldid 718228 places the completion Rune at H-8.  The shared
    -- Assault completion path converts these zero-based grid coordinates into
    -- the standard completion message.
    releasePos       = { x = 7, z = 8 },

    -- The retained 0x00E state observations place these shared SQL NPCs at
    -- the Lamia-instance locations below.  This is an observed post-entry
    -- position, not a reconstruction of the unobserved server event packet.
    -- Source: focused report SHA-256
    -- 05e52e30e471bacc9bce71ace49e82240a6523e8d5493776edad5c3e52501bc2.
    runeOfReleasePos = { x = 60.000, y = -3.978, z = -145.000, rot = 64 },
    ancientBoxPos    = { x = 63.000, y = -3.927, z = -144.999, rot = 64 },

    -- Level 70 and 1,200 base points are the pinned BG Wiki/LSB comparison
    -- baseline.  They are not inferred from the event-222 bytecode.
    suggestedLevel   = 70,
    basePoints       = 1200,

    entranceParams   =
    {
        instanceID   = xi.assault.instance.LAMIA_NO_13,
        -- The zero at index 7 is an explicitly temporary placeholder; see the
        -- provenance block above.  All other values are the first complete
        -- historical leader sample, including event 222 and finish option 4.
        entryEvent   = { 222, 4, 295, 595, 70, 4, 1, 0, 2063 },
        confirmEvent = { 222, 4 },
        -- Required by InstanceAssault.  This is not supported by a retained
        -- member capture and must remain a recording gate.
        memberEvent  = { 227, 0 },
    },
})

-- SQL already binds these four IDs to instance 5501.  The framework's normal
-- setup spawns them from this range; no new entity IDs or spawn coordinates are
-- invented here.
content.mobs =
{
    { baseID = ID.mob.LAMIA_NO_13, offset = 3 },
}

function content:onInstanceCreated(instance)
    InstanceAssault.onInstanceCreated(self, instance)

    local lamia = GetMobByID(ID.mob.LAMIA_NO_13, instance)
    if not lamia then
        return
    end

    -- Both retained historical runs show Lamia's defeat before Rune event 100
    -- and the subsequent event-102 exit.  Completing the instance here exposes
    -- the shared Rune/Ancient Lockbox lifecycle without asserting any unknown
    -- combat, charm, dispel, or reward mechanics.
    lamia:addListener('DEATH', 'LAMIA_NO13_COMPLETE', function(mob)
        local mobInstance = mob:getInstance()
        if mobInstance and not mobInstance:completed() then
            mobInstance:complete()
        end
    end)
end

-- Deliberately absent until current-retail evidence is bound:
--   * fallen-NPC Charm II/dispel/release state machine;
--   * Belly Dance reapplication and target/range rules;
--   * party-member event ID/parameters and finish option;
--   * loot category/slot probabilities and appraisal behavior;
--   * exact event-222 parameter-7 construction.
-- The older divergent implementation c7e97b7658 is a hypothesis source only,
-- not authority for enabling any of those mechanics.

return content:register()
