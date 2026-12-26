-- Run from the mod root with a standalone Lua interpreter.
local maintain, dead
Events = {
    OnZombieUpdate = {Add = function() end, Remove = function() end},
    OnZombieDead = {Add = function(fn) dead = fn end, Remove = function() end},
    OnTick = {Add = function(fn) maintain = fn end, Remove = function() end},
    EveryOneMinute = {Add = function() end, Remove = function() end},
}
isServer = function() return false end
getTimestampMs = function() return 0 end
BanditUtils = {
    GetZombieID = function(zombie) return zombie.id end,
    IsThreat = function(brain) return not brain or brain.hostile end,
}
BanditCompatibility = {IsReanimatedForGrappleOnly = function(zombie) return zombie.reanimated end}
BanditBrain = {Get = function(zombie) return zombie.brain end}
BanditPermanent = {Check = function() end}
getCore = function() return {setOptionTieredZombieUpdates = function() end} end

local zombies = {}
getCell = function()
    return {getZombieList = function()
        return {size = function() return #zombies end, get = function(_, i) return zombies[i + 1] end}
    end}
end
local function make(id, brain, isBandit)
    return {
        id = id, brain = brain, bandit = isBandit, alive = true,
        getX = function() return 0 end,
        getY = function() return 0 end,
        getZ = function() return 0 end,
        getDirectionAngle = function() return 0 end,
        getSquare = function() return {getRoom = function() return nil end} end,
        isAlive = function(self) return self.alive end,
        getVariableBoolean = function(self, name)
            return (name == "Bandit" and self.bandit) or (name == "Zombie" and not self.bandit)
        end,
    }
end

dofile("42.22\\media\\lua\\client\\BanditZombie.lua")
local friendly = make(1, {hostile = false}, true)
local hostile = make(2, {hostile = true}, true)
local zombie = make(3, nil, false)
local unknown = make(4, nil, true)
zombies = {friendly, hostile, zombie, unknown}
for _, chr in ipairs(zombies) do BanditZombie.Update(chr) end
assert(BanditZombie.CacheLightFriendly[1] and not BanditZombie.CacheLightThreat[1])
assert(BanditZombie.CacheLightHostile[2] and BanditZombie.CacheLightThreat[2])
assert(not BanditZombie.CacheLightHostile[3] and BanditZombie.CacheLightThreat[3])
assert(BanditZombie.CacheLightThreat[4], "Bandit without a brain must remain a threat")

friendly.brain.hostile = true
BanditZombie.Update(friendly)
assert(not BanditZombie.CacheLightFriendly[1] and BanditZombie.CacheLightHostile[1])
assert(BanditZombie.CacheLightThreat[1])
hostile.brain.hostile = false
BanditZombie.Update(hostile)
assert(BanditZombie.CacheLightFriendly[2] and not BanditZombie.CacheLightThreat[2])
assert(not BanditZombie.CacheLightHostile[2])

dead(friendly)
assert(not BanditZombie.CacheLightHostile[1] and not BanditZombie.CacheLightThreat[1])
hostile.alive = false
BanditZombie.Update(hostile)
assert(not BanditZombie.CacheLightFriendly[2])

zombies = {zombie, unknown}
maintain()
assert(not BanditZombie.CacheLightFriendly[2])
assert(BanditZombie.CacheLightThreat[3] and BanditZombie.CacheLightThreat[4])
assert(BanditZombie.CacheLightBCnt == 1 and BanditZombie.CacheLightZCnt == 1
    and BanditZombie.GetAllCnt() == 2, "Incremental removals must keep population counts current")

-- Reloading the module must rebuild the split from the existing light cache.
dofile("42.22\\media\\lua\\client\\BanditZombie.lua")
assert(BanditZombie.CacheLightThreat[3] and BanditZombie.CacheLightThreat[4])
print("Hostility cache regressions passed")
