-- Run from the mod root with a standalone Lua 5.1 interpreter.
local file = assert(io.open("42.22\\media\\lua\\client\\BanditUpdate.lua", "r"))
local source = file:read("*a")
file:close()
local helpersStart = assert(source:find("%-%- Cache weapon ranges"))
local helpersEnd = assert(source:find("local function IsWindowClose", helpersStart, true))
local combatStart = assert(source:find("local function CountNearbyFriendlies", helpersEnd, true))
local combatEnd = assert(source:find("%-%- manages multiplayer social distance hack", combatStart))
local aliasStart = assert(source:find("local areEnemies = BanditUtils.AreEnemies", 1, true))
local aliasEnd = assert(source:find("local sum1", aliasStart, true))
local chunk = source:sub(helpersStart, helpersEnd - 1) .. "\n"
    .. source:sub(combatStart, combatEnd - 1) .. "\nreturn ManageCombat"
local aliases = {}
for declaration, name in source:sub(aliasStart, aliasEnd - 1):gmatch("(local ([%w_]+) = [^\r\n]+)") do
    if chunk:find("%f[%w_]" .. name .. "%f[^%w_]") then
        aliases[#aliases + 1] = declaration
    end
end
chunk = table.concat(aliases, "\n") .. "\n" .. chunk

local now, warnings, items = 0, 0, {}
local scans, repulsionChecks = {}, nil
local resupplyChecks = 0
local hostilityChecks = 0
getTimestampMs = function() return now end
IsShotClear = function() return true end
print = function(message)
    if message:find("Cannot determine", 1, true) then warnings = warnings + 1 end
end
instanceof = function(object, class) return object.class == class end
BanditCompatibility = {
    InstanceItem = function(name) return items[name] end,
    GetMaxRange = function(item) return item.range end,
    GetGameVersion = function() return 42 end,
}
BanditUtils = {
    ModifyWeapon = function(item) return item end,
    AreEnemies = function(brain1, brain2)
        hostilityChecks = hostilityChecks + 1
        if repulsionChecks and scans.threat == 2 then
            repulsionChecks[#repulsionChecks + 1] = brain1 or false
        end
        return not brain1 or not brain2
            or (brain1.clan ~= brain2.clan and (brain1.hostile or brain2.hostile))
            or (brain1.loyal and brain2.hostileP)
            or (brain2.loyal and brain1.hostileP)
    end,
    GetCharacterID = function(character) return character.id end,
    GetGameMode = function() return "Singleplayer" end,
    GetMoveTask = function(_, x, y, z, anim)
        return {action = "Move", x = x, y = y, z = z, anim = anim}
    end,
}
BanditBrain = {
    Get = function(bandit) return bandit.brain end,
    IsOutOfAmmo = function(brain) return brain.outOfAmmo end,
    NeedResupplySlot = function() resupplyChecks = resupplyChecks + 1; return false end,
    IsBareHands = function() resupplyChecks = resupplyChecks + 1; return false end,
    HasActionTask = function(brain) return brain.busyAction or false end,
    HasTaskType = function(brain) return brain.busyAction or false end,
    HasTaskTypes = function(brain) return brain.busyAction or false end,
    HasMoveTask = function() return false end,
}
Bandit = {
    IsSleeping = function() return false end,
    ClearTasks = function() end,
    IsAim = function() return true end,
    Say = function() end,
}
BanditPrograms = {Weapon = {
    Shoot = function(_, enemy, slot) return {{action = "Shoot", eid = enemy.id, slot = slot}} end,
}}
local square = {
    isOutside = function() return true end,
    isSomethingTo = function() return false end,
    getLightLevel = function() return 1 end,
}
local function character(id, x, class)
    return {
        id = id, x = x, class = class,
        getX = function(self) return self.x end,
        getY = function() return 0 end,
        getZ = function() return 0 end,
        getSquare = function() return square end,
        isAlive = function() return true end,
        getHealth = function() return 1 end,
        isProne = function() return false end,
        getActionStateName = function() return "idle" end,
        getVehicle = function() return nil end,
        isBehind = function() return false end,
        isRunning = function() return false end,
        isSprinting = function() return false end,
        isSneaking = function() return false end,
        getDirectionAngle = function() return 0 end,
    }
end
local far = character(1, 5, "IsoZombie")
local close = character(2, 0.5, "IsoZombie")
local player = character(3, 5, "IsoPlayer")
BanditPlayer = {
    GetPlayers = function()
        return {size = function() return 1 end, get = function() return player end}
    end,
    IsGhost = function(actor) return actor.ghost or false end,
    GetPlayerById = function(id) return player.id == id and player or nil end,
}
local enemyOrder = {far, close}
local threatOrder, friendlyOrder
local nearbyList, nearbyOrder
local spatialIndex, cellSize = nil, 20
BanditZombie = {
    Cache = {[1] = far, [2] = close},
    CacheLight = {},
    CacheLightThreat = {},
    CacheLightFriendly = {},
}
local originalPairs = pairs
pairs = function(values)
    local order
    if values == BanditZombie.CacheLight then
        scans.full = (scans.full or 0) + 1
        order = enemyOrder
    elseif values == BanditZombie.CacheLightThreat then
        scans.threat = (scans.threat or 0) + 1
        order = threatOrder or enemyOrder
    elseif values == BanditZombie.CacheLightFriendly then
        error("Friendly counting must not iterate the global friendly cache")
    end

    if order then
        local i = 0
        return function()
            i = i + 1
            local enemy = order[i]
            if enemy then
                return enemy.id, {x = enemy.x, y = 0, brain = enemy.brain}
            end
        end
    end
    return originalPairs(values)
end
BanditZombie.IterateNearby = function()
    error("Combat must traverse spatial buckets without closure-based iterators")
end
BanditZombie.GetSpatialIndex = function()
    local kind = nearbyList == BanditZombie.CacheLightThreat and "threat" or "full"
    scans[kind] = (scans[kind] or 0) + 1
    return spatialIndex, cellSize
end
local bandit = {
    getX = function() return 0 end,
    getY = function() return 0 end,
    getZ = function() return 0 end,
    getSquare = function() return square end,
    getHealth = function() return 1 end,
    isCrawling = function() return false end,
    CanSee = function() return true end,
    isFacingObject = function() return true end,
    isPrimaryEquipped = function(self, name) return self.equipped == name end,
}
local function weapon(name, bullets)
    return {name = name, bulletsLeft = bullets, type = "mag", magCount = 0,
        ammoCount = 0, ammoSize = 10, racked = true}
end
local function setup(melee, primary, secondary, outOfAmmo, hostile, equipped)
    bandit.brain = {weapons = {melee = melee, primary = primary, secondary = secondary},
        outOfAmmo = outOfAmmo, hostile = hostile, accuracyBoost = 0}
    bandit.equipped = equipped
end
local manageCombatWithBrain, getMeleeRangeCached, getRangedRangeCached = assert(loadstring(
    chunk:gsub("return ManageCombat$", "return ManageCombat, GetMeleeRangeCached, GetRangedRangeCached")))()
local function manageCombat(bandit)
    local brain = bandit.brain
    brain.combatTargetId, brain.combatTargetKind = nil, nil
    nearbyList = not brain.hostile and not brain.hostileP and not brain.loyal
        and BanditZombie.CacheLightThreat or BanditZombie.CacheLight
    nearbyOrder = nearbyList == BanditZombie.CacheLightThreat and (threatOrder or enemyOrder) or enemyOrder
    for id in originalPairs(nearbyList) do nearbyList[id] = nil end
    spatialIndex = {zombies = {}, bandits = {}}
    for _, enemy in ipairs(nearbyOrder) do
        local light = {x = enemy.x, y = 0, brain = enemy.brain}
        nearbyList[enemy.id] = light
        local grid = enemy.brain and spatialIndex.bandits or spatialIndex.zombies
        local x = math.floor(enemy.x / cellSize)
        if not grid[x] then grid[x] = {[0] = {entries = {}}} end
        grid[x][0].entries[enemy.id] = light
    end
    local friendlyLights = {}
    for _, friendly in ipairs(friendlyOrder or {}) do
        local light = {x = friendly.x, y = 0, brain = friendly.brain}
        friendlyLights[friendly.id] = light
        local grid = friendly.brain and spatialIndex.bandits or spatialIndex.zombies
        local x = math.floor(friendly.x / cellSize)
        if not grid[x] then grid[x] = {[0] = {entries = {}}} end
        grid[x][0].entries[friendly.id] = light
    end
    BanditZombie.CacheLightFriendly = setmetatable({}, {__index = function(_, id)
        scans.friendly = 1
        if friendlyLights[id] then
            scans.friendlyItems = (scans.friendlyItems or 0) + 1
        end
        return friendlyLights[id]
    end})
    return manageCombatWithBrain(bandit, {brain = bandit.brain}, true)
end
local function expectAction(action)
    local tasks = manageCombat(bandit)
    assert(#tasks == 1 and tasks[1].action == action, "Expected " .. action)
end

setup(nil, weapon("Missing.Primary", 1), weapon(nil, 0), false, false, nil)
bandit.brain.sleeping = true
assert(#manageCombat(bandit) == 0, "Sleeping bandits must not enter combat")
bandit.brain.sleeping = false
assert(getRangedRangeCached("Missing.Primary", bandit.brain) == nil)
expectAction("Push")
assert(warnings == 1, "Missing primary weapon was not reported")
enemyOrder = {close, far}
expectAction("Push")
enemyOrder = {far, close}
expectAction("Push")
assert(warnings == 1, "Invalid weapon warning was not throttled")

setup(nil, weapon(nil, 0), weapon("Missing.Secondary", 1), false, false, nil)
assert(getRangedRangeCached("Missing.Secondary", bandit.brain) == nil)
expectAction("Push")
assert(warnings == 2, "Missing secondary weapon was not reported")

far.x = 1.1
setup("Missing.Melee", weapon(nil, 0), weapon(nil, 0), true, false, "Missing.Melee")
assert(getMeleeRangeCached("Missing.Melee") == nil)
expectAction("Push")
assert(warnings == 3, "Missing melee weapon was not reported")

far.x = 5
setup("Missing.PlayerMelee", weapon(nil, 0), weapon(nil, 0), true, true, nil)
assert(getMeleeRangeCached("Missing.PlayerMelee") == nil)
expectAction("Push")
assert(warnings == 4, "Missing player-combat melee weapon was not reported")
player.x = 0.5
enemyOrder = {}
expectAction("Push")
player.x = 5
enemyOrder = {far, close}

items["Bad.Item"] = {class = "InventoryItem"}
setup(nil, weapon("Bad.Item", 1), weapon(nil, 0), false, false, nil)
assert(getRangedRangeCached("Bad.Item", bandit.brain) == nil)
expectAction("Push")
assert(warnings == 5, "Non-weapon item was not reported")

items["Bad.Range"] = {class = "HandWeapon", getMaxRange = function() return nil end}
setup(nil, weapon("Bad.Range", 1), weapon(nil, 0), false, false, nil)
assert(getRangedRangeCached("Bad.Range", bandit.brain) == nil)
expectAction("Push")
assert(warnings == 6, "Invalid weapon range was not reported")

items["Bad.Computed"] = {class = "HandWeapon", range = -1, getMaxRange = function() return 10 end}
setup(nil, weapon("Bad.Computed", 1), weapon(nil, 0), false, false, nil)
assert(getRangedRangeCached("Bad.Computed", bandit.brain) == nil)
expectAction("Push")
assert(warnings == 7, "Invalid computed range was not reported")

far.x = 1.1
items["Bad.Melee"] = {class = "HandWeapon", getMaxRange = function() return -1 end}
setup("Bad.Melee", weapon(nil, 0), weapon(nil, 0), true, false, "Bad.Melee")
assert(getMeleeRangeCached("Bad.Melee") == nil)
expectAction("Push")
assert(warnings == 8, "Invalid melee range was not reported")
far.x = 5

items["Missing.Primary"] = {class = "HandWeapon", range = 10, getMaxRange = function() return 10 end}
enemyOrder = {far}
setup(nil, weapon("Missing.Primary", 1), weapon(nil, 0), false, false, "Missing.Primary")
bandit.brain.accuracyBoost = 3
expectAction("Shoot")
bandit.brain.accuracyBoost = 0
assert(#manageCombat(bandit) == 0, "Invalid range retry was not delayed")
now = 10001
expectAction("Shoot")

local distant = character(4, 20, "IsoZombie")
BanditZombie.Cache[4] = distant
enemyOrder = {close, distant}
local seen = 0
bandit.CanSee = function()
    seen = seen + 1
    return true
end
setup(nil, weapon(nil, 0), weapon(nil, 0), true, false, nil)
expectAction("Push")
assert(seen == 1, "Distant non-target should not require visibility checks")

local threat1 = character(5, 3, "IsoZombie")
local threat2 = character(6, 4, "IsoZombie")
BanditZombie.Cache[5], BanditZombie.Cache[6] = threat1, threat2
enemyOrder = {threat1, threat2}
setup(nil, weapon(nil, 0), weapon(nil, 0), true, false, "other")
expectAction("Move")

local ally1 = character(7, 0.1, "IsoZombie")
local ally2 = character(8, 0.2, "IsoZombie")
ally1.brain, ally2.brain = {hostile = false}, {hostile = false}
BanditZombie.Cache[7], BanditZombie.Cache[8] = ally1, ally2
threatOrder, friendlyOrder = {threat1, threat2}, {ally1, ally2}
scans = {}
setup(nil, weapon(nil, 0), weapon(nil, 0), true, false, "other")
assert(#manageCombat(bandit) == 0, "Nearby allies should prevent unnecessary escape")
assert(scans.threat == 1 and scans.friendly == 1 and not scans.full, "Friendly fast path not used")

threatOrder, friendlyOrder = {}, {ally1, ally2}
scans = {}
assert(#manageCombat(bandit) == 0)
assert(scans.threat == 1 and not scans.friendly and not scans.full, "Unneeded friendly scan was not skipped")

threat1.x, threat2.x = 1.1, 2
items["Valid.Melee"] = {class = "HandWeapon", getMaxRange = function() return 1.5 end}
setup("Valid.Melee", weapon(nil, 0), weapon(nil, 0), true, false, "Valid.Melee")
threatOrder, friendlyOrder = {threat1, threat2}, {ally1, ally2}
local tasks = manageCombat(bandit)
assert(#tasks == 1 and tasks[1].action == "Smack" and not tasks[1].shm,
    "Close friendly counts must affect melee movement")
friendlyOrder = {}
tasks = manageCombat(bandit)
assert(#tasks == 1 and tasks[1].action == "Smack" and tasks[1].shm,
    "Melee movement should respond when allies are absent")

local exceptional = character(9, 0.5, "IsoZombie")
exceptional.brain = {hostile = false, hostileP = true}
BanditZombie.Cache[9] = exceptional
enemyOrder, threatOrder, friendlyOrder = {exceptional}, {}, {exceptional}
setup(nil, weapon(nil, 0), weapon(nil, 0), true, false, "other")
bandit.brain.loyal = true
scans = {}
expectAction("Push")
assert(scans.full == 1 and not scans.threat, "Loyal bandits must use the full cache")

exceptional.brain = {hostile = false, loyal = true}
bandit.brain.loyal, bandit.brain.hostileP = false, true
scans = {}
expectAction("Push")
assert(scans.full == 1 and not scans.threat, "Player-hostile bandits must use the full cache")

threat1.x, threat2.x = 3, 4
local tooClose = character(10, 0.05, "IsoZombie")
local boundary = character(11, 10, "IsoZombie")
local farAway = character(12, 20, "IsoZombie")
local neutral = character(13, 6, "IsoZombie")
neutral.brain = {hostile = false}
threatOrder, friendlyOrder = {threat1, threat2, tooClose, boundary, farAway, neutral}, {}
setup(nil, weapon(nil, 0), weapon(nil, 0), true, false, "other")
scans = {}
repulsionChecks = {}
tasks = manageCombat(bandit)
assert(#tasks == 1 and tasks[1].action == "Move" and tasks[1].time == 200,
    "Escape must count only nearby enemies")
assert(math.abs(bandit.brain.escapeX + 1 / math.sqrt(1.0625)) < 0.000001
    and math.abs(bandit.brain.escapeY + 0.25 / math.sqrt(1.0625)) < 0.000001,
    "Escape direction must preserve distance-weighted repulsion")
assert(#repulsionChecks == 3 and repulsionChecks[3] == neutral.brain,
    "Escape should check hostility only for candidates within its distance limits")
repulsionChecks = nil
assert(tasks[1].anim == "Run" and tasks[1].backwards == false
    and math.abs(tasks[1].x - bandit.brain.escapeX * 9) < 0.000001
    and math.abs(tasks[1].y - bandit.brain.escapeY * 9) < 0.000001,
    "Escape task must preserve its destination and movement flags")
bandit.brain.escapeX, bandit.brain.escapeY = 0, 1
scans = {}
tasks = manageCombat(bandit)
local smoothX = -0.7 / math.sqrt(1.0625)
local smoothY = -0.7 * 0.25 / math.sqrt(1.0625) + 0.3
local smoothMag = math.sqrt(smoothX * smoothX + smoothY * smoothY)
assert(math.abs(bandit.brain.escapeX - smoothX / smoothMag) < 0.000001
    and math.abs(bandit.brain.escapeY - smoothY / smoothMag) < 0.000001
    and tasks[1].time == 200,
    "Extracted escape helper must preserve previous-direction smoothing")
local originalAreEnemies = BanditUtils.AreEnemies
BanditUtils.AreEnemies = function() error("Combat must use the localized function") end
assert(#manageCombat(bandit) == 1, "Combat must retain the function captured at load time")
BanditUtils.AreEnemies = originalAreEnemies

resupplyChecks = 0
threatOrder, friendlyOrder = {threat1, threat2}, {ally1, ally2}
scans = {}
setup(nil, weapon(nil, 0), weapon(nil, 0), true, false, "other")
assert(#manageCombat(bandit) == 0, "One nearby ally should prevent escape from two enemies")
assert(scans.friendlyItems == 1, "Escape should stop counting once it cannot be selected")
assert(resupplyChecks == 0, "Disabled resupply must not evaluate weapon needs")

local friendlyThreat = character(14, 0.5, "IsoZombie")
friendlyThreat.brain = {hostile = false}
threatOrder, friendlyOrder = {threat1, threat2, friendlyThreat}, {ally1, ally2}
scans = {}
assert(#manageCombat(bandit) == 0)
assert(not scans.friendly, "Existing friendly counts should be checked before starting a scan")

local threat3 = character(15, 5, "IsoZombie")
BanditZombie.Cache[15] = threat3
threatOrder, friendlyOrder = {threat1, threat2, threat3}, {ally1}
scans = {}
expectAction("Move")
assert(scans.friendlyItems == 1, "An insufficient friendly count must not suppress escape")
friendlyOrder = {ally1, ally2, friendlyThreat}
scans = {}
assert(#manageCombat(bandit) == 0)
assert(scans.friendlyItems == 2, "Three enemies require two friendlies to prevent escape")

threat1.x, threat2.x = 1.1, 2
setup("Valid.Melee", weapon(nil, 0), weapon(nil, 0), true, false, "Valid.Melee")
threatOrder, friendlyOrder = {threat1, threat2}, {ally1, ally2, friendlyThreat}
scans = {}
tasks = manageCombat(bandit)
assert(#tasks == 1 and tasks[1].action == "Smack" and not tasks[1].shm)
assert(scans.friendlyItems == 2, "Melee should stop once close friendlies prevent moving attacks")

local distantAlly = character(16, 3.5, "IsoZombie")
distantAlly.brain = {hostile = false}
friendlyOrder = {distantAlly, ally1}
scans = {}
tasks = manageCombat(bandit)
assert(#tasks == 1 and tasks[1].action == "Smack" and tasks[1].shm,
    "Friendlies outside the close radius must not prevent moving attacks")
assert(scans.friendlyItems == 2, "Melee must continue until enough close friendlies are found")

threatOrder, friendlyOrder = {threat1}, {ally1, ally2}
threat1.isProne = function() return true end
scans = {}
tasks = manageCombat(bandit)
assert(#tasks == 1 and tasks[1].action == "Smack" and not tasks[1].shm)
assert(not scans.friendly, "Melee needs no friendly scan when no close enemies were counted")
threat1.isProne = function() return false end

local squareChecks, zChecks = 0, 0
local squareGetter, zGetter = far.getSquare, far.getZ
far.getSquare = function() squareChecks = squareChecks + 1; return square end
far.getZ = function() zChecks = zChecks + 1; return 0 end
far.x = 5
threatOrder, friendlyOrder = {far}, {}
setup(nil, weapon(nil, 0), weapon(nil, 0), true, false, "other")
assert(#manageCombat(bandit) == 0)
assert(squareChecks == 1 and zChecks == 0, "Distant enemies should reuse their square and skip the close-range Z check")
far.x, squareChecks, zChecks = 0.5, 0, 0
expectAction("Push")
assert(squareChecks == 1 and zChecks == 2, "Close enemies must still be checked for height before pushing")
far.getSquare, far.getZ = squareGetter, zGetter

local playerSquareChecks = 0
local playerSquareGetter = player.getSquare
player.getSquare = function() playerSquareChecks = playerSquareChecks + 1; return square end
player.x = 5
enemyOrder = {}
setup(nil, weapon(nil, 0), weapon(nil, 0), true, true, "other")
assert(#manageCombat(bandit) == 0)
assert(playerSquareChecks == 1, "Player spotting should reuse the candidate square")
player.getSquare = playerSquareGetter

local edge = character(20, 39.9, "IsoZombie")
local outside = character(21, 40, "IsoZombie")
local remote = character(22, 100, "IsoZombie")
BanditZombie.Cache[20], BanditZombie.Cache[21], BanditZombie.Cache[22] = edge, outside, remote
threatOrder, friendlyOrder = {remote, outside, edge}, {}
items["Long.Rifle"] = {class = "HandWeapon", range = 100, getMaxRange = function() return 100 end}
setup(nil, weapon("Long.Rifle", 1), weapon(nil, 0), false, false, "Long.Rifle")
seen, scans = 0, {}
expectAction("Shoot")
assert(seen == 1 and scans.threat == 1,
    "Spatial acquisition must retain targets just inside 40 tiles and reject targets at or beyond the limit")
edge.x = -39.9
seen = 0
expectAction("Shoot")
assert(seen == 1, "Spatial acquisition must retain targets in negative cells")

threatOrder = {outside, close}
outside.x = 2
setup(nil, weapon(nil, 0), weapon(nil, 0), true, false, nil)
bandit.brain.weaponsHold = true
seen = 0
expectAction("Push")
assert(seen == 1, "Weapons-hold combat must retain the existing strict two-tile Manhattan limit")

Events = {
    OnZombieUpdate = {Add = function() end, Remove = function() end},
    OnZombieDead = {Add = function() end, Remove = function() end},
    OnTick = {Add = function() end, Remove = function() end},
    EveryOneMinute = {Add = function() end, Remove = function() end},
}
isServer = function() return false end
BanditPermanent = {Check = function() end}
BanditUtils.GetZombieID = function(actor) return actor.id end
BanditUtils.IsThreat = function(brain) return not brain or brain.hostile end
BanditCompatibility.IsReanimatedForGrappleOnly = function() return false end
square.getRoom = function() return nil end

local function register(actor)
    actor.getVariableBoolean = function(self, name)
        return (name == "Bandit" and self.brain ~= nil) or (name == "Zombie" and self.brain == nil)
    end
    BanditZombie.Update(actor)
end
BanditZombie = nil
dofile("42.22\\media\\lua\\client\\BanditZombie.lua")
local nearbyZombie = character(200, 39.9, "IsoZombie")
local nearbyBandit = character(201, -39.8, "IsoZombie")
nearbyBandit.brain = {hostile = true, clan = "raider"}
local nearbyNeutral = character(202, 1.5, "IsoZombie")
nearbyNeutral.brain = {hostile = false}
register(nearbyZombie)
register(nearbyBandit)
register(nearbyNeutral)
for i = 1, 1000 do register(character(1000 + i, 100 + i, "IsoZombie")) end
BanditZombie.IterateNearby = function()
    error("Combat must not call the spatial iterator, even with the real index")
end
local realGetSpatialIndex = BanditZombie.GetSpatialIndex
local indexCalls = 0
BanditZombie.GetSpatialIndex = function()
    indexCalls = indexCalls + 1
    return realGetSpatialIndex()
end
setup(nil, weapon("Long.Rifle", 1), weapon(nil, 0), false, false, "Long.Rifle")
hostilityChecks, seen, indexCalls = 0, 0, 0
tasks = manageCombatWithBrain(bandit, {brain = bandit.brain}, true)
assert(#tasks == 1 and tasks[1].action == "Shoot" and seen == 2 and hostilityChecks == 2,
    "Direct combat must visit both local actor kinds, reject neutral threats and skip 1000 distant actors")
assert(indexCalls == 1, "Combat must fetch the spatial index once per decision, not once per candidate")
nearbyZombie.x, nearbyBandit.x = 100, -100
register(nearbyZombie)
register(nearbyBandit)
hostilityChecks, seen = 0, 0
tasks = manageCombatWithBrain(bandit, {brain = bandit.brain}, true)
assert(#tasks == 0 and hostilityChecks == 0 and seen == 0,
    "Direct combat must stop visiting actors that move out of acquisition range")
nearbyZombie.x = -0.5
register(nearbyZombie)
bandit.brain.weaponsHold = true
hostilityChecks = 0
tasks = manageCombatWithBrain(bandit, {brain = bandit.brain}, true)
assert(#tasks == 1 and tasks[1].action == "Push" and hostilityChecks == 1,
    "Direct weapons-hold acquisition must retain close threats across negative cell boundaries")

do
    local countNearbyFriendlies = assert(loadstring(chunk:gsub("return ManageCombat$", "return CountNearbyFriendlies")))()
    local ordinaryFriendly = character(500, -2.3, "IsoZombie")
    ordinaryFriendly.brain = {hostile = false}
    ordinaryFriendly.getVariableBoolean = function(_, name) return name == "Zombie" end
    BanditZombie.Update(ordinaryFriendly)
    local closeBoundary = character(501, -2.4, "IsoZombie")
    local radiusInside = character(502, -5.199, "IsoZombie")
    local radiusBoundary = character(503, 5.2, "IsoZombie")
    local selfFriendly = character(504, 0, "IsoZombie")
    local diagonal = character(505, 1.4, "IsoZombie")
    diagonal.getY = function() return 1.4 end
    local manhattanBoundary = character(506, 2, "IsoZombie")
    local excluded = character(507, 1, "IsoZombie")
    local changedHostility = character(508, 1, "IsoZombie")
    for _, actor in ipairs({closeBoundary, radiusInside, radiusBoundary, selfFriendly,
        diagonal, manhattanBoundary, excluded, changedHostility}) do
        actor.brain = {hostile = false}
        register(actor)
    end
    BanditZombie.CacheLightFriendly[excluded.id] = nil
    changedHostility.brain.hostile = true
    for i = 1, 1000 do
        local actor = character(5000 + i, 100 + i, "IsoZombie")
        actor.brain = {hostile = false}
        register(actor)
    end
    local friendlyCache = BanditZombie.CacheLightFriendly
    BanditZombie.CacheLightFriendly = setmetatable({}, {__index = function(_, id)
        assert(id < 5000, "Friendly counting must not visit distant spatial cells")
        return friendlyCache[id]
    end})
    local index, size = realGetSpatialIndex()
    local friendlies, closeFriendlies = countNearbyFriendlies(0, 0, 57, 0, 0, true, 100, 100, index, size)
    assert(friendlies == 6 and closeFriendlies == 4,
        "Spatial friendlies must ignore ordinary zombies and retain self-counting, strict radii and membership checks")
    friendlies, closeFriendlies = countNearbyFriendlies(0, 0, 2, 0, 0, true, 100, 100, index, size)
    assert(friendlies == 2 and closeFriendlies == 2,
        "Weapons-hold friendly counting must preserve the strict Manhattan cutoff, including diagonals")
    closeBoundary.x = -100
    register(closeBoundary)
    friendlies, closeFriendlies = countNearbyFriendlies(0, 0, 57, 0, 0, true, 100, 100, index, size)
    assert(friendlies == 5 and closeFriendlies == 4,
        "Friendly traversal must stop counting actors that move out of nearby cells")
    BanditZombie.CacheLightFriendly = friendlyCache
    ordinaryFriendly.x = 100
    BanditZombie.Update(ordinaryFriendly)
    nearbyZombie.x, nearbyBandit.x = 3, 4
    register(nearbyZombie)
    register(nearbyBandit)
    setup(nil, weapon(nil, 0), weapon(nil, 0), true, false, "other")
    indexCalls = 0
    tasks = manageCombatWithBrain(bandit, {brain = bandit.brain}, true)
    assert(#tasks == 0 and indexCalls == 1,
        "Combat must reuse its index lookup when nearby friendlies prevent escape")
end


do
    BanditZombie = nil
    dofile("42.22\\media\\lua\\client\\BanditZombie.lua")
    local getIndex = BanditZombie.GetSpatialIndex
    local acquisitionCalls = 0
    BanditZombie.GetSpatialIndex = function()
        acquisitionCalls = acquisitionCalls + 1
        return getIndex()
    end
    local selected = character(700, 5, "IsoZombie")
    register(selected)
    setup(nil, weapon("Long.Rifle", 1), weapon(nil, 0), false, false, "Long.Rifle")
    local function react(acquire)
        return manageCombatWithBrain(bandit, {brain = bandit.brain}, acquire)
    end
    local discarded = character(703, 7, "IsoZombie")
    register(discarded)
    selected.x = 0.5
    register(selected)
    items["Unused.Rifle"] = setmetatable({}, {__index = function()
        error("Weapon evaluation must not run for discarded acquisition candidates")
    end})
    setup(nil, weapon("Unused.Rifle", 1), weapon(nil, 0), false, false, "Unused.Rifle")
    assert(react(true)[1].action == "Push", "Only the final acquired target should determine the action")
    BanditZombie.Remove(discarded.id)
    selected.x = 5
    register(selected)
    setup(nil, weapon("Long.Rifle", 1), weapon(nil, 0), false, false, "Long.Rifle")
    acquisitionCalls = 0
    assert(#react(false) == 0 and acquisitionCalls == 0 and not bandit.brain.combatTargetId,
        "An actor without a target must wait for its acquisition shard")
    tasks = react(true)
    assert(tasks[1].action == "Shoot" and tasks[1].eid == selected.id and acquisitionCalls == 1,
        "Scheduled acquisition must select a target and immediately react")
    local alternative = character(701, 2, "IsoZombie")
    local support = character(702, 0.2, "IsoZombie")
    support.brain = {hostile = false}
    register(alternative)
    register(support)
    acquisitionCalls = 0
    for tick = 1, 5 do
        tasks = react(false)
        assert(tasks[1].action == "Shoot" and tasks[1].eid == selected.id,
            "A valid remembered target must receive reactions without rescanning")
    end
    assert(acquisitionCalls == 0, "Fast reactions must not fetch or traverse the spatial index")
    tasks = react(true)
    assert(tasks[1].eid == selected.id and bandit.brain.combatTargetId == selected.id,
        "Scheduled rescans must retain a valid target despite a closer alternative")
    acquisitionCalls = 0
    selected.x = 0.5
    register(selected)
    tasks = react(false)
    assert(tasks[1].action == "Push" and tasks[1].x == 0.5 and acquisitionCalls == 0,
        "Current target movement must change reactions before the next acquisition")
    selected.isProne = function() return true end
    assert(react(false)[1].action == "Smack", "A remembered target becoming prone must trigger a stomp immediately")
    bandit.brain.busyAction = true
    assert(#react(false) == 0, "Fast reactions must preserve action-task guards")
    bandit.brain.busyAction = false
    selected.isProne = function() return false end
    selected.x = 5
    register(selected)
    local clearShot = IsShotClear
    IsShotClear = function() return false end
    assert(#react(false) == 0 and bandit.brain.combatTargetId == selected.id,
        "Remembered targets must still pass firing safety checks")
    IsShotClear = clearShot
    local canSee = bandit.CanSee
    bandit.CanSee = function() return false end
    assert(#react(false) == 0 and not bandit.brain.combatTargetId and acquisitionCalls == 0,
        "Lost visibility must invalidate a target without triggering off-shard acquisition")
    bandit.CanSee = canSee
    assert(#react(false) == 0, "Visibility recovery must not bypass acquisition scheduling")
    tasks = react(true)
    assert(tasks[1].eid == alternative.id, "The next scheduled scan must acquire a new valid target")
    alternative.isAlive = function() return false end
    assert(#react(false) == 0 and not bandit.brain.combatTargetId, "Dead targets must be invalidated every tick")
    tasks = react(true)
    assert(tasks[1].eid == selected.id)
    selected.x = 40
    register(selected)
    assert(#react(false) == 0 and not bandit.brain.combatTargetId, "Targets reaching the strict range limit must be dropped")
    selected.x = 5
    register(selected)
    react(true)
    selected.brain = {hostile = false}
    register(selected)
    assert(#react(false) == 0 and not bandit.brain.combatTargetId,
        "Targets reclassified as friendly must not remain attack targets")
    selected.brain = {hostile = true, clan = "raider"}
    register(selected)
    react(true)
    BanditZombie.Remove(selected.id)
    assert(#react(false) == 0 and not bandit.brain.combatTargetId, "Removed targets must be invalidated without retaining Java objects")
    local sameIdZombie = character(player.id, 20, "IsoZombie")
    register(sameIdZombie)
    setup(nil, weapon("Long.Rifle", 1), weapon(nil, 0), false, true, "Long.Rifle")
    tasks = react(true)
    assert(tasks[1].eid == player.id and bandit.brain.combatTargetKind == "player")
    local lastPost = bandit.brain.lastPost
    player.x = 6
    acquisitionCalls = 0
    tasks = react(false)
    assert(tasks[1].eid == player.id and bandit.brain.lastPost == lastPost and lastPost.x == 6
        and acquisitionCalls == 0, "Player targets must resolve by kind and update their last known position without rescanning")
    player.ghost = true
    assert(#react(false) == 0 and not bandit.brain.combatTargetId, "Players entering ghost mode must be dropped immediately")
    player.ghost = false
    react(true)
    bandit.brain.hostile = false
    assert(#react(false) == 0 and not bandit.brain.combatTargetId,
        "Player targets must be invalidated when player hostility is revoked")
    player.x = 5
end
