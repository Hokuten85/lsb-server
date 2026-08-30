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
--   * Scaffold decision: toau-lamia-no13-scaffold-decision-v2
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
-- member event is the least-risk explicit emulator fallback (event 222, option
-- 0); no member capture binds it.  Event 227 / client opcode 0x47 remains an
-- unresolved recording target and is intentionally inert.  Do not treat the
-- fallback as verified retail behavior.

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

    -- The retained 0x00E state observations place the Rune at the
    -- Lamia-instance location below.  This is an observed post-entry position,
    -- not a reconstruction of the unobserved server event packet.
    -- Source: focused report SHA-256
    -- 05e52e30e471bacc9bce71ace49e82240a6523e8d5493776edad5c3e52501bc2.
    runeOfReleasePos = { x = 60.000, y = -3.978, z = -145.000, rot = 64 },

    -- The same report observed the Ancient Lockbox at
    -- (63.000, -3.927, -144.999, 64).  It remains a recorded fact only: this
    -- scaffold does not expose the box until its loot and trigger contract are
    -- confirmed.

    -- Level 70 and 1,200 base points are the pinned BG Wiki/LSB comparison
    -- baseline.  They are not inferred from the event-222 bytecode.
    suggestedLevel   = 70,
    basePoints       = 1200,

    entranceParams   =
    {
        instanceID   = xi.assault.instance.LAMIA_NO_13,
        -- The zero at index 7 is an explicitly temporary placeholder; see the
        -- provenance block above.  All other values are the first complete
        -- historical leader sample, including event 222 and incoming numeric
        -- parameter 1 value 4 (not a finish option).
        entryEvent   = { 222, 4, 295, 595, 70, 4, 1, 0, 2063 },
        -- Both retained transactions finish with event 222, option 0.  The
        -- entry array's second element is incoming numeric parameter 1; it is
        -- not the finish option.
        confirmEvent = { 222, 0 },
        -- Required by InstanceAssault.  The current DAT has no member capture,
        -- so use the decoded event 222 as an emulator-only fallback.  Event 227
        -- / client opcode 0x47 remains unresolved and is intentionally inert.
        memberEvent  = { 222, 0 },
        -- The current event 222 emits no client event-control/update packets.
        -- The shared Assault trigger therefore performs validated creation
        -- server-side after starting the passive presentation event.
        createOnTrigger    = true,
        -- Incoming event parameter 1 is 4.  The shared path masks its low bits
        -- to select the existing no-cap level semantics; this is not a finish
        -- option and is not a recovered member protocol.
        passiveEntryOption = 4,
    },
})

-- SQL binds Lamia and three Fallen entity rows to instance 5501.  This scaffold
-- intentionally spawns Lamia only; the Fallen rows remain inert evidence until
-- their allegiance/charm lifecycle is captured.  No new entity IDs or spawn
-- coordinates are invented here.
content.mobs =
{
    { baseID = ID.mob.LAMIA_NO_13, offset = 0 },
}

function content:onInstanceCreated(instance)
    InstanceAssault.onInstanceCreated(self, instance)

    local lamia = GetMobByID(ID.mob.LAMIA_NO_13, instance)
    if not lamia then
        return
    end

    -- Both retained historical runs show Lamia's defeat before Rune event 100
    -- and the subsequent event-102 exit.  Completing the instance here exposes
    -- the Rune-only completion path below without asserting any unknown combat,
    -- charm, dispel, lockbox, or reward mechanics.
    lamia:addListener('DEATH', 'LAMIA_NO13_COMPLETE', function(mob)
        local mobInstance = mob:getInstance()
        if mobInstance and not mobInstance:completed() then
            mobInstance:complete()
        end
    end)
end

function content:onInstanceComplete(instance)
    -- The focused packet report binds Lamia defeat to completion and Rune event
    -- 100, but does not bind lockbox reward behavior.  Reveal the Rune only so
    -- the scaffold cannot present an unusable or misleading chest.  The shared
    -- Assault completion helper is intentionally not called because it reveals
    -- both NPCs.
    local rune = GetNPCByID(ID.npc.RUNE_OF_RELEASE, instance)
    if rune then
        rune:setStatus(xi.status.NORMAL)
    end

    local pos = self.releasePos
    for _, entity in pairs(instance:getChars()) do
        entity:messageSpecial(ID.text.RUNE_UNLOCKED_POS, pos.x, pos.z)
    end
end

-- Deliberately absent until current-retail evidence is bound:
--   * fallen-NPC Charm II/dispel/release state machine;
--   * Belly Dance reapplication and target/range rules;
--   * party-member event ID/parameters and finish option;
--   * loot category/slot probabilities and appraisal behavior;
--   * exact event-222 parameter-7 construction.
-- The SQL-bound Fallen Volunteer, Fallen Imperial Wizard, and Fallen Imperial
-- Trooper rows remain documented in sql/instance_entities.sql and
-- sql/mob_spawn_points.sql, but are not spawned as ordinary hostile mobs here.
-- The older divergent implementation c7e97b7658 is a hypothesis source only,
-- not authority for enabling any of those mechanics.

return content:register()
