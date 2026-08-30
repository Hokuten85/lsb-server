-- Semantic regression harness for the evidence-bound passive Assault entry path.
-- This is deliberately a minimal Lua 5.1 harness, not a gameplay simulation.

local function makePlayer()
    local player =
    {
        startCount = 0,
        startArgs = nil,
    }

    function player:hasKeyItem()
        return true
    end

    function player:startEvent(...)
        self.startCount = self.startCount + 1
        self.startArgs = { ... }
    end

    function player:setLocalVar()
    end

    return player
end

-- The container only needs Container:new and the globals referenced by the
-- trigger function during this focused test.
Container =
{
    new = function(_, prefix)
        return { prefix = prefix }
    end,
}

xi =
{
    assault = {},
    instance =
    {
        clearInstance = function()
        end,
    },
    ki =
    {
        ASSAULT_ARMBAND = 1,
    },
}

InstanceAssault = nil
dofile('scripts/globals/assault/container.lua')

local function runTrigger(content)
    local player = makePlayer()
    local npc = {}
    local calls = {}

    xi.assault.contentsByZone =
    {
        [55] = { content },
    }
    xi.assault.checkRequirements = function(_, candidate)
        return candidate == content
    end

    xi.assault.onAssaultUpdate = function(actualPlayer, csid, option, actualNpc)
        calls[#calls + 1] =
        {
            player = actualPlayer,
            csid = csid,
            option = option,
            npc = actualNpc,
        }
        return true
    end

    xi.assault.onRunicTrigger(player, npc, 55)

    return player, npc, calls
end

local passive =
{
    entranceParams =
    {
        entryEvent = { 222, 4, 295, 595, 70, 4, 1, 0, 2063 },
        createOnTrigger = true,
        passiveEntryOption = 4,
    },
}

local passivePlayer, passiveNpc, passiveCalls = runTrigger(passive)
assert(passivePlayer.startCount == 1, 'passive entry must start exactly one event')
assert(passivePlayer.startArgs[1] == 222, 'passive entry started the wrong event id')
assert(passivePlayer.startArgs[2] == 4, 'passive entry started with the wrong first parameter')
assert(#passiveCalls == 1, 'passive entry must invoke creation exactly once')
assert(passiveCalls[1].player == passivePlayer, 'passive entry forwarded the wrong player')
assert(passiveCalls[1].csid == 222, 'passive entry forwarded the wrong event id')
assert(passiveCalls[1].option == 4, 'passive entry forwarded the wrong no-cap selector')
assert(passiveCalls[1].npc == passiveNpc, 'passive entry forwarded the wrong NPC')

local ordinary =
{
    entranceParams =
    {
        entryEvent = { 219, 41, -4, 0, 60, 4, 1 },
    },
}

local ordinaryPlayer, _, ordinaryCalls = runTrigger(ordinary)
assert(ordinaryPlayer.startCount == 1, 'ordinary entry must start exactly one event')
assert(#ordinaryCalls == 0, 'ordinary entry must remain update-driven')

print('Lamia No. 13 passive-entry semantic checks passed')
