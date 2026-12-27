-- Run from the mod root with a standalone Lua 5.1 interpreter.
local function read(path)
    local file = assert(io.open(path, "r"))
    local source = file:read("*a")
    file:close()
    return source
end

local function section(source, first, last)
    local start = assert(source:find(first, 1, true))
    local finish = assert(source:find(last, start + #first, true))
    return source:sub(start, finish - 1)
end

dofile("42.22\\media\\lua\\shared\\BanditBrain.lua")
local originalGet = BanditBrain.Get
local getCalls = 0
BanditBrain.Get = function(zombie)
    getCalls = getCalls + 1
    return originalGet(zombie)
end

local modDataCalls = 0
local npc = {
    data = {},
    getModData = function(self)
        modDataCalls = modDataCalls + 1
        return self.data
    end,
}
local brain = {tasks = {{action = "Move"}}, sleeping = true, stationary = true, program = {name = "Test", stage = "Main"}}
npc.data.brain = brain

Bandit = {}
local banditSource = read("42.22\\media\\lua\\shared\\Bandit.lua")
assert(loadstring(section(banditSource, "function Bandit.SetProgramStage(", "-- Bandit hostility")))()

local updateSource = read("42.22\\media\\lua\\client\\BanditUpdate.lua")
local aliasSource = section(updateSource, "local areEnemies = BanditUtils.AreEnemies", "local sum1")
local function loadWithAliases(source)
    local aliases = {}
    for declaration, name in aliasSource:gmatch("(local ([%w_]+) = [^\r\n]+)") do
        if source:find("%f[%w_]" .. name .. "%f[^%w_]") then
            aliases[#aliases + 1] = declaration
        end
    end
    return assert(loadstring(table.concat(aliases, "\n") .. "\n" .. source))()
end
local enduranceSource = section(updateSource, "local function ManageEndurance(", "-- manages tasks related to bandit health")
local healthSource = section(updateSource, "local function ManageHealth(", "local function RemoveWindowFromPathing")
local actionSource = section(updateSource, "local function ManageActionState(", "-- manages endurance regain tasks")
local collisionSource = section(updateSource, "local function ManageCollisions(", "    -- west and north objects")
local manageEndurance = loadWithAliases(enduranceSource .. "\nreturn ManageEndurance")
local manageCollisions = loadWithAliases(collisionSource .. "\nreturn tasks\nend\nreturn ManageCollisions")

SandboxVars = {Bandits = {General_LimitedEndurance = true, General_BleedOut = true, General_Infection = true}}
local exhausted = {tasks = {}, endurance = 0}
npc.data.brain = exhausted
getCalls, modDataCalls = 0, 0
local exhaustion = manageEndurance(npc, npc.data)
assert(#exhaustion == 5 and exhausted.endurance == 1 and getCalls == 0 and modDataCalls == 0)
local busy = {tasks = {{action = "Time"}}, endurance = 0}
npc.data.brain = busy
assert(#manageEndurance(npc, npc.data) == 0 and busy.endurance == 0 and getCalls == 0 and modDataCalls == 0)

local injured = {infection = 0}
local infected = {infection = 100}
npc.data.brain = injured
npc.getHealth = function() return 0.5 end
npc.getX = function() return 0 end
npc.getY = function() return 0 end
npc.setHealth = function(self) self.data.brain = infected end
ZombRand = function() return 1 end
Bandit.UpdateInfection = function(zombie, delta)
    zombie.data.brain.infection = zombie.data.brain.infection + delta
end
Bandit.ClearTasks = function() end
local manageHealth = loadWithAliases(healthSource .. "\nreturn ManageHealth")
local healing = manageHealth(npc, npc.data)
assert(infected.infection > 100 and healing[1].action == "Zombify",
    "Health handling must observe a brain replaced during the health update")

ClearTaskActionStates = {}
BanditUtils = {GetGameMode = function() return "Multiplayer" end}
ZombieIdleState = {instance = function() end}
local manageAction = loadWithAliases(actionSource .. "\nreturn ManageActionState")
npc.data.brain = {stationary = false}
npc.getActionStateName = function() return "idle" end
npc.setTarget = function(self) self.data.brain = {stationary = true} end
npc.setUseless = function(self, value) self.useless = value end
assert(manageAction(npc, npc.data) and npc.useless,
    "Action-state handling must observe the current brain after setting the target")
npc.setTarget = function(self) self.data.brain = nil end
assert(manageAction(npc, npc.data) and npc.useless == nil,
    "A missing brain must preserve the nil stationary value")

local squareCalls = 0
npc.getCurrentSquare = function() squareCalls = squareCalls + 1 end
npc.isCollidedWithDoor = function() return false end
npc.isCollidedThisFrame = function() return false end
npc.isCollided = function() return false end
assert(#manageCollisions(npc, {brain = nil}) == 0 and squareCalls == 0)
assert(#manageCollisions(npc, {brain = {tasks = {}}}) == 0 and squareCalls == 0)
assert(#manageCollisions(npc, {brain = {tasks = {{action = "Time"}}}}) == 0 and squareCalls == 0)
assert(#manageCollisions(npc, {brain = {tasks = {{action = "Move"}}}}) == 0 and squareCalls == 0)
npc.isCollided = function() return true end
assert(#manageCollisions(npc, {brain = {tasks = {{action = "Move"}}}}) == 0 and squareCalls == 1)

local generateSource = section(updateSource, "local function GenerateTask(", "-- main function to handle bandits")
local generateTask = loadWithAliases(generateSource .. "\nreturn GenerateTask")

local replacement = {tasks = {}, program = {name = "Test", stage = "Main"}}
local expectedBrain
ManageEndurance = function(_, data)
    assert(data == npc.data and data.brain == brain)
    data.brain = expectedBrain
    return {}
end
ManageHealth = function(_, data)
    assert(data == npc.data and data.brain == expectedBrain)
    return {}
end
ManageCombat = function(_, data)
    assert(data == npc.data and data.brain == expectedBrain)
    return {}
end
ManageCollisions = function(_, data)
    assert(data == npc.data and data.brain == expectedBrain)
    return {}
end

getCalls, modDataCalls = 0, 0
expectedBrain = {id = 0, tasks = {{action = "Move"}}}
npc.data.brain = brain
generateTask(npc, npc.data)
assert(getCalls == 0 and modDataCalls == 0, "Task checks must reuse the current brain")

npc.data.brain = brain
expectedBrain = nil
generateTask(npc, npc.data)
assert(getCalls == 0 and modDataCalls == 0, "A missing brain must skip its program safely")

npc.data.brain = brain
expectedBrain = {id = 0, tasks = {}, program = {name = "Test", stage = "Main"}}
local produced = {action = "Time", time = 1}
ZombiePrograms = {Test = {Main = function(zombie)
    BanditBrain.Update(zombie, replacement)
    return {status = true, next = "Next", tasks = {produced}}
end}}
local originalPairs = pairs
pairs = function() error("Task generation must use the localized iterator") end
generateTask(npc, npc.data)
pairs = originalPairs
assert(replacement.program.stage == "Next" and replacement.tasks[1] == produced,
    "Program callbacks that replace the brain must update the replacement")
assert(getCalls == 0 and modDataCalls == 1,
    "Only the callback's explicit brain update may retrieve mod data")
assert(produced.time == 1 and #replacement.tasks == 1, "Real actions must not be padded by the fallback")

do
    npc.getZ = function() return 0 end
    npc.isDead = function(self) return self.dead or false end
    npc.getVehicle = function(self) return self.vehicle end
    local function emptyStage(callback)
        npc.data.brain = brain
        npc.dead, npc.vehicle = false, nil
        expectedBrain = {id = 0, tasks = {}, program = {name = "Test", stage = "Main"}}
        ZombiePrograms.Test.Main = function(zombie)
            if callback then callback(zombie) end
            return {status = true, next = "Wait", tasks = {}}
        end
        generateTask(npc, npc.data)
        return expectedBrain
    end

    local waiting = emptyStage()
    local fallback = waiting.tasks[1]
    assert(waiting.program.stage == "Wait" and #waiting.tasks == 1 and fallback.action == "Idle"
        and fallback.time == 100 and fallback.x == 0 and fallback.y == 0 and fallback.z == 0,
        "Empty program stages must preserve their transition and queue a 100-tick fallback")
    local nextBrain = {tasks = {}, program = {name = "Test", stage = "Main"}}
    emptyStage(function(zombie) BanditBrain.Update(zombie, nextBrain) end)
    assert(nextBrain.program.stage == "Wait" and nextBrain.tasks[1].time == 100,
        "Empty callbacks must queue their fallback on the replacement brain")
    waiting = emptyStage(function(zombie) BanditBrain.Remove(zombie) end)
    assert(#waiting.tasks == 0 and not npc.data.brain, "Retired NPCs must not receive a fallback")
    assert(#emptyStage(function(zombie) zombie.dead = true end).tasks == 0,
        "Dead NPCs must not receive a fallback")
    assert(#emptyStage(function(zombie) zombie.vehicle = {} end).tasks == 0,
        "NPCs that boarded a vehicle must not receive an on-foot fallback")
    waiting = emptyStage(function(zombie)
        zombie.data.brain.tasks[1] = {action = "Time", time = 200}
    end)
    assert(#waiting.tasks == 1 and waiting.tasks[1].action == "Time",
        "Callbacks that queue their own tasks must not receive an extra fallback")

    waiting = emptyStage()
    fallback = waiting.tasks[1]
    dofile("42.22\\media\\lua\\shared\\ZombieActions\\ZAIdle.lua")
    npc.getCell = function() return {getGridSquare = function() return {} end} end
    npc.getBumpType = function() return "InterruptedAnimation" end
    local processSource = section(updateSource, "local function ProcessTask(", "local function GenerateTask(")
    local processTask = loadWithAliases(processSource .. "\nreturn ProcessTask")
    getCalls, modDataCalls = 0, 0
    processTask(npc, fallback, npc.data)
    for i = 1, 99 do processTask(npc, fallback, npc.data) end
    assert(fallback.state == "WORKING" and fallback.time == 1 and waiting.tasks[1] == fallback,
        "Fallback must remain queued through 99 working ticks despite animation changes")
    processTask(npc, fallback, npc.data)
    assert(fallback.state == "COMPLETED" and fallback.time == 0,
        "Fallback must finish at exactly 100 working ticks")
    processTask(npc, fallback, npc.data)
    assert(#waiting.tasks == 0, "Fallback must be removable after its timer completes")
    assert(getCalls == 0 and modDataCalls == 0, "Fallback processing must reuse supplied mod data")

    local originalActions = ZombieActions
    for _, action in ipairs({"Time", "Move", "Aim"}) do
        npc.data.brain = {tasks = {}, aim = true, moving = true}
        ZombieActions = {[action] = {onStart = function()
            assert(npc.data.brain.aim == (action == "Aim"))
            assert(npc.data.brain.moving == (action == "Move"))
            return true
        end}}
        local task = {action = action}
        processTask(npc, task, npc.data)
        assert(task.state == "WORKING")
    end
    for _, state in ipairs({"WORKING", "COMPLETED"}) do
        local task = {action = "Test", state = state, time = 10}
        local oldBrain = {tasks = {task}}
        local newBrain = {tasks = {{action = "Replacement"}, {action = "Remaining"}}}
        npc.data.brain = oldBrain
        local callback = function()
            npc.data.brain = newBrain
            return true
        end
        ZombieActions = {Test = state == "WORKING" and {onWorking = callback} or {onComplete = callback}}
        processTask(npc, task, npc.data)
        assert(oldBrain.tasks[1] == task and #newBrain.tasks == 1 and newBrain.tasks[1].action == "Remaining",
            "Task removal must use the brain replaced by the action callback")
        npc.data.brain = oldBrain
        callback = function()
            npc.data.brain = nil
            return true
        end
        ZombieActions = {Test = state == "WORKING" and {onWorking = callback} or {onComplete = callback}}
        processTask(npc, task, npc.data)
        assert(oldBrain.tasks[1] == task and not npc.data.brain,
            "Task removal must preserve the existing no-op when the callback removes the brain")
    end
    ZombieActions = originalActions
    assert(getCalls == 0 and modDataCalls == 0, "Task start and removal must not re-fetch mod data")
    npc.dead, npc.vehicle = nil, nil
end

local zombieSource = section(updateSource, "local biteTab = {}", "local function ProcessTask(")
local tickSource = section(updateSource, "local function UpdateCombatSharding(", "local function perf(")

do
    local oldEndurance, oldHealth, oldCombat, oldCollisions =
        ManageEndurance, ManageHealth, ManageCombat, ManageCollisions
    local oldFPS = getAverageFPS
    local fps, fpsReads = 25, 0
    getAverageFPS = function() fpsReads = fpsReads + 1; return fps end
    local shardedGenerate, advanceTick, updateSharding = loadWithAliases(generateSource .. tickSource
        .. "\nreturn GenerateTask, OnCombatTick, UpdateCombatSharding")
    local calls, enduranceCalls, healthCalls, collisionCalls = {}, 0, 0, 0
    ManageEndurance = function() enduranceCalls = enduranceCalls + 1; return {} end
    ManageHealth = function() healthCalls = healthCalls + 1; return {} end
    ManageCollisions = function() collisionCalls = collisionCalls + 1; return {} end
    local phase = 0
    local reactionCalls = 0
    ManageCombat = function(_, data, acquire)
        reactionCalls = reactionCalls + 1
        local id = data.brain.id
        if acquire then
            assert(math.abs(id) % 32 == phase, "Acquisition ran outside its assigned tick")
            calls[id] = (calls[id] or 0) + 1
        end
        return {}
    end
    for tick = 0, 63 do
        phase = tick % 32
        local before = 0
        for _, count in pairs(calls) do before = before + count end
        for id = -32, 31 do
            local queued = {action = "Move"}
            local data = {brain = {id = id, tasks = {queued}}}
            shardedGenerate(npc, data)
            assert(#data.brain.tasks == 1 and data.brain.tasks[1] == queued,
                "Skipped combat must preserve existing tasks without replaying results")
        end
        local after = 0
        for _, count in pairs(calls) do after = after + count end
        assert(after - before == 2, "Each tick must acquire targets for exactly one 32nd of the population")
        advanceTick()
    end
    for id = -32, 31 do
        assert(calls[id] == 2, "Every bandit must acquire once per 32 ticks")
    end
    assert(enduranceCalls == 4096 and healthCalls == 4096 and collisionCalls == 4096
        and reactionCalls == 4096, "Reactions and non-combat handlers must run on every update")
    assert(fpsReads == 0, "Fixed sharding must work from startup without sampling FPS per tick or actor")
    local highPriority = {action = "Bandage"}
    ManageHealth = function() return {highPriority} end
    local data = {brain = {id = 0, tasks = {}}}
    shardedGenerate(npc, data)
    assert(calls[0] == 2 and data.brain.tasks[1] == highPriority,
        "Higher-priority tasks must suppress combat even on its scheduled tick")
    ManageHealth = function() return {} end
    for _, fpsValue in ipairs({60, 30, 29.99, 29, 28, 27.99, 25, 20, 10, 0, -10}) do
        fps = fpsValue
        local beforeReads = fpsReads
        updateSharding()
        assert(fpsReads == beforeReads + 1, "Each minute refresh must read FPS exactly once")
        fps = 60
        calls = {}
        for tick = 0, 31 do
            phase = tick
            ManageCombat = function(_, currentData, acquire)
                local id = currentData.brain.id
                if acquire then
                    assert(math.abs(id) % 32 == phase, "FPS refresh must retain 32 acquisition shards")
                    calls[id] = (calls[id] or 0) + 1
                end
                return {}
            end
            for id = -32, 31 do
                shardedGenerate(npc, {brain = {id = id, tasks = {{action = "Move"}}}})
            end
            advanceTick()
        end
        for id = -32, 31 do
            assert(calls[id] == 1, "Every bandit must acquire once per 32-tick cycle regardless of FPS")
        end
        assert(fpsReads == beforeReads + 1, "Changed FPS must not affect scheduling until the next refresh")
    end
    fps = 0
    updateSharding()
    for tick = 1, 31 do advanceTick() end
    fps = 30
    updateSharding()
    local resizedCalls = 0
    ManageCombat = function(_, currentData, acquire)
        if acquire then
            assert(math.abs(currentData.brain.id) % 32 == 31, "Minute refresh must preserve the current phase")
            resizedCalls = resizedCalls + 1
        end
        return {}
    end
    for id = -32, 31 do
        shardedGenerate(npc, {brain = {id = id, tasks = {{action = "Move"}}}})
    end
    assert(resizedCalls == 2, "Recovered FPS must not disable sharding or reset the current phase")
    getAverageFPS = oldFPS
    ManageEndurance, ManageHealth, ManageCombat, ManageCollisions =
        oldEndurance, oldHealth, oldCombat, oldCollisions
end

local onUpdateSource = section(updateSource, "local function OnBanditUpdate(", "local function OnHitZombie(")

local player = {getX = function() return 0 end, getY = function() return 0 end, getZ = function() return 0 end}
getSpecificPlayer = function() return player end
isServer = function() return false end
isClient = function() return false end
Bandit.Engine = true
BanditCompatibility = {
    IsReanimatedForGrappleOnly = function() return false end,
    IsRagdoll = function() return false end,
}
BanditUtils = {
    GetGameMode = function() return "Singleplayer" end,
    GetZombieID = function() return 1 end,
}
GetBanditClusterData = function() return nil end
LungeState = {instance = function() end}
UpdateZombies, biteTab = loadWithAliases(zombieSource .. "\nreturn UpdateZombies, biteTab")
local onUpdate = loadWithAliases(onUpdateSource .. "\nreturn OnBanditUpdate")

local coordinateCalls, vehicleCalls, banditFlagCalls = 0, 0, 0
local zombie = {
    data = {brain = {inVehicle = true}},
    variables = {},
    getModData = function(self)
        modDataCalls = modDataCalls + 1
        return self.data
    end,
    getX = function() coordinateCalls = coordinateCalls + 1; return 0 end,
    getY = function() coordinateCalls = coordinateCalls + 1; return 0 end,
    getZ = function() coordinateCalls = coordinateCalls + 1; return 0 end,
    getVehicle = function() vehicleCalls = vehicleCalls + 1; return nil end,
    isCrawling = function() return false end,
    isAlive = function() return true end,
    getHealth = function() return 1 end,
    getOutfitName = function() return "Police" end,
    getVariableBoolean = function(self, name)
        if name == "Bandit" then banditFlagCalls = banditFlagCalls + 1 end
        return self.variables[name] or false
    end,
    setVariable = function(self, name, value) self.variables[name] = value end,
    getTarget = function() return nil end,
    getActionStateName = function() return "idle" end,
    isProne = function() return false end,
    isUseless = function() return true end,
    setUseless = function(self, value) self.useless = value end,
    getPrimaryHandItem = function() return nil end,
    getSecondaryHandItem = function() return nil end,
    setNoTeeth = function(self, value) self.noTeeth = value end,
}

getCalls, modDataCalls = 0, 0
local originalZombieID, originalGetPlayer = BanditUtils.GetZombieID, getSpecificPlayer
BanditUtils.GetZombieID = function() error("Update must use the localized zombie ID function") end
getSpecificPlayer = function() error("Update must use the localized player function") end
onUpdate(zombie)
BanditUtils.GetZombieID, getSpecificPlayer = originalZombieID, originalGetPlayer
assert(modDataCalls == 1 and getCalls == 0, "An ordinary zombie update must retrieve mod data once")
assert(zombie.data.brain == nil and zombie.variables.Zombie and not zombie.useless and not zombie.noTeeth)
assert(coordinateCalls == 3 and vehicleCalls == 1,
    "Only zombie targeting may read coordinates; stale brains must retain the vehicle check")
coordinateCalls, vehicleCalls = 0, 0
onUpdate(zombie)
assert(coordinateCalls == 3 and vehicleCalls == 0,
    "Ordinary zombies without a brain must skip vehicle lookup and redundant coordinates")

zombie.data.brain = {tasks = {}}
zombie.data.zid = 7
biteTab[7] = {tick = 16}
zombie.getActionStateName = function() return "bumped" end
zombie.getBumpType = function() return "Bite" end
modDataCalls = 0
UpdateZombies(zombie, zombie.data, 1)
assert(zombie.data.zid == nil and biteTab[7] == nil and zombie.data.brain,
    "Completing a bite must clear its state without removing the brain")
assert(modDataCalls == 0, "Bite completion must reuse supplied mod data")

local queued = {action = "Time", time = 100}
local afterGeneration = {tasks = {queued}}
zombie.data.brain = {tasks = {}, eatBody = true}
zombie.variables.Bandit = true
zombie.getActionStateName = function() return "idle" end
zombie.getVariableString = function() return "Walk" end
zombie.setWalkType = function() end
zombie.setSpeedMod = function() end
zombie.setAnimatingBackwards = function() end
Bandit.ApplyVisuals = function() end
Bandit.SurpressZombieSounds = function() end
BanditCompatibility.GetGameVersion = function() error("Bandit updates must assume Build 42") end
BanditZombie = {CacheLightB = {[1] = {}}}
GetBanditClusterData = function() return {[1] = zombie.data.brain} end
ManageTorch, ManageOnFire, ManageSpeechCooldown = function() end, function() end, function() end
ManageActionState = function() return true end
GenerateTask = function(_, data) data.brain = afterGeneration end
local processed = 0
ProcessTask = function(actor, task, data)
    assert(actor == zombie and data == zombie.data and task == queued,
        "Main update must select the task from the brain replaced during generation")
    processed = processed + 1
end
onUpdate = loadWithAliases(onUpdateSource .. "\nreturn OnBanditUpdate")
getCalls, modDataCalls, coordinateCalls, vehicleCalls, banditFlagCalls = 0, 0, 0, 0, 0
onUpdate(zombie)
assert(processed == 1 and getCalls == 0 and modDataCalls == 1,
    "On-foot bandit updates must select their task without another brain or mod-data lookup")
assert(coordinateCalls == 0 and vehicleCalls == 1 and banditFlagCalls == 1,
    "Stable bandits must read their flag once and skip redundant coordinates")

do
    local oldEndurance, oldHealth, oldCombat, oldCollisions, oldGenerate =
        ManageEndurance, ManageHealth, ManageCombat, ManageCollisions, GenerateTask
    local oldProcessed = processed
    local oldFPS = getAverageFPS
    getAverageFPS = function() return 25 end
    local shardedGenerate, advanceTick, updateSharding = loadWithAliases(generateSource .. tickSource
        .. "\nreturn GenerateTask, OnCombatTick, UpdateCombatSharding")
    updateSharding()
    local combatCalls = 0
    ManageEndurance, ManageHealth, ManageCollisions =
        function() return {} end, function() return {} end, function() return {} end
    ManageCombat = function(_, _, acquire)
        if acquire then combatCalls = combatCalls + 1 end
        return {}
    end
    GenerateTask = shardedGenerate
    zombie.data.brain = {id = 1, tasks = {queued}, eatBody = true}
    processed = 0
    for tick = 1, 32 do
        onUpdate(zombie)
        assert(processed == tick, "Existing tasks must execute on every tick, including skipped combat ticks")
        advanceTick()
    end
    assert(combatCalls == 1, "Main update must acquire only once across 32 ticks")
    ManageEndurance, ManageHealth, ManageCombat, ManageCollisions, GenerateTask =
        oldEndurance, oldHealth, oldCombat, oldCollisions, oldGenerate
    processed = oldProcessed
    getAverageFPS = oldFPS
end

local spawnedBrain = {tasks = {}, eatBody = true}
Bandit.Banditize = function(actor, brain)
    actor.data.brain = brain
    actor.variables.Bandit = true
end
GetBanditClusterData = function() return {[1] = spawnedBrain} end
onUpdate = loadWithAliases(onUpdateSource .. "\nreturn OnBanditUpdate")
zombie.data.brain, zombie.variables.Bandit = nil, false
coordinateCalls, vehicleCalls = 0, 0
onUpdate(zombie)
assert(processed == 2 and zombie.variables.Bandit and coordinateCalls == 0 and vehicleCalls == 0,
    "Cluster conversion must refresh the Bandit flag and run bandit task processing immediately")

local eatReads, eatClears = 0, 0
zombie.getEatBodyTarget = function(self) eatReads = eatReads + 1; return self.eatTarget end
zombie.setEatBodyTarget = function(self, target, force)
    assert(target == nil and force == false)
    eatClears = eatClears + 1
    self.eatTarget = nil
end
zombie.data.brain = {tasks = {}, eatBody = false}
onUpdate(zombie)
assert(eatReads == 1 and eatClears == 0, "Non-cannibals without a body target must not reset it")
zombie.data.brain = {tasks = {}, eatBody = false}
zombie.eatTarget = {}
onUpdate(zombie)
assert(eatReads == 2 and eatClears == 1 and zombie.eatTarget == nil,
    "Non-cannibals must still clear an active eating target")
zombie.data.brain = {tasks = {}, eatBody = true}
zombie.eatTarget = {}
onUpdate(zombie)
assert(eatReads == 2 and eatClears == 1 and zombie.eatTarget,
    "Cannibals must retain their eating target without an extra lookup")
local beforeZombieUpdate = processed

local zombieUpdates = 0
UpdateZombies = function(actor, data)
    assert(not actor.variables.Bandit, "Zombie processing must not run on bandits")
    zombieUpdates = zombieUpdates + 1
    data.brain = nil
end
Bandit.Zombify = function(actor) actor.variables.Bandit = false end
GetBanditClusterData = function() return nil end
onUpdate = loadWithAliases(onUpdateSource .. "\nreturn OnBanditUpdate")
zombie.data.brain, zombie.variables.Bandit = spawnedBrain, true
onUpdate(zombie)
assert(zombieUpdates == 1 and processed == beforeZombieUpdate and not zombie.variables.Bandit and zombie.variables.Zombie,
    "Cluster removal must refresh the flag and take the ordinary-zombie path immediately")

local removedWorld, removedSquare
zombie.getOutfitName = function() return "Naked1" end
zombie.removeFromWorld = function() removedWorld = true end
zombie.removeFromSquare = function() removedSquare = true end
coordinateCalls = 0
onUpdate(zombie)
assert(removedWorld and removedSquare and coordinateCalls == 3 and zombieUpdates == 1,
    "Orphan removal must still read all coordinates for logging and return before zombie processing")

local managerNames = {"ManageEndurance", "ManageHealth", "ManageCombat", "ManageCollisions"}
for winner = 1, #managerNames do
    local invoked = {}
    local generated = {{action = "First"}, {action = "Second"}}
    for index, name in ipairs(managerNames) do
        _G[name] = function()
            invoked[index] = (invoked[index] or 0) + 1
            assert(index <= winner, "Lower-priority managers must not run after tasks are produced")
            return index == winner and generated or {}
        end
    end
    local existing = {action = "Move"}
    npc.data.brain = {id = 0, tasks = {existing}}
    local originalInsert, insertCalls = table.insert, 0
    table.insert = function(...)
        insertCalls = insertCalls + 1
        return originalInsert(...)
    end
    local directGenerate = loadWithAliases(generateSource .. "\nreturn GenerateTask")
    table.insert = originalInsert
    directGenerate(npc, npc.data)
    assert(insertCalls == 2, "Manager results must be appended once, without an intermediate copy")
    assert(#npc.data.brain.tasks == 3 and npc.data.brain.tasks[1] == existing
        and npc.data.brain.tasks[2] == generated[1] and npc.data.brain.tasks[3] == generated[2],
        "Manager priority, task order and existing movement must remain unchanged")
    assert(#generated == 2, "Appending generated tasks must not consume or mutate the manager result")
    for index = 1, winner do
        assert(invoked[index] == 1, "Higher-priority managers must run even with an existing movement task")
    end
end
print("Brain lookup reuse regressions passed")
