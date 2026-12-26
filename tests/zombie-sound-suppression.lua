-- Run from the mod root with a standalone Lua 5.1 interpreter.
Events = {EveryTenMinutes = {Add = function() end}}

local function loadCompatibility()
    BanditCompatibility = nil
    dofile("42.22\\media\\lua\\shared\\BanditCompatibility.lua")
end

local function body(prefix)
    local desc = {
        prefix = prefix,
        writes = 0,
        getVoicePrefix = function(self) return self.prefix end,
        setVoicePrefix = function(self, value)
            self.prefix = value
            self.writes = self.writes + 1
        end,
    }
    local emitter = {
        stopped = {},
        stopSoundByName = function(self, name)
            if self.fail then
                self.fail = false
                error("sound emitter failure")
            end
            table.insert(self.stopped, name)
        end,
    }
    return {
        desc = desc,
        emitter = emitter,
        modData = {},
        getDescriptor = function(self) return self.desc end,
        getEmitter = function(self) return self.emitter end,
        getModData = function(self) return self.modData end,
        getVariableBoolean = function() return true end,
        setEatBodyTarget = function() end,
    }
end

local expected = {
    FemaleZombieVoiceA = true, FemaleZombieVoiceB = true, FemaleZombieVoiceC = true,
    FemaleZombieSprinterVoiceA = true, FemaleZombieSprinterVoiceB = true,
    MaleZombieVoiceA = true, MaleZombieVoiceB = true, MaleZombieVoiceC = true,
    MaleZombieSprinterVoiceA = true, MaleZombieSprinterVoiceB = true,
}

local function assertAllStopped(emitter)
    assert(#emitter.stopped == 10, "Expected exactly ten zombie voice stops")
    local seen = {}
    for _, name in ipairs(emitter.stopped) do
        assert(expected[name] and not seen[name], "Unexpected or duplicate voice: " .. name)
        seen[name] = true
    end
    emitter.stopped = {}
end

loadCompatibility()
local first = body("MaleZombie")
BanditCompatibility.SurpressZombieSounds(first)
assert(first.desc.prefix == "NotAZombie" and first.desc.writes == 1)
assertAllStopped(first.emitter)
BanditCompatibility.SurpressZombieSounds(first)
assert(#first.emitter.stopped == 0 and first.desc.writes == 1, "Stable bodies must not repeat cleanup")

local alreadyMuted = body("NotAZombie")
alreadyMuted.modData.banditSoundSuppression = {}
BanditCompatibility.SurpressZombieSounds(alreadyMuted)
assert(alreadyMuted.desc.writes == 0, "Initialization must not rewrite the same prefix")
assertAllStopped(alreadyMuted.emitter)
BanditCompatibility.ResetZombieSoundSuppression(alreadyMuted)
BanditCompatibility.SurpressZombieSounds(alreadyMuted)
assertAllStopped(alreadyMuted.emitter)

first.desc.prefix = "FemaleZombie"
BanditCompatibility.SurpressZombieSounds(first)
assert(first.desc.prefix == "NotAZombie" and first.desc.writes == 2)
assertAllStopped(first.emitter)

first.desc.prefix = "MaleZombie"
first.emitter.fail = true
assert(not pcall(BanditCompatibility.SurpressZombieSounds, first), "Emitter errors must remain visible")
BanditCompatibility.SurpressZombieSounds(first)
assertAllStopped(first.emitter)

loadCompatibility()
BanditCompatibility.SurpressZombieSounds(first)
assertAllStopped(first.emitter)

local function read(path)
    local file = assert(io.open(path, "r"))
    local source = file:read("*a")
    file:close()
    return source
end

local update = read("42.22\\media\\lua\\client\\BanditUpdate.lua")
local seatedStart = assert(update:find('if not zombie:getVariableBoolean("Bandit") then banditBanditize', 1, true))
local seatedEnd = assert(update:find("brain.inVehicle = true", seatedStart, true))
local footStart = assert(update:find("-- CANNIBALS", seatedEnd, true))
local footEnd = assert(update:find("-- MANAGE BANDIT TORCH", footStart, true))
Bandit = {
    ApplyVisuals = function(npc, brain)
        if brain.resetVoice then npc.desc.prefix = "FemaleZombie" end
    end,
    SurpressZombieSounds = function(npc) BanditCompatibility.SurpressZombieSounds(npc) end,
}
local aliasStart = assert(update:find("local areEnemies = BanditUtils.AreEnemies", 1, true))
local aliasEnd = assert(update:find("local sum1", aliasStart, true))
local aliasSource = update:sub(aliasStart, aliasEnd - 1)
local function loadWithAliases(source)
    local aliases = {}
    for declaration, name in aliasSource:gmatch("(local ([%w_]+) = [^\r\n]+)") do
        if source:find("%f[%w_]" .. name .. "%f[^%w_]") then
            aliases[#aliases + 1] = declaration
        end
    end
    return assert(loadstring(table.concat(aliases, "\n") .. "\n" .. source))()
end
local seated = loadWithAliases("return function(zombie, brain)\n" .. update:sub(seatedStart, seatedEnd - 1) .. "\nend")
local onFoot = loadWithAliases("return function(bandit, brain)\n" .. update:sub(footStart, footEnd - 1) .. "\nend")
for _, updateBody in ipairs({seated, onFoot}) do
    local npc = body("NotAZombie")
    local brain = {resetVoice = true}
    updateBody(npc, brain)
    assert(npc.desc.prefix == "NotAZombie", "Suppression must follow visuals")
    assertAllStopped(npc.emitter)
    brain.resetVoice = false
    updateBody(npc, brain)
    assert(#npc.emitter.stopped == 0, "Unchanged visuals must not repeat cleanup")
    brain.resetVoice = true
    updateBody(npc, brain)
    assert(npc.desc.prefix == "NotAZombie")
    assertAllStopped(npc.emitter)
end

local banditSource = read("42.22\\media\\lua\\shared\\Bandit.lua")
local conversionStart = assert(banditSource:find("function Bandit.Banditize(", 1, true))
local conversionEnd = assert(banditSource:find("function Bandit.ForceSyncPart(", conversionStart, true))
assert(loadstring(banditSource:sub(conversionStart, conversionEnd - 1)))()
BanditBrain = {Update = function() end, Remove = function() end}
BanditZombie = {Update = function() end}
ZombRandFloat = function() return 0 end
SandboxVars = {ZombieLore = {}}

local recycled = body("NotAZombie")
recycled.emitter.stopAll = function() end
recycled.getHumanVisual = function()
    return {getSkinTexture = function() return "unknown" end}
end
recycled.isFemale = function() return false end
setmetatable(recycled, {__index = function() return function() end end})
BanditCompatibility.SurpressZombieSounds(recycled)
assertAllStopped(recycled.emitter)
Bandit.Banditize(recycled, {id = 1})
assert(recycled.modData.banditSoundSuppression == nil and recycled.desc.prefix == "Bandit")
BanditCompatibility.SurpressZombieSounds(recycled)
assertAllStopped(recycled.emitter)
Bandit.Zombify(recycled)
assert(recycled.modData.banditSoundSuppression == nil and recycled.desc.prefix == "MaleZombie")
Bandit.Banditize(recycled, {id = 1})
assert(recycled.modData.banditSoundSuppression == nil and recycled.desc.prefix == "Bandit")
BanditCompatibility.SurpressZombieSounds(recycled)
assertAllStopped(recycled.emitter)

