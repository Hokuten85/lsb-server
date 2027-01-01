-- Evidence: docs/retail-evidence/assault.md#wamoura-farm-raid
-- Run with Lua 5.1 from the repository root. No game or database is needed.
local now = 100
local children = { 17035364, 17035366, 17035375, 17035379 }
local parents = {}

for _, child in ipairs(children) do
    parents[child - 1] = true
end

xi = { mobSkill = { ECLOSION = 1970 }, zone = { LEBROS_CAVERN = 63 } }
zones = { [63] = { mob = { WAMOURA_OFFSET = children } } }
package.loaded['scripts/mixins/families/wamouracampa'] = {}
GetSystemTime = function()
    return now
end

math.randomInt = function(low, high)
    assert(low == 600 and high == 1200)
    return low
end

local script = dofile('scripts/zones/Lebros_Cavern/mobs/Ranch_Wamouracampa.lua')
local function newMob(id, instanceName)
    local vars = {}
    local instance = { getName = function() return instanceName end }
    local mob = { uses = 0 }

    function mob:getInstance()
        if instanceName then
            return instance
        end
    end

    function mob:getID() return id end
    function mob:getZoneID() return xi.zone.LEBROS_CAVERN end
    function mob:setLocalVar(key, value) vars[key] = value end
    function mob:getLocalVar(key) return vars[key] or 0 end
    function mob:useMobAbility(skill, target)
        assert(skill == xi.mobSkill.ECLOSION and target == self)
        self.uses = self.uses + 1
        script.onMobWeaponSkill(self, self, { getID = function() return skill end })
    end

    script.onMobSpawn(mob)
    return mob
end

local raid = 'wamoura_farm_raid'
local copies = {}
for id = 17035359, 17035378 do
    if not parents[id - 1] then
        local mob = newMob(id, raid)
        assert(mob:getLocalVar('eclosionTime') == (parents[id] and now + 600 or 0), 'unexpected spawn timer for ' .. id)
        table.insert(copies, mob)
    end
end

assert(#copies == 17)
local other = newMob(17035363, raid)
assert(newMob(17035363, 'other'):getLocalVar('eclosionTime') == 0)
assert(newMob(17035363, nil):getLocalVar('eclosionTime') == 0)
now = 699
script.onMobDisengage(other)
for _, mob in ipairs(copies) do
    script.onMobRoam(mob)
    assert(mob.uses == 0)
end

now = 700
for _, mob in ipairs(copies) do
    script.onMobRoam(mob)
    script.onMobDisengage(mob)
    script.onMobRoam(mob)
    assert(mob.uses == (parents[mob:getID()] and 1 or 0))
    assert(mob:getLocalVar('eclosionTime') == 0)
end

script.onMobRoam(other)
assert(other.uses == 0 and other:getLocalVar('eclosionTime') == 1299)
now = 1299
script.onMobRoam(other)
assert(other.uses == 1)
print('Wamoura Farm Raid timer and instance isolation passed')
