-- keep your globals exactly as before
BanditZombie = BanditZombie or {}

-- Clear the removed block index when this file is hot-reloaded.
BanditZombie.IterateInBlocks = nil

BanditZombie.SpatialCellSize = BanditZombie.SpatialCellSize or 20

-- consists of IsoZombie instances
BanditZombie.Cache = BanditZombie.Cache or {}

-- cache light consists of only necessary properties for fast manipulation
-- this cache has all zombies and bandits
BanditZombie.CacheLight = BanditZombie.CacheLight or {}

-- this cache has all zombies without bandits
BanditZombie.CacheLightZ = BanditZombie.CacheLightZ or {}
BanditZombie.CacheLightZCnt = 0

-- this cache has all bandit without zombies
BanditZombie.CacheLightB = BanditZombie.CacheLightB or {}
BanditZombie.CacheLightBCnt = 0

-- Friendly entries have a non-hostile brain; threats include zombies, hostile bandits and enemy-rule threats.
BanditZombie.CacheLightFriendly = {}
BanditZombie.CacheLightHostile = {}
BanditZombie.CacheLightThreat = {}

-- localize frequently-used globals for speed
local GetZombieID = BanditUtils.GetZombieID
local IsThreat = BanditUtils.IsThreat
local IsReanimated = BanditCompatibility.IsReanimatedForGrappleOnly
local GetBrain = BanditBrain.Get
local mathFloor = math.floor
local LastTieredZombieUpdatesState = nil
local cachedIds, cachedSlots = {}, {}
local CLEANUP_BATCH_SIZE = 25
local cleanupAt, cleanupCursor, cleanupRemaining = 0, 1, 0

-- brain flags change in place, so membership is reevaluated on every update
local function updateHostilityCaches(id, light, friendly, hostile, threat)
    local brain = light.brain
    friendly[id] = brain and not brain.hostile and light or nil
    hostile[id] = brain and brain.hostile and light or nil
    threat[id] = IsThreat(brain) and light or nil
end

for id, light in pairs(BanditZombie.CacheLight) do
    updateHostilityCaches(id, light, BanditZombie.CacheLightFriendly, BanditZombie.CacheLightHostile, BanditZombie.CacheLightThreat)
    if BanditZombie.CacheLightB[id] then BanditZombie.CacheLightBCnt = BanditZombie.CacheLightBCnt + 1 end
    if BanditZombie.CacheLightZ[id] then BanditZombie.CacheLightZCnt = BanditZombie.CacheLightZCnt + 1 end
