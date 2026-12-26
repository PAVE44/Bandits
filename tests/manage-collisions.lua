-- Run from the mod root.
local file = assert(io.open("42.22\\media\\lua\\client\\BanditUpdate.lua", "r"))
local source = file:read("*a")
file:close()
local first = assert(source:find("local function ManageCollisions(", 1, true))
local last = assert(source:find("local function CountNearbyFriendlies(", first, true))
local setup = [[
local mathFloor = math.floor
local iterPairs = pairs
local tableInsert = table.insert
local cellGet = function() return cell end
local isInstanceOf = function(object, kind)
    calls[kind] = (calls[kind] or 0) + 1
    return object.kind == kind
end
local banditHasKey = function() calls.keys = calls.keys + 1; return config.key end
local brainHasActionTask = function() calls.actions = calls.actions + 1; return false end
local brainHasTaskType = function() return false end
local banditClearTasks = function() calls.clear = calls.clear + 1 end
local weaponSwitch = function() return {{action = "Equip"}} end
local banditSay = function() end
local banditHasExpertise = function() return true end
local getDoubleDoorIndex = function() return config.kind == "double" and 0 or -1 end
local getGarageDoorIndex = function() return config.kind == "garage" and 0 or -1 end
local toggleDoubleDoor = function() calls.open = "double" end
local toggleGarageDoor = function() calls.open = "garage" end
local notifyDoorToggled = function() end
local compatibilityGetGameVersion = function() return 42 end
local climbWindowState = function() return windowState end
local climbFenceState = function() return fenceState end
local RemoveWindowFromPathing = function() end
]]
local manage = assert(loadstring(setup .. source:sub(first, last - 1) .. "\nreturn ManageCollisions"))()
IsoFlagType = {doorN = "doorN", WindowN = "WindowN"}
IsoGridSquare = {}
FBORenderChunk = {DIRTY_OBJECT_MODIFY = 1}
Bandit = {Expertise = {Breaker = 1}}
triggerEvent = function() end

local function run(options)
    config = options
    calls = {keys = 0, actions = 0, clear = 0, squares = 0, hoppable = 0, tall = 0, low = 0}
    SandboxVars = {Bandits = {General_DestroyThumpable = true, General_RemoveBarricade = options.removeBarricade}}
    local properties = {
        get = function(_, name)
            if name == "FenceTypeLow" then calls.low = calls.low + 1; return options.low end
            if name == "FenceTypeHigh" then return options.tall end
        end,
        has = function(_, name) return name == "forceLocked" and options.force or false end,
    }
    local square = {
        getX = function() return 10 end, getY = function() return 20 end, getZ = function() return 0 end,
        getRoom = function() return options.room end,
        has = function() return false end,
        isSomethingTo = function() return false end,
        InvalidateSpecialObjectPaths = function() end, RecalcProperties = function() end,
        RecalcAllWithNeighbours = function() end, setSquareChanged = function() end,
    }
    local object = {
        kind = options.objectKind or "IsoDoor",
        getProperties = function() return properties end,
        isHoppable = function() calls.hoppable = calls.hoppable + 1; return options.hoppable end,
        isTallHoppable = function() calls.tall = calls.tall + 1; return false end,
        isDoor = function() return options.thumpDoor end,
        isBarricaded = function() return options.barricaded end,
        getBarricadeOnSameSquare = function()
            return {
                getX = function() return 10 end, getY = function() return 20 end,
                isMetal = function() return false end, isMetalBar = function() return false end,
                getNumPlanks = function() return 2 end,
            }
        end,
        IsOpen = function() return options.open end,
        isSmashed = function() return false end,
        canClimbThrough = function() return true end,
        isLocked = function() return options.locked end,
        isLockedByKey = function() return options.lockedByKey end,
        isObstructed = function() return options.obstructed end,
        getModData = function() return {CustomLock = options.custom} end,
        getSquare = function() return square end, getObjectIndex = function() return 3 end,
        getThumpSound = function() return "Thump" end,
        setLockedByKey = function(_, value) calls.unlock = value == false end,
        ToggleDoorSilent = function() calls.open = "normal" end,
        DirtySlice = function() end, syncIsoObject = function() end, invalidateRenderChunkLevel = function() end,
    }
    square.getObjects = function()
        return {size = function() return (options.empty or calls.squares > 1) and 0 or 1 end, get = function() return object end}
    end
    cell = {getGridSquare = function(_, x, y, z)
        calls.squares = calls.squares + 1
        calls[calls.squares] = {x, y, z}
        return square
    end}
    local fd = {setLength = function() end, getX = function() return 1 end, getY = function() return 0 end}
    local bandit = {
        isCollidedWithDoor = function() return not options.noCollision end,
        isCollidedThisFrame = function() return false end, isCollided = function() return false end,
        getCurrentSquare = function() calls.currentSquare = true; return square end,
        getSquare = function() return square end,
        getX = function() return 10.4 end, getY = function() return 20.2 end, getZ = function() return 0 end,
        getForwardDirection = function() return fd end,
        isFacingObject = function() return true end,
        isPrimaryEquipped = function() return not options.unequipped end,
        playSound = function() end,
        changeState = function(_, state) calls.state = state end,
        setBumpType = function(_, bump) calls.bump = bump end,
        setCollidable = function() end,
    }
    windowState = {setParams = function() calls.params = true end}
    fenceState = {}
    local tasks = manage(bandit, {brain = {
        tasks = {{action = options.action or "Move"}}, weapons = {melee = "Base.Crowbar"},
        hostile = options.hostile,
    }})
    return tasks
