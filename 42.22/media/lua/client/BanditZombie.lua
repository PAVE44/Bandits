-- keep your globals exactly as before
BanditZombie = BanditZombie or {}

-- Clear the removed block index when this file is hot-reloaded.
BanditZombie.IterateInBlocks = nil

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

-- Friendly entries have a non-hostile brain; threats include zombies and hostile bandits.
BanditZombie.CacheLightFriendly = {}
BanditZombie.CacheLightHostile = {}
BanditZombie.CacheLightThreat = {}

-- localize frequently-used globals for speed
local GetZombieID = BanditUtils.GetZombieID
local IsReanimated = BanditCompatibility.IsReanimatedForGrappleOnly
local GetBrain = BanditBrain.Get
local LastTieredZombieUpdatesState = nil

local function updateHostilityCaches(id, light, friendly, hostile, threat)
    local brain = light.brain
    if brain and not brain.hostile then
        if friendly[id] ~= light then
            friendly[id] = light
            hostile[id] = nil
            threat[id] = nil
        end
    elseif brain then
        if hostile[id] ~= light then
            friendly[id] = nil
            hostile[id] = light
            threat[id] = light
        end
    else
        if threat[id] ~= light or hostile[id] then
            friendly[id] = nil
            hostile[id] = nil
            threat[id] = light
        end
    end
end

for id, light in pairs(BanditZombie.CacheLight) do
    updateHostilityCaches(id, light, BanditZombie.CacheLightFriendly, BanditZombie.CacheLightHostile, BanditZombie.CacheLightThreat)
end

local function removeZombieFromCaches(id)
    BanditZombie.Cache[id] = nil
    BanditZombie.CacheLight[id] = nil
    BanditZombie.CacheLightB[id] = nil
    BanditZombie.CacheLightZ[id] = nil
    BanditZombie.CacheLightFriendly[id] = nil
    BanditZombie.CacheLightHostile[id] = nil
    BanditZombie.CacheLightThreat[id] = nil
end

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
    local ts = getTimestampMs()
    -- cheap early-outs first
    if IsReanimated(zombie) or not zombie:isAlive() then
        local id = GetZombieID(zombie)
        if BanditZombie.Cache[id] then removeZombieFromCaches(id) end
        return
    end

    local id = GetZombieID(zombie)

    -- always store the raw zombie reference
    BanditZombie.Cache[id] = zombie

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
    -- THIS IS NOW WELL OPTIMIZED
    --print ("time: " .. getTimestampMs() - ts .. "ms, bandit count: " .. BanditZombie.CacheLightBCnt .. ", zombie count: " .. BanditZombie.CacheLightZCnt)
end

local function onZombieDead(zombie)
    if isServer() then return end
    local id = GetZombieID(zombie)
    if BanditZombie.Cache[id] then removeZombieFromCaches(id) end
end

local function flush()
    if isServer() then return end

    local prevCacheLight = BanditZombie.CacheLight

    -- prepare local cache vars
    local cache = {}
    local cacheLight = {}
    local cacheLightB = {}
    local cacheLightZ = {}
    local cacheLightFriendly = {}
    local cacheLightHostile = {}
    local cacheLightThreat = {}

    local cell = getCell()
    local zombieList = cell:getZombieList()
    local zombieListSize = zombieList:size()

    local bcnt, zcnt = 0, 0

    for i = 0, zombieListSize - 1 do
        local zombie = zombieList:get(i)

        if not BanditCompatibility.IsReanimatedForGrappleOnly(zombie) then

            local id = BanditUtils.GetZombieID(zombie)

            cache[id] = zombie

            local zx, zy, zz, zd = zombie:getX(), zombie:getY(), zombie:getZ(), zombie:getDirectionAngle()

            local light = prevCacheLight[id]
            if not light then
                light = {}
            end

            light.id = id
            light.x = zx
            light.y = zy
            light.z = zz
            light.d = zd

            local isBandit = zombie:getVariableBoolean("Bandit")
            local isZombie = zombie:getVariableBoolean("Zombie")
            light.isBandit = isBandit
            if isBandit then
                light.brain = BanditBrain.Get(zombie)
                light.rid = getRoomId(zombie)
                cacheLightB[id] = light
                bcnt = bcnt + 1

                cacheLight[id] = light
            elseif isZombie then
                light.brain = nil
                light.rid = nil
                cacheLightZ[id] = light
                zcnt = zcnt + 1

                cacheLight[id] = light
            end
            if cacheLight[id] then
                updateHostilityCaches(id, light, cacheLightFriendly, cacheLightHostile, cacheLightThreat)
            end
        end
    end

    -- recreate global cache vars with new findings
    BanditZombie.Cache = cache
    BanditZombie.CacheLight = cacheLight
    BanditZombie.CacheLightB = cacheLightB
    BanditZombie.CacheLightZ = cacheLightZ
    BanditZombie.CacheLightFriendly = cacheLightFriendly
    BanditZombie.CacheLightHostile = cacheLightHostile
    BanditZombie.CacheLightThreat = cacheLightThreat
    BanditZombie.CacheLightBCnt = bcnt
    BanditZombie.CacheLightZCnt = zcnt

    -- without this enforcement, bandits can only move and not do any other action while outside of player view
    -- but it tanks performance, so only enable if necessary 
    local shouldEnableTieredUpdates = not (BanditZombie.CacheLightBCnt < 50 and BanditZombie.CacheLightZCnt < 50)
    if LastTieredZombieUpdatesState ~= shouldEnableTieredUpdates then
        getCore():setOptionTieredZombieUpdates(shouldEnableTieredUpdates)
        LastTieredZombieUpdatesState = shouldEnableTieredUpdates
        -- print ("Tiered zombie updates state changed: " .. tostring(shouldEnableTieredUpdates) .. ", bandit count: " .. BanditZombie.CacheLightBCnt .. " / 50, zombie count: " .. BanditZombie.CacheLightZCnt .. " / 50")
    end

    -- print ("bcnt: " .. bcnt .. ", zcnt: " .. zcnt)

    BanditPermanent.Check()
end

BanditZombie.Update = onZombieUpdate

-- returns IsoZombie by id
BanditZombie.GetInstanceById = function(id)
    local zombie = BanditZombie.Cache[id]
    -- the engine pools and reuses IsoZombie objects: after a body is removed or
    -- virtualized on chunk unload, the same instance can return as a *different*
    -- bandit before the next cache flush drops the old key; validate identity and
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

Events.EveryOneMinute.Remove(flush)
Events.EveryOneMinute.Add(flush)
