-- Evidence: docs/retail-evidence/assault.md#runic-seal-entry
-- Run with Lua 5.1 from the repository root. Only the native API is stubbed.
xi =
{
    zone = { LEUJAOAM_SANCTUM = 69, MAMOOL_JA_TRAINING_GROUNDS = 66, LEBROS_CAVERN = 63, PERIQIA = 56, ILRUSI_ATOLL = 55 },
    keyItem = setmetatable({}, { __index = function(_, key) return key end }),
    item = {},
    instance = {},
}
Container = { new = function() return {} end }
dofile('scripts/enum/assault.lua')
dofile('scripts/globals/assault/data.lua')
dofile('scripts/globals/assault/container.lua')

local paths =
{
    [xi.zone.LEUJAOAM_SANCTUM]           = 'Leujaoam_Sanctum',
    [xi.zone.MAMOOL_JA_TRAINING_GROUNDS] = 'Mamool_Ja_Training_Grounds',
    [xi.zone.LEBROS_CAVERN]              = 'Lebros_Cavern',
    [xi.zone.PERIQIA]                    = 'Periqia',
    [xi.zone.ILRUSI_ATOLL]               = 'Ilrusi_Atoll',
}

zones = {}
local ids = setmetatable({}, { __index = function() return 1 end })
for zone in pairs(paths) do
    zones[zone] = { mob = ids, npc = ids, text = ids }
end

local calls, fallbacks = 0, 0
GetCachedInstanceScript = function(zone, name)
    calls = calls + 1
    return dofile('scripts/assaults/' .. paths[zone] .. '/' .. name .. '.lua')
end

xi.instance.clearInstance = function(player) player.requestedInstance = nil end
xi.instance.onTrigger = function()
    fallbacks = fallbacks + 1
    return true
end

local player = { armband = true }
function player:getData() return self end
function player:getCurrentAssault() return self.mission end
function player:hasKeyItem(ki) return ki == self.orders or (self.armband and ki == xi.keyItem.ASSAULT_ARMBAND) end
function player:getCharVar() return 0 end
function player:getMainLvl() return 75 end
function player:getZoneID() return xi.zone.ILRUSI_ATOLL end
function player:messageSpecial(_, key) assert(key == xi.keyItem.ASSAULT_ARMBAND) end
function player:startEvent(...) self.event = { ... } end

local trigger = xi.assault.onRunicTrigger
player.mission = xi.assault.mission.LAMIA_NO_13
trigger(player, nil, xi.zone.PERIQIA)
player.mission = xi.assault.mission.LEBROS_SUPPLIES
trigger(player, nil, xi.zone.LEBROS_CAVERN)
assert(calls == 0 and fallbacks == 2)

local missions =
{
    'lamia_no_13', 'wamoura_farm_raid', 'breaking_morale', 'saving_private_ryaaf',
    'leujaoam_cleansing', 'imperial_agent_rescue', 'excavation_duty', 'troll_fugitives',
    'seagull_grounded', 'requiem', 'golden_salvage',
}
for index, name in ipairs(missions) do
    local mission = assert(xi.assault.mission[name:upper()])
    local area    = xi.assault.missionToArea[mission]
    for zone, zoneArea in pairs(xi.assault.zoneToArea) do
        if zoneArea == area then
            player.mission = mission
            player.orders = xi.assault.areaData[area].orders
            player.armband = false
            player.event = nil
            trigger(player, nil, zone)
            assert(calls == index and player.event == nil and fallbacks == 2, name)
            player.armband = true
            trigger(player, nil, zone)
            local request = assert(player.requestedInstance)
            assert(request.zoneID == zone and request.name == name)
            local entry = xi.assault.contents[mission].entranceParams.entryEvent
            assert(table.concat(player.event, ',') == table.concat(entry, ','))
            assert(calls == index and fallbacks == 2)
        end
    end
end

player.orders = nil
player.event = nil
trigger(player, nil, xi.zone.ILRUSI_ATOLL)
assert(fallbacks == 3 and player.event == nil)
assert(calls == #missions)
print('Runic Seal cold registration, armband, warm entry and fallback passed for ' .. calls .. ' Assaults')