end

assert(#run({noCollision = true}) == 0 and not calls.currentSquare and calls.squares == 0)
assert(#run({action = "Idle"}) == 0 and not calls.currentSquare)
assert(#run({empty = true, action = "GoTo"}) == 0 and calls.squares == 2)
assert(calls[1][1] == 10 and calls[1][2] == 20 and calls[2][1] == 11 and calls[2][2] == 20)

for _, kind in ipairs({"normal", "double", "garage"}) do
    for bits = 0, 255 do
        local function flag(bit) return math.floor(bits / 2 ^ bit) % 2 == 1 end
        local options = {
            kind = kind, key = flag(0), locked = flag(1), lockedByKey = flag(2), obstructed = flag(3),
            hostile = flag(4), custom = flag(5), hoppable = flag(6), room = flag(7),
        }
        local tasks = run(options)
        local locked = options.locked or options.lockedByKey
        local blocked = locked or options.obstructed
        local route = kind == "garage" and options.key and "normal" or kind
        local destroy
        if route == "double" then
            destroy = not options.key and blocked
        elseif route == "garage" then
            destroy = options.hostile and (blocked or options.custom)
        else
            destroy = not options.key and ((not options.hoppable and locked and not options.room) or options.obstructed)
        end
        assert((tasks[1] and tasks[1].action == "Destroy" or false) == destroy,
            "Door behavior changed: " .. kind .. " flags " .. bits)
        assert(calls.open == (not destroy and route or nil))
        local needsKey = kind == "garage" or (kind == "double" and blocked)
            or (kind == "normal" and (options.lockedByKey
                or (not options.hoppable and locked and not options.room) or options.obstructed))
        assert(calls.keys == (needsKey and 1 or 0))
        if not destroy and route == "normal" then
            assert((calls.unlock or false) == (options.key and options.lockedByKey))
        end
    end
end
assert(run({locked = true, room = true, force = true})[1].action == "Destroy")
assert(#run({objectKind = "IsoThumpable", thumpDoor = true}) == 0 and calls.open == "normal")
assert(#run({objectKind = "IsoObject"}) == 0 and calls.hoppable == 0 and calls.IsoThumpable == 1)
assert(#run({objectKind = "IsoObject", low = true, hoppable = true}) == 0 and calls.state == fenceState)
assert(#run({objectKind = "IsoObject", tall = true}) == 0 and calls.tall == 0 and calls.bump == "ClimbFenceTall")
assert(run({objectKind = "IsoThumpable", hostile = true})[1].action == "Destroy")
assert(#run({objectKind = "IsoWindow", open = true}) == 0 and calls.params and calls.state == windowState)
assert(calls.low == 0 and calls.hoppable == 0 and calls.tall == 0 and calls.clear == 0)
local tasks = run({objectKind = "IsoWindow", barricaded = true, hostile = true, unequipped = true})
assert(tasks[1].action == "Equip" and tasks[2].action == "Destroy" and calls.actions == 1)
tasks = run({objectKind = "IsoWindow", barricaded = true, hostile = true, unequipped = true, removeBarricade = true})
assert(tasks[1].action == "Equip" and tasks[2].action == "Unbarricade" and calls.actions == 1)
print("ManageCollisions tests passed")
