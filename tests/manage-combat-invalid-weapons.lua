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
    GetMoveTask = function() return {action = "Move"} end,
}
BanditBrain = {
    Get = function(bandit) return bandit.brain end,
    IsOutOfAmmo = function(brain) return brain.outOfAmmo end,
    NeedResupplySlot = function() resupplyChecks = resupplyChecks + 1; return false end,
    IsBareHands = function() resupplyChecks = resupplyChecks + 1; return false end,
    HasActionTask = function() return false end,
    HasTaskType = function() return false end,
    HasTaskTypes = function() return false end,
    HasMoveTask = function() return false end,
}
Bandit = {
    IsSleeping = function() return false end,
    ClearTasks = function() end,
    IsAim = function() return true end,
    Say = function() end,
}
BanditPrograms = {Weapon = {
    Shoot = function() return {{action = "Shoot"}} end,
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
    IsGhost = function() return false end,
}
local enemyOrder = {far, close}
local threatOrder, friendlyOrder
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
        scans.friendly = (scans.friendly or 0) + 1
        order = friendlyOrder or {}
    end
    if order then
        local i = 0
        return function()
            i = i + 1
            local enemy = order[i]
            if enemy then
                if values == BanditZombie.CacheLightFriendly then
                    scans.friendlyItems = (scans.friendlyItems or 0) + 1
                end
                return enemy.id, {x = enemy.x, y = 0, brain = enemy.brain}
            end
        end
    end
    return originalPairs(values)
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
local manageCombatWithBrain = assert(loadstring(chunk))()
local function manageCombat(bandit)
    return manageCombatWithBrain(bandit, {brain = bandit.brain})
end
local function expectAction(action)
    local tasks = manageCombat(bandit)
    assert(#tasks == 1 and tasks[1].action == action, "Expected " .. action)
end

setup(nil, weapon("Missing.Primary", 1), weapon(nil, 0), false, false, nil)
bandit.brain.sleeping = true
assert(#manageCombat(bandit) == 0, "Sleeping bandits must not enter combat")
bandit.brain.sleeping = false
expectAction("Push")
assert(warnings == 1, "Missing primary weapon was not reported")
enemyOrder = {close, far}
expectAction("Push")
enemyOrder = {far, close}
expectAction("Push")
assert(warnings == 1, "Invalid weapon warning was not throttled")

setup(nil, weapon(nil, 0), weapon("Missing.Secondary", 1), false, false, nil)
expectAction("Push")
assert(warnings == 2, "Missing secondary weapon was not reported")

far.x = 1.1
setup("Missing.Melee", weapon(nil, 0), weapon(nil, 0), true, false, "Missing.Melee")
expectAction("Push")
assert(warnings == 3, "Missing melee weapon was not reported")

far.x = 5
setup("Missing.PlayerMelee", weapon(nil, 0), weapon(nil, 0), true, true, nil)
expectAction("Push")
assert(warnings == 4, "Missing player-combat melee weapon was not reported")
player.x = 0.5
enemyOrder = {}
expectAction("Push")
player.x = 5
enemyOrder = {far, close}

items["Bad.Item"] = {class = "InventoryItem"}
setup(nil, weapon("Bad.Item", 1), weapon(nil, 0), false, false, nil)
expectAction("Push")
assert(warnings == 5, "Non-weapon item was not reported")

items["Bad.Range"] = {class = "HandWeapon", getMaxRange = function() return nil end}
setup(nil, weapon("Bad.Range", 1), weapon(nil, 0), false, false, nil)
expectAction("Push")
assert(warnings == 6, "Invalid weapon range was not reported")

items["Bad.Computed"] = {class = "HandWeapon", range = -1, getMaxRange = function() return 10 end}
setup(nil, weapon("Bad.Computed", 1), weapon(nil, 0), false, false, nil)
expectAction("Push")
assert(warnings == 7, "Invalid computed range was not reported")

far.x = 1.1
items["Bad.Melee"] = {class = "HandWeapon", getMaxRange = function() return -1 end}
setup("Bad.Melee", weapon(nil, 0), weapon(nil, 0), true, false, "Bad.Melee")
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
