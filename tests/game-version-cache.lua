-- Run from the mod root with a standalone Lua interpreter.
Events = {EveryTenMinutes = {Add = function() end}}
getFileSeparator = function() return "\\" end
getCore = function() error("Build 42 compatibility must not query the game version") end
dofile("42.22\\media\\lua\\shared\\BanditCompatibility.lua")

assert(BanditCompatibility.GetGameVersion() == 42)
assert(BanditCompatibility.GetConfigPath() == "bandits\\")
assert(BanditCompatibility.GetModPrefix() == "\\")
local created
instanceItem = function(fullType)
    created = fullType
    return {fullType = fullType}
end
local item = BanditCompatibility.InstanceItem(BanditCompatibility.GetLegacyItem("Base.WineOpen"))
assert(created == "Base.WineOpen" and item.fullType == created,
    "Item creation must use the Build 42 factory without legacy remapping")

local scope = {getMaxSightRange = function() return 12 end}
local weapon = {
    getMaxRange = function() return 30 end,
    getWeaponPart = function(_, name) assert(name == "Scope"); return scope end,
    usesExternalMagazine = function() return false end,
}
assert(BanditCompatibility.GetScopeRange(scope) == 12 and BanditCompatibility.GetMaxRange(weapon) == 42)
assert(BanditCompatibility.UsesExternalMagazine(weapon) == false)
weapon.getWeaponPart = function() return nil end
assert(BanditCompatibility.GetMaxRange(weapon) == 30, "Unscoped range must remain unchanged")

local spawned = {}
addZombiesInOutfit = function(...)
    local args = {...}
    assert(#args == 13 and args[4] == 1 and args[11] == true and args[12] == false and args[13] == 0.75,
        "Spawning must retain the Build 42 invulnerability, sitting and health arguments")
    return spawned
end
assert(BanditCompatibility.AddZombiesInOutfit(1, 2, 0, "Police", 50, false, true, false,
    false, true, false, 0.75) == spawned)

local voice, parameter
BanditCompatibility.PlayerVoiceSound({playerVoiceSound = function(_, sound) voice = sound end}, "Pain")
assert(voice == "Pain")
assert(BanditCompatibility.IsReanimatedForGrappleOnly({isReanimatedForGrappleOnly = function() return true end}))
assert(BanditCompatibility.IsRagdoll({isRagdoll = function() return false end}) == false)
local emitter = {setParameterValueByName = function(_, sid, name, value)
    parameter = {sid, name, value}
end}
assert(BanditCompatibility.setParameterValueByName(emitter, 7, "Material", 2) == false
    and parameter[1] == 7 and parameter[2] == "Material" and parameter[3] == 2,
    "Sound parameter forwarding must preserve its existing return value")
print("Build 42 compatibility tests passed")