end
for id in pairs(BanditZombie.Cache) do
    cachedIds[#cachedIds + 1] = id
    cachedSlots[id] = #cachedIds
end
BanditZombie.LastSize = #cachedIds

local spatialMembership = {}
local indexedCellSize

local function removeSpatialEntry(id)
    local entry = spatialMembership[id]
    if not entry then return end
    local grid = BanditZombie.SpatialIndex[entry.kind]
    local column = grid[entry.x]
    local bucket = column[entry.y]
    bucket.entries[id] = nil
    bucket.count = bucket.count - 1
    if bucket.count == 0 then
        column[entry.y] = nil
        column.count = column.count - 1
        if column.count == 0 then grid[entry.x] = nil end
    end
    spatialMembership[id] = nil
end

local function indexSpatialEntry(id, light, kind)
    local x = mathFloor(light.x / indexedCellSize)
    local y = mathFloor(light.y / indexedCellSize)
    local entry = spatialMembership[id]
    if entry and entry.x == x and entry.y == y and entry.kind == kind and entry.light == light then
        return
    end
    if entry and (entry.x ~= x or entry.y ~= y or entry.kind ~= kind) then
        removeSpatialEntry(id)
        entry = nil
    end
    local grid = BanditZombie.SpatialIndex[kind]
    local column = grid[x]
    if not column then column = {count = 0}; grid[x] = column end
    local bucket = column[y]
    if not bucket then
        bucket = {entries = {}, count = 0}
        column[y] = bucket
        column.count = column.count + 1
    end
    bucket.entries[id] = light
    if not entry then
        bucket.count = bucket.count + 1
        spatialMembership[id] = {x = x, y = y, kind = kind, light = light}
    else
        entry.light = light
    end
end

local function rebuildSpatialIndex()
    indexedCellSize = BanditZombie.SpatialCellSize
    BanditZombie.SpatialIndex = {bandits = {}, zombies = {}}
    spatialMembership = {}
    for id, light in pairs(BanditZombie.CacheLightB) do indexSpatialEntry(id, light, "bandits") end
    for id, light in pairs(BanditZombie.CacheLightZ) do indexSpatialEntry(id, light, "zombies") end
end

local function ensureSpatialCellSize()
    if BanditZombie.SpatialCellSize ~= indexedCellSize then rebuildSpatialIndex() end
end

-- Without a radius, visits the searcher's cell and its eight neighbors.
BanditZombie.IterateNearby = function(x, y, isBandit, radius)
    ensureSpatialCellSize()
    local grid = BanditZombie.SpatialIndex[isBandit and "bandits" or "zombies"]
    local minX, maxX, minY, maxY
    if radius then
        minX, maxX = mathFloor((x - radius) / indexedCellSize), mathFloor((x + radius) / indexedCellSize)
        minY, maxY = mathFloor((y - radius) / indexedCellSize), mathFloor((y + radius) / indexedCellSize)
    else
        local centerX = mathFloor(x / indexedCellSize)
        local centerY = mathFloor(y / indexedCellSize)
        minX, maxX, minY, maxY = centerX - 1, centerX + 1, centerY - 1, centerY + 1
    end
    local cellX, cellY = minX, minY
    local iterator, state, key
    return function()
        while true do
            if iterator then
                local light
                key, light = iterator(state, key)
                if key ~= nil then return key, light end
                iterator = nil
            end
            if cellY > maxY then
                cellX, cellY = cellX + 1, minY
            end
            if cellX > maxX then return nil end
            local column = grid[cellX]
            local bucket = column and column[cellY]
            if bucket then iterator, state, key = pairs(bucket.entries) end
            cellY = cellY + 1
        end
    end
end

rebuildSpatialIndex()

local function removeZombieFromCaches(id)
    removeSpatialEntry(id)
    if BanditZombie.CacheLightB[id] then BanditZombie.CacheLightBCnt = BanditZombie.CacheLightBCnt - 1 end
    if BanditZombie.CacheLightZ[id] then BanditZombie.CacheLightZCnt = BanditZombie.CacheLightZCnt - 1 end
    local slot = cachedSlots[id]
    if slot then
        local last = cachedIds[#cachedIds]
        cachedIds[slot] = last
        cachedSlots[last] = slot
        cachedIds[#cachedIds] = nil
        cachedSlots[id] = nil
        BanditZombie.LastSize = #cachedIds
    end
    BanditZombie.Cache[id] = nil
    BanditZombie.CacheLight[id] = nil
    BanditZombie.CacheLightB[id] = nil
    BanditZombie.CacheLightZ[id] = nil
    BanditZombie.CacheLightFriendly[id] = nil
    BanditZombie.CacheLightHostile[id] = nil
    BanditZombie.CacheLightThreat[id] = nil
end

BanditZombie.Remove = removeZombieFromCaches

local function getRoomId(zombie)
    local square = zombie:getSquare()
    if not square then return nil end
    
    local room = square:getRoom()
    if room then
        local roomDef = room:getRoomDef()
        if roomDef then
            return roomDef:getIDString()
        end
    end
end

local function onZombieUpdate(zombie)
    if isServer() then return end
    -- cheap early-outs first
    if IsReanimated(zombie) or not zombie:isAlive() then
        local id = GetZombieID(zombie)
        if BanditZombie.Cache[id] then removeZombieFromCaches(id) end
        return
    end

    local id = GetZombieID(zombie)

    -- always store the raw zombie reference
    BanditZombie.Cache[id] = zombie
    if not cachedSlots[id] then
        cachedIds[#cachedIds + 1] = id
        cachedSlots[id] = #cachedIds
        BanditZombie.LastSize = #cachedIds
    end

    -- reuse existing light table to avoid allocating each tick
    local light = BanditZombie.CacheLight[id]
    if not light then
        light = {}
        BanditZombie.CacheLight[id] = light
    end

    -- update only what changed (optional micro-optimization)
    light.id = id
    light.x = zombie:getX()
    light.y = zombie:getY()
    light.z = zombie:getZ()
    light.d = zombie:getDirectionAngle()

    local isBandit = zombie:getVariableBoolean("Bandit")
    local isZombie = zombie:getVariableBoolean("Zombie")
    local wasBandit = BanditZombie.CacheLightB[id] ~= nil
    local wasZombie = BanditZombie.CacheLightZ[id] ~= nil
    local ordinaryZombie = not isBandit and isZombie
    if wasBandit ~= isBandit then
        BanditZombie.CacheLightBCnt = BanditZombie.CacheLightBCnt + (isBandit and 1 or -1)
    end
    if wasZombie ~= ordinaryZombie then
        BanditZombie.CacheLightZCnt = BanditZombie.CacheLightZCnt + (ordinaryZombie and 1 or -1)
    end
    light.isBandit = isBandit

    if isBandit then
        light.brain = GetBrain(zombie)
        light.rid = getRoomId(zombie)
        BanditZombie.CacheLightB[id] = light
        BanditZombie.CacheLightZ[id] = nil
    elseif isZombie then
        light.brain = nil
        BanditZombie.CacheLightZ[id] = light
        BanditZombie.CacheLightB[id] = nil
    else

        BanditZombie.CacheLightZ[id] = nil
        BanditZombie.CacheLightB[id] = nil
    end
    updateHostilityCaches(id, light, BanditZombie.CacheLightFriendly, BanditZombie.CacheLightHostile, BanditZombie.CacheLightThreat)
    ensureSpatialCellSize()
    if isBandit then
        indexSpatialEntry(id, light, "bandits")
    elseif isZombie then
        indexSpatialEntry(id, light, "zombies")
    else
        removeSpatialEntry(id)
    end
end

local function onZombieDead(zombie)
    if isServer() then return end
    local id = GetZombieID(zombie)
    if BanditZombie.Cache[id] then removeZombieFromCaches(id) end
end

local function maintainCache()
    if isServer() then return end
    local now = getTimestampMs()
    if cleanupRemaining == 0 and now >= cleanupAt then
        cleanupAt = now + 1000
        cleanupCursor, cleanupRemaining = 1, #cachedIds
    end
    for i = 1, CLEANUP_BATCH_SIZE do
        if cleanupRemaining == 0 then break end
        local id = cachedIds[cleanupCursor]
        if not id then cleanupRemaining = 0; break end
        local zombie = BanditZombie.Cache[id]
        if not zombie or not zombie:getSquare() or not zombie:isAlive()
            or IsReanimated(zombie) or GetZombieID(zombie) ~= id then
            removeZombieFromCaches(id)
        else
            cleanupCursor = cleanupCursor + 1
        end
        cleanupRemaining = cleanupRemaining - 1
    end

    -- without this enforcement, bandits can only move and not do any other action while outside of player view
    -- but it tanks performance, so only enable if necessary 
    local shouldEnableTieredUpdates = not (BanditZombie.CacheLightBCnt < 50 and BanditZombie.CacheLightZCnt < 50)
    if LastTieredZombieUpdatesState ~= shouldEnableTieredUpdates then
        getCore():setOptionTieredZombieUpdates(shouldEnableTieredUpdates)
        LastTieredZombieUpdatesState = shouldEnableTieredUpdates
    end
end

BanditZombie.Update = onZombieUpdate

-- returns IsoZombie by id
BanditZombie.GetInstanceById = function(id)
    local zombie = BanditZombie.Cache[id]
    -- the engine pools and reuses IsoZombie objects: after a body is removed or
    -- virtualized on chunk unload, the same instance can return as a *different*
    -- bandit before batched cleanup drops the old key; validate identity and
    -- world presence so a stale key never leaks another bandit's live body
    if zombie and zombie:getSquare() and GetZombieID(zombie) == id then
        return zombie
    end
    return nil
end

-- returns all cache
BanditZombie.GetAll = function()
    return BanditZombie.CacheLight
end

-- returns all cached zombies
BanditZombie.GetAllZ = function()
    return BanditZombie.CacheLightZ
end

-- returns all cached bandits
BanditZombie.GetAllB = function()
    return BanditZombie.CacheLightB
end

-- returns size of zombie cache
BanditZombie.GetAllCnt = function()
    return BanditZombie.LastSize
end

Events.OnZombieUpdate.Remove(onZombieUpdate)
Events.OnZombieUpdate.Add(onZombieUpdate)

Events.OnZombieDead.Remove(onZombieDead)
Events.OnZombieDead.Add(onZombieDead)

Events.OnTick.Remove(maintainCache)
Events.OnTick.Add(maintainCache)

Events.EveryOneMinute.Remove(BanditPermanent.Check)
Events.EveryOneMinute.Add(BanditPermanent.Check)
