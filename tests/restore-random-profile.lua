local root = assert(arg[1], "expected Bandits mod directory")
local clusters = {}
local nextId = 100
local transmitted
local randomCalls = 0

ZombRand = function() randomCalls = randomCalls + 1; return 0 end
getGameTime = function() return {getWorldAgeHours = function() return 1 end} end
getTimestampMs = function() return 123 end
GetBanditClusterData = function() return clusters end
TransmitBanditCluster = function(id) transmitted = clusters[id].rnd end
Events = {OnClientCommand = {Add = function() end}, EveryTenMinutes = {Add = function() end}}
BanditUtils = {Lerp = function() return 1 end}
Bandit = {ApplyVisuals = function() end}
local profile = {general = {cid = 1, bid = 1, female = false}}
local clan = {spawn = {friendly = true}}
BanditCustom = {
    GetById = function() return profile end,
    ClanGet = function() return clan end,
    GetFromClan = function() return {[1] = profile} end,
}
BanditCompatibility = {AddZombiesInOutfit = function(x, y, z)
    nextId = nextId + 1
    local id = nextId
    local body = {
        getPersistentOutfitID = function() return id end,
        getX = function() return x end,
        getY = function() return y end,
        getZ = function() return z end,
        isFemale = function() return false end,
    }
    return {size = function() return 1 end, get = function() return body end}
end}

assert(loadfile(root .. "\\42.22\\media\\lua\\server\\BanditServerSpawner.lua"))()
local old = {
    id = 1, bid = 1, cid = 1, bornCoords = {x = 10, y = 20, z = 0},
    program = {name = "Resident", stage = "Main"}, rnd = {1, 2, 33, 444, 5555},
    fullname = "Resident", voice = "Voice",
}
local id = assert(BanditServer.Spawner.Restore(nil, old))
local restored = clusters[id]
assert(restored.rnd ~= old.rnd and transmitted == restored.rnd)
for i, value in ipairs(old.rnd) do assert(restored.rnd[i] == value) end
restored.rnd[3] = 77
assert(old.rnd[3] == 33, "restored profile must not alias the old brain")

-- Older brains without a profile still receive a generated one.
old.rnd = nil
local callsBefore = randomCalls
local legacyId = assert(BanditServer.Spawner.Restore(nil, old))
assert(#clusters[legacyId].rnd == 5 and randomCalls >= callsBefore + 6)
print("restore random profile tests passed")
