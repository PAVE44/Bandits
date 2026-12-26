local maintain, dead
local now = 0
next = nil
Events = {
    OnZombieUpdate = {Add = function() end, Remove = function() end},
    OnZombieDead = {Add = function(fn) dead = fn end, Remove = function() end},
    OnTick = {Add = function(fn) maintain = fn end, Remove = function() end},
    EveryOneMinute = {Add = function(fn) assert(fn == BanditPermanent.Check) end, Remove = function() end},
}
isServer = function() return false end
getTimestampMs = function() return now end
instanceof = function(actor, class) return actor.class == class end
BanditCompatibility = {IsReanimatedForGrappleOnly = function(actor) return actor.reanimated end}
BanditBrain = {Get = function(actor) return actor.brain end}
BanditPermanent = {Check = function() end}
local tieredState, tieredChanges
tieredChanges = 0
getCore = function() return {setOptionTieredZombieUpdates = function(_, enabled)
    tieredState, tieredChanges = enabled, tieredChanges + 1
end} end
local actors = {}
getCell = function() error("Cache maintenance must not scan the world's zombie list") end
local file = assert(io.open("42.22\\media\\lua\\shared\\BanditUtils.lua", "r"))
local source = file:read("*a")
file:close()
local function loadSection(first, last)
    local start = assert(source:find(first, 1, true))
    local finish = assert(source:find(last, start + #first, true))
    assert((loadstring or load)(source:sub(start, finish - 1)))()
end
BanditUtils = {}
loadSection("BanditUtils.EnemyRules =", "function BanditUtils.ModifyWeapon(")
loadSection("function BanditUtils.GetClosestZombieLocation(", "function BanditUtils.GetTarget(")
BanditUtils.GetZombieID = function(actor) return actor.id end
BanditUtils.GetCharacterID = function(actor) return actor.id end
dofile("42.22\\media\\lua\\client\\BanditZombie.lua")
local function actor(id, x, y, brain)
    return {
        id = id, x = x, y = y, z = 0, brain = brain, bandit = brain ~= nil, zombie = brain == nil,
        class = "IsoZombie", alive = true,
        getX = function(self) return self.x end,
        getY = function(self) return self.y end,
        getZ = function(self) return self.z end,
        getDirectionAngle = function() return 90 end,
        getSquare = function() return {getRoom = function() return nil end} end,
        isAlive = function(self) return self.alive end,
        getVariableBoolean = function(self, name)
            return (name == "Bandit" and self.bandit) or (name == "Zombie" and self.zombie)
        end,
    }
end
local function add(id, x, y, brain)
    local result = actor(id, x, y, brain)
    actors[#actors + 1] = result
    BanditZombie.Update(result)
    return result
end
local function reset()
    for id in pairs(BanditZombie.Cache) do BanditZombie.Remove(id) end
    actors = {}
    BanditZombie.SpatialCellSize = 20
    now = now + 1000
end
local function nearby(x, y, bandit, radius)
    local result, count = {}, 0
    for id, light in BanditZombie.IterateNearby(x, y, bandit, radius) do
        assert(not result[id], "Spatial iteration duplicated an actor")
        result[id], count = light, count + 1
    end
    return result, count
end

reset()
local id = 0
for x = -1, 1 do
    for y = -1, 1 do
        id = id + 1
        add(id, x * 20 + 10, y * 20 + 10)
    end
end
add(10, 40, 10)
add(11, -20.01, 10)
add(12, 10, 40)
add(13, 10, -20.01)
local entries, count = nearby(10, 10, false)
assert(count == 9 and entries[1] and entries[9] and not entries[10] and not entries[11],
    "Queries must visit exactly the center cell and eight neighbors")
add(14, 39.999, 39.999)
add(15, -20, -20)
entries, count = nearby(10, 10, false)
assert(count == 11 and entries[14] and entries[15], "Cell boundaries were rounded incorrectly")
assert(select(2, nearby(10, 10, true)) == 0, "Zombie entries leaked into the bandit index")
local seeker = actor(100, 10, 10, {clan = "civilian"})
local closest = BanditUtils.GetClosestZombieLocation(seeker)
assert(closest.id == 5 and closest.dist == 0, "Nearest zombie selection changed")
assert(BanditZombie.CacheLightZ[10] and BanditZombie.CacheLight[10],
    "Spatial search must not remove distant actors from legacy caches")

reset()
local moving = add(20, 19.9, 0, {clan = "raider", hostile = true})
local light = BanditZombie.CacheLightB[20]
local bucket = BanditZombie.SpatialIndex.bandits[0][0]
local bucketEntries = bucket.entries
bucket.entries = setmetatable({}, {
    __index = bucketEntries,
    __newindex = function() error("Same-cell updates must not rewrite spatial entries") end,
})
moving.x, moving.y, moving.z = 19.95, 1, 2
moving.brain.hostile = false
BanditZombie.Update(moving)
bucket.entries = bucketEntries
assert(bucket.count == 1 and light.x == 19.95 and light.y == 1 and light.z == 2
    and nearby(0, 0, true)[20] == light and BanditZombie.CacheLightFriendly[20] == light
    and not BanditZombie.CacheLightHostile[20],
    "Same-cell fast path must retain live coordinates and hostility updates")
BanditZombie.CacheLight[20] = nil
local previousLight = light
BanditZombie.Update(moving)
light = BanditZombie.CacheLightB[20]
assert(bucket.entries[20] == light and light ~= previousLight and bucket.count == 1,
    "Replacing a light record in the same cell must refresh the bucket without changing its count")
moving.x = 20
BanditZombie.Update(moving)
assert(BanditZombie.SpatialIndex.bandits[1][0].entries[20] == light
    and not BanditZombie.SpatialIndex.bandits[0], "Movement must remove the old, empty cell")
moving.x = 40
BanditZombie.Update(moving)
assert(not nearby(0, 0, true)[20] and nearby(40, 0, true)[20],
    "A moving actor remained searchable in its old neighborhood")
moving.bandit, moving.zombie = false, true
BanditZombie.Update(moving)
assert(not nearby(40, 0, true)[20] and nearby(40, 0, false)[20]
    and not BanditZombie.CacheLightB[20] and BanditZombie.CacheLightZ[20],
    "Reclassification must migrate both spatial and legacy membership")
moving.zombie = false
BanditZombie.Update(moving)
assert(not nearby(40, 0, false)[20], "Unclassified actors must leave the spatial index")
moving.bandit = true
BanditZombie.Update(moving)
dead(moving)
assert(not nearby(40, 0, true)[20] and not BanditZombie.Cache[20], "Death must remove spatial membership")
BanditZombie.Update(moving)
moving.alive = false
BanditZombie.Update(moving)
assert(not nearby(40, 0, true)[20], "Dead update must remove spatial membership")
moving.alive, moving.reanimated = true, false
BanditZombie.Update(moving)
moving.reanimated = true
BanditZombie.Update(moving)
assert(not nearby(40, 0, true)[20], "Reanimated actors must leave the index")

reset()
local first = add(21, 1, 1)
local second = add(22, 2, 2)
for i = 1, 10 do BanditZombie.Update(first) end
dead(first)
assert(nearby(0, 0, false)[22] and select(2, nearby(0, 0, false)) == 1,
    "Removing one actor must retain its neighbor after repeated same-cell updates")
dead(second)
assert(not BanditZombie.SpatialIndex.zombies[0], "Removing the final actor must release the empty column")

reset()
local original = add(30, 0, 0, {clan = "raider", hostile = true})
local replacement = actor(30, 80, 80)
BanditZombie.Update(replacement)
assert(not nearby(0, 0, true)[30] and nearby(80, 80, false)[30],
    "Reused IDs must not retain their previous cell or classification")
actors = {replacement}
assert(nearby(80, 80, false)[30] == BanditZombie.CacheLightZ[30], "Updates must maintain spatial membership")
dofile("42.22\\media\\lua\\client\\BanditZombie.lua")
assert(nearby(80, 80, false)[30], "Module reload must rebuild the index from legacy caches")
actors = {}
replacement.getSquare = function() return nil end
now = now + 1000
maintain()
assert(select(2, nearby(80, 80, false)) == 0, "Maintenance must drop unloaded actors")

reset()
add(40, 25, 0)
assert(BanditUtils.GetClosestZombieLocation(actor(100, 0, 0)).id == 40)
BanditZombie.SpatialCellSize = 10
assert(not BanditUtils.GetClosestZombieLocation(actor(100, 0, 0)).id,
    "Changing the cell size must rebuild the index before querying")
assert(nearby(25, 0, false)[40], "Resizing must not lose cached actors")

reset()
BanditZombie.SpatialCellSize = 10
add(41, 29.8, 9.9)
add(42, -19.8, 0.1)
add(43, 50, 50)
assert(not nearby(9.9, 9.9, false)[41] and nearby(9.9, 9.9, false, 20)[41],
    "Radius queries must cover actors beyond adjacent cells when the cell size is smaller")
assert(nearby(0.1, 0.1, false, 20)[42] and not nearby(0.1, 0.1, false, 20)[43],
    "Radius queries must support negative cells and exclude distant cells")
assert(not nearby(9.9, 9.9, false, 0.6)[41], "Crowding queries must not visit distant cells")

reset()
seeker = add(100, 0, 0, {clan = "civilian"})
local friendly = add(101, 1, 0, {clan = "civilian"})
local enemy = add(102, 5, 0, {clan = "raider", hostile = true})
local otherFloor = add(103, 0.5, 0, {clan = "raider", hostile = true})
otherFloor.z = 2
BanditZombie.Update(otherFloor)
closest = BanditUtils.GetClosestBanditLocation(seeker)
assert(closest.id == 103 and closest.d == 90, "Closest-bandit results must retain direction and exclude self")
closest = BanditUtils.GetClosestBanditLocation(seeker, {levelDiff = 0})
assert(closest.id == 101 and closest.dist == 1, "Closest-bandit floor filtering changed")
closest = BanditUtils.GetClosestEnemyBanditLocation(seeker, {levelDiff = 0})
assert(closest.id == 102 and closest.dist == 5, "NPC enemy/floor filtering changed")
local outlaw = add(104, 3, 0, {clan = "civilian", outlaw = true})
BanditUtils.AddEnemyRule(function(a, b)
    return (a.police and b.outlaw) or (b.police and a.outlaw)
end, function(brain) return brain.police or brain.outlaw end)
seeker.brain.police = true
assert(BanditUtils.GetClosestEnemyBanditLocation(seeker, {levelDiff = 0}).id == 104,
    "Spatial search must preserve custom enemy rules")
local playerOnly = add(105, 2, 0, {clan = "civilian", hostileP = true})
local player = actor(200, 0, 0)
player.class = "IsoPlayer"
assert(BanditUtils.GetClosestEnemyBanditLocation(player, {levelDiff = 0}).id == 105,
    "Player searches must retain hostileP eligibility")

local originalAreEnemies = BanditUtils.AreEnemies
local checks = 0
BanditUtils.AreEnemies = function(a, b)
    checks = checks + 1
    return originalAreEnemies(a, b)
end
for i = 1, 1000 do add(1000 + i, 100 + i, 100, {clan = "raider", hostile = true}) end
local noScan = {__pairs = function() error("Target helpers must not scan legacy caches") end}
setmetatable(BanditZombie.CacheLightB, noScan)
setmetatable(BanditZombie.CacheLightZ, noScan)
assert(BanditUtils.GetClosestBanditLocation(seeker, {levelDiff = 0}).id == 101)
assert(BanditUtils.GetClosestEnemyBanditLocation(seeker, {levelDiff = 0}).id == 104)
assert(checks == 5, "Enemy checks must skip the out-of-floor candidate and all distant cells")
checks = 0
assert(BanditUtils.GetClosestEnemyBanditLocation(seeker).id == 103 and checks == 6,
    "Omitting the floor limit must retain all six local candidates")
local missing = BanditUtils.GetClosestZombieLocation(seeker)
assert(missing.dist == math.huge and missing.x == false and missing.y == false
    and missing.z == false and missing.id == false, "Empty-result shape changed")
setmetatable(BanditZombie.CacheLightB, nil)
setmetatable(BanditZombie.CacheLightZ, nil)

reset()
local squareChecks = 0
for i = 1, 60 do
    local stale = add(i, 0, 0)
    stale.getSquare = function() squareChecks = squareChecks + 1; return nil end
end
local flatCache, spatialIndex = BanditZombie.Cache, BanditZombie.SpatialIndex
maintain()
assert(squareChecks == 25 and BanditZombie.GetAllCnt() == 35 and BanditZombie.CacheLightZCnt == 35,
    "Maintenance must inspect no more than 25 actors per tick")
maintain()
assert(squareChecks == 50 and BanditZombie.GetAllCnt() == 10, "Cleanup must continue on the next tick")
maintain()
assert(squareChecks == 60 and BanditZombie.GetAllCnt() == 0 and BanditZombie.CacheLightZCnt == 0,
    "Cleanup must finish without skipping actors swapped during removal")
assert(BanditZombie.Cache == flatCache and BanditZombie.SpatialIndex == spatialIndex,
    "Maintenance must not rebuild cache tables")

reset()
local pooled = add(1, 0, 0)
pooled.id, pooled.x = 2, 80
BanditZombie.Update(pooled)
assert(BanditZombie.CacheLightZCnt == 2)
maintain()
assert(not BanditZombie.Cache[1] and BanditZombie.Cache[2] == pooled
    and BanditZombie.GetAllCnt() == 1 and BanditZombie.CacheLightZCnt == 1,
    "Cleanup must drop pooled actors' stale IDs without removing their new identity")
pooled.bandit, pooled.zombie, pooled.brain = true, false, {clan = "civilian"}
BanditZombie.Update(pooled)
assert(BanditZombie.CacheLightBCnt == 1 and BanditZombie.CacheLightZCnt == 0,
    "Reclassification must update population counts immediately")
BanditZombie.Remove(2)
BanditZombie.Remove(2)
assert(BanditZombie.GetAllCnt() == 0 and BanditZombie.CacheLightBCnt == 0
    and not nearby(80, 0, true)[2], "Explicit removal must clear all caches exactly once")

reset()
for i = 1, 49 do add(i, 0, 0, {clan = "civilian"}) end
maintain()
assert(tieredState == false, "Tiered updates must remain disabled below the existing population threshold")
add(50, 0, 0, {clan = "civilian"})
maintain()
assert(tieredState == true, "Incremental counts must enable tiered updates at 50 bandits")
local changes = tieredChanges
for i = 1, 10 do maintain() end
assert(tieredChanges == changes, "Maintenance must not repeat unchanged tiered-update settings")
BanditZombie.Remove(50)
maintain()
assert(tieredState == false, "Incremental removal must disable tiered updates below the threshold")

file = assert(io.open("42.22\\media\\lua\\client\\BanditUpdate.lua", "r"))
local updateSource = file:read("*a")
file:close()
local start = assert(updateSource:find("local biteTab = {}", 1, true))
local finish = assert(updateSource:find("local function ProcessTask(", start, true))
Bandit = {
    HasTaskType = function(bandit, action)
        for _, task in pairs(bandit.brain.tasks) do
            if task.action == action then return true end
        end
        return false
    end,
    ClearTasks = function(bandit) bandit.brain.tasks = {} end,
    AddTask = function(bandit, task) table.insert(bandit.brain.tasks, task) end,
    Say = function() end,
}
BanditUtils.DistTo = function(x, y, ox, oy) return math.sqrt((x - ox)^2 + (y - oy)^2) end
getSpecificPlayer = function()
    return {getX = function() return 1000 end, getY = function() return 1000 end, getZ = function() return 0 end}
end
local setup = [[
local iterPairs = pairs
local mathAbs = math.abs
local distTo = BanditUtils.DistTo
local specificPlayer = getSpecificPlayer
local getCharacterID = BanditUtils.GetCharacterID
local isInstanceOf = instanceof
local banditHasTaskType = Bandit.HasTaskType
local banditClearTasks = Bandit.ClearTasks
local banditAddTask = Bandit.AddTask
local banditSay = Bandit.Say
]]
local updateZombies = assert(loadstring(setup .. updateSource:sub(start, finish - 1) .. "\nreturn UpdateZombies"))()
local function respondingZombie(id, x, y)
    local zombie = add(id, x, y)
    zombie.data = {}
    zombie.getModData = function(self) return self.data end
    zombie.getTarget = function(self) return self.target end
    zombie.setVariable = function() end
    zombie.getActionStateName = function() return "walktoward" end
    zombie.isProne = function() return false end
    zombie.isUseless = function() return false end
    zombie.getPrimaryHandItem = function() end
    zombie.getSecondaryHandItem = function() end
    zombie.setNoTeeth = function() end
    zombie.CanSee = function() return true end
    zombie.pathToCharacter = function(self, target) self.pathTarget = target end
    zombie.spotted = function() end
    zombie.addAggro = function() end
    zombie.setTarget = function(self, target) self.target = target end
    zombie.setAttackedBy = function() end
    zombie.getBumpType = function(self) return self.bump end
    zombie.setBumpType = function(self, bump) self.bump = bump end
    zombie.isFacingObject = function() return true end
    zombie.getSquare = function() return {isSomethingTo = function() return false end} end
    return zombie
end
local function withoutFlatScans(zombie)
    setmetatable(BanditZombie.CacheLightB, noScan)
    setmetatable(BanditZombie.CacheLightZ, noScan)
    updateZombies(zombie, zombie.data)
    setmetatable(BanditZombie.CacheLightB, nil)
    setmetatable(BanditZombie.CacheLightZ, nil)
end
for _, cellSize in ipairs({20, 10}) do
    for _, position in ipairs({{9.9, 29.8}, {0.1, -19.8}, {0, 20}}) do
        reset()
        BanditZombie.SpatialCellSize = cellSize
        local zombie = respondingZombie(200, position[1], 0)
        local target = add(201, position[2], 0, {clan = "civilian", tasks = {}})
        local upstairs = add(202, position[1] + 0.5, 0, {clan = "civilian", tasks = {}})
        upstairs.z = 2
        BanditZombie.Update(upstairs)
        add(203, 100, 100, {clan = "civilian", tasks = {}})
        withoutFlatScans(zombie)
        if position[2] == 20 then
            assert(not zombie.pathTarget, "Zombie response must retain its strict less-than-20 range")
        else
            assert(zombie.pathTarget == target, "Spatial zombie response must retain range and floor filtering")
        end
    end
end
reset()
local zombie = respondingZombie(210, 19.8, 20)
local target = add(211, 20, 20, {clan = "civilian", tasks = {}})
target.getActionStateName = function() return "idle" end
target.setZombiesDontAttack = function() end
target.isProne = function() return false end
target.isCrawling = function() return false end
add(212, 20.1, 20)
add(213, 20.6, 20)
add(214, 100, 100)
withoutFlatScans(zombie)
assert(zombie.bump == "Bite" and #target.brain.tasks == 0,
    "Two zombies inside 0.6 must retain biting; actors outside that radius must not count")
zombie.bump, zombie.data.zid = nil, nil
add(215, 19.9, 20)
withoutFlatScans(zombie)
assert(target.brain.tasks[1].action == "Die", "Three nearby zombies must retain the existing dragdown threshold")
print("Spatial targeting regressions passed")
