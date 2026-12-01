local root = assert(arg[1], "expected Bandits directory")
local creator = assert(arg[2], "expected Bandits Creator directory")

require = function() end
Events = {OnGameStart = {Add = function() end}}
BanditCompatibility = {GetConfigPath = function() return "bandits/" end}
local mods = {"Bandits2"}
getActivatedMods = function()
    return {size = function() return #mods end, get = function(_, i) return mods[i + 1] end}
end
isIngameState = function() return false end

local modBandit = "11111111-1111-1111-1111-111111111111"
local mixedMod = "22222222-2222-2222-2222-222222222222"
local mixedLocal = "33333333-3333-3333-3333-333333333333"
local localBandit = "44444444-4444-4444-4444-444444444444"
local modClan = "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa"
local mixedClan = "bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb"
local localClan = "cccccccc-cccc-cccc-cccc-cccccccccccc"
local orphanClan = "dddddddd-dddd-dddd-dddd-dddddddddddd"
local function bandit(id, owner, clan, name)
    return "[" .. id .. "]\n general: modid = " .. owner .. "\n general: cid = " .. clan
        .. "\n general: name = " .. name .. "\n"
end
local function clan(id, name)
    return "[" .. id .. "]\n general: name = " .. name .. "\n spawn: friendly = false\n"
end
local packaged = {
    ["bandits/bandits.txt"] = bandit(modBandit, "Bandits2", modClan, "Packaged")
        .. bandit(mixedMod, "Bandits2", mixedClan, "PackagedMixed"),
    ["bandits/clans.txt"] = clan(modClan, "PackagedClan") .. clan(mixedClan, "MixedClan"),
}
local localFiles = {
    ["bandits/bandits.txt"] = bandit(modBandit, "LOCAL", modClan, "ForbiddenOverride")
        .. bandit(mixedLocal, "LOCAL", mixedClan, "LocalMixed")
        .. bandit(localBandit, "LOCAL", localClan, "LocalBandit"),
    ["bandits/clans.txt"] = clan(modClan, "ExistingOverride") .. clan(localClan, "LocalClan")
        .. clan(orphanClan, "OrphanOverride"),
}
local function reader(text)
    if not text then return nil end
    local lines = {}
    for line in (text .. "\n"):gmatch("(.-)\n") do table.insert(lines, line) end
    local index = 0
    return {
        readLine = function()
            index = index + 1
            return lines[index]
        end,
        close = function() end,
    }
end
getModFileReader = function(id, name)
    assert(id == "Bandits2")
    return reader(packaged[name])
end
getFileReader = function(name) return reader(localFiles[name]) end
local writes = {}
local function writer(key)
    writes[key] = ""
    return {
        write = function(_, text) writes[key] = writes[key] .. text end,
        close = function() end,
    }
end
getFileWriter = function(name) return writer("local:" .. name) end
assert(loadfile(root .. "\\42.22\\media\\lua\\shared\\BanditCustom.lua"))()

getModFileWriter = arg[3] == "42.22" and function()
    error("mod files must never be written")
end or nil
BanditCustom.Load()
assert(BanditCustom.IsModBandit(modBandit) and BanditCustom.IsModBandit(mixedMod))
assert(not BanditCustom.IsModBandit(mixedLocal))
assert(BanditCustom.Get(modBandit).general.name == "Packaged", "local bandit override must be ignored")
assert(BanditCustom.ClanGet(modClan).general.name == "ExistingOverride")
assert(BanditCustom.IsMixedClan(mixedClan) and not BanditCustom.IsMixedClan(modClan))
BanditCustom.ClanGet(modClan).general.name = "EditedOverride"
BanditCustom.Save()
local savedBandits = writes["local:bandits/bandits.txt"]
local savedClans = writes["local:bandits/clans.txt"]
assert(savedBandits:find(localBandit, 1, true) and savedBandits:find(mixedLocal, 1, true))
assert(not savedBandits:find(modBandit, 1, true) and not savedBandits:find(mixedMod, 1, true))
assert(savedClans:find("EditedOverride", 1, true) and savedClans:find(mixedClan, 1, true))
assert(savedClans:find("OrphanOverride", 1, true), "unreferenced clan overrides must survive saving")
local clanHeader = "[" .. modClan .. "]"
local clanStart = assert(savedClans:find(clanHeader, 1, true))
assert(not savedClans:find(clanHeader, clanStart + 1, true), "each clan override must be written once")
assert(not writes["mod:Bandits2:bandits/bandits.txt"])

localFiles["bandits/bandits.txt"] = savedBandits
localFiles["bandits/clans.txt"] = savedClans
BanditCustom.Load()
assert(BanditCustom.Get(modBandit).general.name == "Packaged")
assert(BanditCustom.Get(localBandit).general.name == "LocalBandit")
assert(BanditCustom.ClanGet(modClan).general.name == "EditedOverride")
assert(BanditCustom.IsMixedClan(mixedClan))

local received = {
    [modBandit] = {general = {name = "Modified", cid = modClan, modid = "LOCAL"}},
    [mixedLocal] = {general = {name = "SyncedLocal", cid = mixedClan, modid = "LOCAL"}},
}
local receivedClans = BanditCustom.clanData
BanditCustom.ApplySyncedData(received, receivedClans)
assert(BanditCustom.Get(modBandit).general.name == "Packaged", "sync must not override mod bandits")
assert(BanditCustom.Get(mixedMod).general.name == "PackagedMixed", "sync must not remove mod bandits")
assert(BanditCustom.Get(mixedLocal).general.name == "SyncedLocal")
assert(not BanditCustom.Get(localBandit), "sync must replace local bandits")

Events.OnClientCommand = {Add = function() end}
Events.OnServerStarted = {Add = function() end}
Events.OnServerCommand = {Add = function() end}
local sentStats = false
sendServerCommand = function(module, command)
    assert(module == "Custom" and command == "SendCustomStatsToClient")
    sentStats = true
end
assert(loadfile(root .. "\\42.22\\media\\lua\\server\\BanditServerCustom.lua"))()
assert(loadfile(root .. "\\42.22\\media\\lua\\client\\BanditClientCommands.lua"))()
BanditServer.Custom.ReceiveFromClient(nil, {banditData = received, clanData = receivedClans})
assert(sentStats and BanditCustom.Get(modBandit).general.name == "Packaged")
assert(BanditCustom.Get(mixedLocal).general.name == "SyncedLocal")
ZSClient.Commands.SendCustomToClients({banditData = received, clanData = receivedClans})
assert(BanditCustom.Get(modBandit).general.name == "Packaged")
assert(BanditCustom.Get(mixedLocal).general.name == "SyncedLocal")

local originalIngame = isIngameState
isIngameState = function() return true end
SandboxVars = {Bandits = {General_OriginalBandits = false}}
localFiles["bandits/bandits.txt"] = bandit(modBandit, "LOCAL", modClan, "ForbiddenOverride")
BanditCustom.Load()
assert(not BanditCustom.Get(modBandit), "disabled original bandits must not be reintroduced by local overrides")
isIngameState = originalIngame
localFiles["bandits/bandits.txt"] = savedBandits
BanditCustom.Load()

ISPanel = {derive = function() return {} end}
UIFont = {Small = 1, Medium = 2}
getTextManager = function() return {getFontHeight = function() return 12 end} end
assert(loadfile(creator .. "\\42.20\\media\\lua\\client\\OptionScreens\\BanditCreationAvatar.lua"))()
assert(loadfile(creator .. "\\42.20\\media\\lua\\client\\OptionScreens\\BanditCreationMain.lua"))()
assert(loadfile(creator .. "\\42.20\\media\\lua\\client\\OptionScreens\\BanditClanMain.lua"))()
local protected = {bid = modBandit, readOnly = true}
BanditCreationAvatar.onClick(protected, {})
BanditCreationAvatar.onRightClick(protected, {})
local ok = pcall(BanditCreationAvatar.onDelete, protected, {internal = "YES"})
assert(not ok and BanditCustom.Get(modBandit), "deletion must reject mod bandits")
ok = pcall(BanditCreationMain.saveConfig, {bid = modBandit}, false)
assert(not ok, "editing must reject mod bandits")
ok = pcall(BanditClanMain.saveConfig, {cid = mixedClan})
assert(not ok, "mixed clan settings must be read-only")

BanditUtils = {SanitizeString = function(value) return value end}
local function entry(value) return {getText = function() return value end} end
local clanEditor = {
    cid = modClan,
    clanNameEntry = entry("NewClanOverride"),
    dayStartEntry = entry("0"), dayEndEntry = entry("10"),
    spawnChanceEntry = entry("1"), groupMinEntry = entry("1"), groupMaxEntry = entry("2"),
    boolOptions = {isSelected = function() return false end},
    zoneCombo = {selected = 1},
}
BanditClanMain.saveConfig(clanEditor)
assert(writes["local:bandits/clans.txt"]:find("NewClanOverride", 1, true))

ZombRand = function() return 1 end
local function slider() return {getCurrentValue = function() return 1 end} end
local function emptySlot() return {getStoredItem = function() return nil end} end
local editor = {
    bid = localBandit, cid = localClan,
    modCombo = {getSelectedText = function() return "LOCAL" end},
    nameEntry = entry("EditedLocal"),
    genderCombo = {selected = 2}, colorPickerSkin = {index = 1}, colorPickerHair = {index = 1},
    hairTypeCombo = {selected = 1}, beardTypeCombo = {selected = 1},
    healthSlider = slider(), strengthSlider = slider(), enduranceSlider = slider(), sightSlider = slider(),
    expertise = {{selected = 1}, {selected = 1}, {selected = 1}},
    clothing = {}, weapons = {primary = emptySlot(), secondary = emptySlot(), melee = emptySlot()},
    bag = emptySlot(), ammo = {},
}
BanditCreationMain.saveConfig(editor)
assert(writes["local:bandits/bandits.txt"]:find("EditedLocal", 1, true))

local originalWriter = getFileWriter
getFileWriter = function() return nil end
local success, message = pcall(BanditCustom.Save)
assert(not success and message:find("unable to open local bandit file", 1, true))
getFileWriter = originalWriter

print("creator storage: ok")
