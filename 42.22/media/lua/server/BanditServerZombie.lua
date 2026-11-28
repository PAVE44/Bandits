-- Zombie cache
BanditServerZombie = BanditServerZombie or {}

BanditServerZombie.Cache = BanditServerZombie.Cache or {}

local function getDeathBrain(zombie)
    local brain = BanditBrain.Get(zombie)
    local id = BanditUtils.GetZombieID(zombie)

    if not brain and id then
        local cluster = GetBanditClusterData(id)
        brain = cluster and cluster[id]
    end

    if not brain then
        brain = zombie:getModData().braindead
    end
    return brain, id
end

local function OnZombieDead(zombie)
    if isClient() then return end

    local brain, id = getDeathBrain(zombie)
    if not brain then return end

    Bandit.PrepareDeathInventory(zombie, brain)

    if id then
        local cluster = GetBanditClusterData(id)
        if cluster and cluster[id] then
            cluster[id] = nil
            TransmitBanditCluster(id)
        end
    end
end

Events.OnZombieDead.Remove(OnZombieDead)
Events.OnZombieDead.Add(OnZombieDead)

-- rebuids cache
local UpdateZombieCache = function(numberTicks)
    if not isServer() then return end

    local skip = 8
    if numberTicks % skip ~= 0 then return end

    local ts = getTimestampMs()
    local cell = getCell()
    local zombieList = cell:getZombieList()
    local zombieListSize = zombieList:size()

    -- prepare local cache vars
    local cache = {}
    local cacheLight = {}
    local cacheLightB = {}
    local cacheLightZ = {}

    for i = 0, zombieListSize - 1 do
        local zombie = zombieList:get(i)
        local id = BanditUtils.GetZombieID(zombie)
        cache[id] = zombie
    end

    -- recreate global cache vars with new findings
    BanditServerZombie.Cache = cache

    -- print ("BZS:" .. (getTimestampMs() - ts))
end 

-- Events.OnTick.Add(UpdateZombieCache)
