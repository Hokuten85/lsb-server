-- Evidence: docs/retail-evidence/assault.md#breaking-morale
-- Run with Lua 5.1 from the repository root. Exercise the targetless zone fallback.
local zoneID = 66
local name   = 'breaking_morale'
local vars   = {}
local player = { starts = 0, catches = 0, exits = 0 }
local trainer = { getID = function() return 17047612 end }

xi =
{
    zone = { MAMOOL_JA_TRAINING_GROUNDS = zoneID, BHAFLAU_THICKETS = 52 },
    assault = { mission = { BREAKING_MORALE = 14 }, assaultArea = { MAMOOL_JA_TRAINING_GROUNDS = 1 } },
    keyItem = { MAMOOL_JA_ASSAULT_ORDERS = 1 },
    item = {},
    effect = { ILLUSION = 1 },
}
zones = { [zoneID] = { text = {} } }
Container = { new = function() return {} end }
bit = { band = function(value, mask) assert(value == 0) return 0 end }

dofile('scripts/globals/assault/container.lua')
local handler = dofile('scripts/assaults/Mamool_Ja_Training_Grounds/breaking_morale.lua')
local zone    = dofile('scripts/zones/Mamool_Ja_Training_Grounds/Zone.lua')
local script  = dofile('scripts/zones/Mamool_Ja_Training_Grounds/mobs/Mamool_Ja_Trainer.lua')

GetCachedInstanceScript = function(id, mission)
    assert(id == zoneID and mission == 'breaking_morale')
    return handler
end

local instance =
{
    getZone  = function() return { getID = function() return zoneID end } end,
    getName  = function() return name end,
    getMobs  = function() return {} end,
    getChars = function() return { player } end,
}

function player:isPC() return true end
function player:getInstance() return instance end
function player:getLocalVar(key) return vars[key] or 0 end
function player:setLocalVar(key, value) vars[key] = value end
function player:messageText() end
function player:delStatusEffect(effect) assert(effect == xi.effect.ILLUSION) end
function player:disengage() self.catches = self.catches + 1 end
function player:startEvent(id)
    assert(id == 104)
    self.starts = self.starts + 1
end

function player:setPos(x, y, z, rot, dest)
    if dest then
        assert(dest == xi.zone.BHAFLAU_THICKETS)
        self.exits = self.exits + 1
    else
        assert(x == 51.827 and y == 1.776 and z == -293.913 and rot == 66)
    end
end

local pending = 'BreakingMoraleCatchPending'
script.onMobEngage(trainer, player)
script.onMobEngage(trainer, player)
assert(player.starts == 1 and vars[pending] == trainer:getID())
zone.onEventFinish(player, 105, 0, nil)
name = 'another_mission'
zone.onEventFinish(player, 104, 0, nil)
assert(player.catches == 0 and vars[pending] == trainer:getID())
name = 'breaking_morale'
zone.onEventFinish(player, 104, 0, nil)
assert(player.catches == 1 and vars[pending] == 0, 'targetless catch was not completed')
zone.onEventFinish(player, 104, 0, nil)
assert(player.catches == 1 and player.exits == 0)
zone.onEventFinish(player, 102, 0, nil)
assert(player.exits == 1)
print('Breaking Morale trainer event and zone exit passed')
