require "BanditZombie"

local areEnemies = BanditUtils.AreEnemies
local banditAddTask = Bandit.AddTask
local banditApplyVisuals = Bandit.ApplyVisuals
local banditBanditize = Bandit.Banditize
local banditClearTasks = Bandit.ClearTasks
local banditHasActionTask = Bandit.HasActionTask
local banditHasExpertise = Bandit.HasExpertise
local banditHasKey = Bandit.HasKey
local banditHasMoveTask = Bandit.HasMoveTask
local banditHasTaskType = Bandit.HasTaskType
local banditIsAim = Bandit.IsAim
local banditSay = Bandit.Say
local banditSuppressZombieSounds = Bandit.SurpressZombieSounds
local banditUpdateEndurance = Bandit.UpdateEndurance
local banditUpdateInfection = Bandit.UpdateInfection
local banditZombify = Bandit.Zombify
local brainGet = BanditBrain.Get
local brainHasActionTask = BanditBrain.HasActionTask
local brainHasMoveTask = BanditBrain.HasMoveTask
local brainHasTask = BanditBrain.HasTask
local brainHasTaskType = BanditBrain.HasTaskType
local brainHasTaskTypes = BanditBrain.HasTaskTypes
local brainIsBareHands = BanditBrain.IsBareHands
local brainIsOutOfAmmo = BanditBrain.IsOutOfAmmo
local brainNeedResupplySlot = BanditBrain.NeedResupplySlot
local compatibilityGetGameVersion = BanditCompatibility.GetGameVersion
local compatibilityGetMaxRange = BanditCompatibility.GetMaxRange
local compatibilityInstanceItem = BanditCompatibility.InstanceItem
local compatibilityIsRagdoll = BanditCompatibility.IsRagdoll
local compatibilityIsReanimated = BanditCompatibility.IsReanimatedForGrappleOnly
local compatibilitySplash = BanditCompatibility.Splash
local notifyDoorToggled = BanditNotifications.DoorToggled
local getPlayers = BanditPlayer.GetPlayers
local getPlayerById = BanditPlayer.GetPlayerById
local isGhost = BanditPlayer.IsGhost
local weaponAim = BanditPrograms.Weapon.Aim
local weaponRack = BanditPrograms.Weapon.Rack
local weaponReload = BanditPrograms.Weapon.Reload
local weaponResupply = BanditPrograms.Weapon.Resupply
local weaponShoot = BanditPrograms.Weapon.Shoot
local weaponSwitch = BanditPrograms.Weapon.Switch
local distTo = BanditUtils.DistTo
local getCharacterID = BanditUtils.GetCharacterID
local getGameMode = BanditUtils.GetGameMode
local getMoveTask = BanditUtils.GetMoveTask
local getZombieID = BanditUtils.GetZombieID
local modifyWeapon = BanditUtils.ModifyWeapon
local climbFenceState = ClimbOverFenceState.instance
local climbWindowState = ClimbThroughWindowState.instance
local cardinalFromAngle = IsoDirections.cardinalFromAngle
local getDoubleDoorIndex = IsoDoor.getDoubleDoorIndex
local getGarageDoorIndex = IsoDoor.getGarageDoorIndex
local toggleDoubleDoor = IsoDoor.toggleDoubleDoor
local toggleGarageDoor = IsoDoor.toggleGarageDoor
local newLightSource = IsoLightSource.new
local triggerEvent = LuaEventManager.triggerEvent
local lungeState = LungeState.instance
local zombieIdleState = ZombieIdleState.instance
local getBanditClusterData = GetBanditClusterData
local zombRand = ZombRand
local zombRandFloat = ZombRandFloat
local cellGet = getCell
local specificPlayer = getSpecificPlayer
local timestampMs = getTimestampMs
local isInstanceOf = instanceof
local clientCheck = isClient
local serverCheck = isServer
local sendCommand = sendClientCommand
local mathAbs = math.abs
local mathAtan2 = math.atan2
local mathCos = math.cos
local mathDeg = math.deg
local mathFloor = math.floor
local mathMin = math.min
local mathSin = math.sin
local mathSqrt = math.sqrt
local stringSub = string.sub
local tableInsert = table.insert
local tableRemove = table.remove
local iterIpairs = ipairs
local iterPairs = pairs
local logPrint = print
local toString = tostring
local valueType = type

local combatPhase = 0
local combatShardCount = 32
local combatFPS = nil

local sum1 = 0
local sum2 = 0
local sum3 = 0
local iter1 = 0
local iter2 = 0
local iter3 = 0

local function predicateAll(item)
	return true
end

-- Cache weapon ranges across ticks to avoid repeated item instantiation and range recomputation.
local WeaponRangeCache = {
    melee = {},
    ranged = {}
}
local InvalidWeaponRangeRetry = {
    melee = {},
    ranged = {}
}

local function ReportInvalidWeaponRange(kind, weaponType, retryKey)
    local key = retryKey or toString(weaponType)
    InvalidWeaponRangeRetry[kind][key] = timestampMs() + 10000
    logPrint("[BANDITS][WARN] Cannot determine " .. kind .. " range for weapon " .. toString(weaponType))
end

local function CanRetryWeaponRange(kind, weaponType)
    local retry = InvalidWeaponRangeRetry[kind][toString(weaponType)]
    return not retry or timestampMs() >= retry
end

local function IsValidWeaponRange(range)
    return valueType(range) == "number" and range >= 0 and range < math.huge
end

local function GetAccuracyScopeTier(brain)
    local sight = brain and brain.accuracyBoost or 0
    if sight >= 1 and sight <= 2 then return "x2" end
    if sight > 2 and sight <= 3 then return "x4" end
    if sight > 3 then return "x8" end
    return "none"
end

local function GetMeleeRangeCached(weaponType)
    local cached = WeaponRangeCache.melee[weaponType]
    if cached then return cached end
    if not CanRetryWeaponRange("melee", weaponType) then return nil end
    if valueType(weaponType) ~= "string" or weaponType == "" then
        ReportInvalidWeaponRange("melee", weaponType)
        return nil
    end

    local item = compatibilityInstanceItem(weaponType)
    if not item or not isInstanceOf(item, "HandWeapon") then
        ReportInvalidWeaponRange("melee", weaponType)
        return nil
    end

    local range = item:getMaxRange()
    if not IsValidWeaponRange(range) then
        ReportInvalidWeaponRange("melee", weaponType)
        return nil
    end
    InvalidWeaponRangeRetry.melee[weaponType] = nil
    WeaponRangeCache.melee[weaponType] = range
    return range
end

local function GetRangedRangeCached(weaponType, brain)
    local key = toString(weaponType) .. "|" .. GetAccuracyScopeTier(brain)
    local cached = WeaponRangeCache.ranged[key]
    if cached then return cached end
    if not CanRetryWeaponRange("ranged", key) then return nil end
    if valueType(weaponType) ~= "string" or weaponType == "" then
        ReportInvalidWeaponRange("ranged", weaponType, key)
        return nil
    end

    local item = compatibilityInstanceItem(weaponType)
    if not item or not isInstanceOf(item, "HandWeapon") then
        ReportInvalidWeaponRange("ranged", weaponType, key)
        return nil
    end

    if not IsValidWeaponRange(item:getMaxRange()) then
        ReportInvalidWeaponRange("ranged", weaponType, key)
        return nil
    end
    item = modifyWeapon(item, brain)
    local range = compatibilityGetMaxRange(item)
    if not IsValidWeaponRange(range) then
        ReportInvalidWeaponRange("ranged", weaponType, key)
        return nil
    end
    InvalidWeaponRangeRetry.ranged[key] = nil
    WeaponRangeCache.ranged[key] = range
    return range
end

local function CalcSpottedScore(player, distSq, square)
    

    if not square then return 0 end

    local spottedScore = square:getLightLevel(0)

    if isInstanceOf(player, "IsoPlayer") then
        if player:isRunning() then spottedScore = spottedScore + 0.05 end
        if player:isSprinting() then spottedScore = spottedScore + 0.08 end
        if player:isSneaking() then spottedScore = spottedScore - 0.1 end
    end

    -- distance-based adjustment using squared distance
    -- Keeps the same endpoints as before: +0.65 at distance 0, +0.05 at distance 8.
    if distSq <= 64 then
        spottedScore = spottedScore + (0.65 - (distSq * 0.009375))
    end

    return spottedScore
end

local function IsWindowClose(bandit)
    local bx = mathFloor(bandit:getX())
    local by = mathFloor(bandit:getY())
    local bz = bandit:getZ()
    local cell = cellGet()

    for x=-1, 1 do
        for y=-1, 1 do
            local square = cell:getGridSquare(bx + x, by + y, bz)
            if square then
                local objects = square:getObjects()
                for i = 0, objects:size() - 1 do
                    local object = objects:get(i)
                    if object then
                        if isInstanceOf(object, "IsoWindow") or isInstanceOf(object, "IsoWindowFrame") or isInstanceOf(object, "IsoThumpable") then
                            if object:canClimbThrough(bandit) then
                                return true
                            end
                        end
                    end
                end
            end
        end
    end
end

-- checks if the line of fire is clear from friendlies
local function IsShotClear (shooter, enemy)

    if true then return true end

    local cell = cellGet()

    local x0 = mathFloor(shooter:getX())
    local y0 = mathFloor(shooter:getY())
    local x1 = mathFloor(enemy:getX())
    local y1 = mathFloor(enemy:getY())
    local z = enemy:getZ()

    local dx = mathAbs(x1 - x0)
    local dy = mathAbs(y1 - y0)
    local sx = (x0 < x1) and 1 or -1
    local sy = (y0 < y1) and 1 or -1
    local err = dx - dy

    local cx, cy, cz = x0, y0, z

    local brainShooter = brainGet(shooter)

    local i = 0
    while true do

        -- last iteration
        local list = {}
        if cx == x1 and cy == y1 then
            for x = -2, 2 do
                for y = -2, 2 do
                    tableInsert(list, {x = cx + x, y = cy + y, z=cz})
                end
            end
        else
            tableInsert(list, {x=cx, y=cy, z=cz})
        end

        for _, c in iterPairs(list) do
            local square = cell:getGridSquare(c.x, c.y, c.z)
            if i > 1 and square then

                local chrs = square:getMovingObjects()
                for i=0, chrs:size()-1 do
                    local chr = chrs:get(i)
                    if isInstanceOf(chr, "IsoPlayer") and not (brainShooter.hostile or brainShooter.hostileP) then
                        -- shooter:addLineChatElement("PLAYER IN LINE", 0.8, 0.8, 0.1)
                        return false
                    elseif isInstanceOf(chr, "IsoZombie") then
                        local brainEnemy = brainGet(chr)
                        if not areEnemies(brainEnemy, brainShooter) then
                        -- if brainEnemy and brainEnemy.clan and brainShooter.clan == brainEnemy.clan and (not brainShooter.hostile or brainEnemy.hostile) then
                            -- shooter:addLineChatElement("FRIENDLY IN LINE", 0.8, 0.8, 0.1)
                            return false
                        end
                    end
                end
            end
        end

        if cx == x1 and cy == y1 then break end
        local e2 = 2 * err
        if e2 > -dy then
            err = err - dy
            cx = cx + sx
        end
        if e2 < dx then
            err = err + dx
            cy = cy + sy
        end
        i = i + 1
    end

    return true
end

-- updates bandit torches light
local TorchLightDefs = {
    {d=0, r=2, c={r = 1, g = 0.9, b = 0.8}},
    {d=2, r=4, c={r = 1, g = 0.9, b = 0.8}},
    {d=7, r=8, c={r = 1, g = 0.9, b = 0.8}},
    {d=11, r=12, c={r = 0.8, g = 0.8, b = 0.7}}
}

local function ManageTorch(bandit, brain)
    if not SandboxVars.Bandits.General_CarryTorches then return end
    if not brain.torch then return end

    local zx, zy, zz = mathFloor(bandit:getX()), mathFloor(bandit:getY()), mathFloor(bandit:getZ())
    local vehicle = bandit:getVehicle()
    local cell = cellGet()

    if vehicle then return end
    
    if bandit:isProne() then

        --[[local lightSource = IsoLightSource.new(zx, zy, zz, colors.r, colors.g, colors.b, 2, 20)
        if lightSource then
            getCell():addLamppost(lightSource)
        end]]
    else
        local theta = bandit:getDirectionAngle() * 0.0174533

        for _, ld in iterIpairs(TorchLightDefs) do
            local lx = mathFloor(zx + (ld.d * mathCos(theta)) + 0.5)
            local ly = mathFloor(zy + (ld.d * mathSin(theta)) + 0.5)
            local lz = zz

            local ls = cell:getLightSourceAt(lx, ly, lz)
            if not ls then
                local ls = newLightSource(lx, ly, lz, ld.c.r, ld.c.g, ld.c.b, ld.r, 1)
                if ls then
                    cell:addLamppost(ls)
                    --print("Added light source at: " .. lx .. ", " .. ly .. ", " .. lz)
                end
            else
                --print ("Light source already exists at: " .. lx .. ", " .. ly .. ", " .. lz)
                cell:removeLamppost(ls)
            end
        end
    end
end

-- update bandit chainsaw sound
local function ManageChainsaw(bandit)
    if bandit:isPrimaryEquipped("AuthenticZClothing.Chainsaw") then
        local emitter = bandit:getEmitter()
        if not emitter:isPlaying("ChainsawIdle") then
            bandit:playSound("ChainsawIdle")
        end
    end
end

-- updates bandit being on fire
local function ManageOnFire(bandit)
    if bandit:isOnFire() then
        if not banditHasTaskType(bandit, "Die") then
            banditClearTasks(bandit)
            banditAddTask(bandit, {action="Die", lock=true, anim="Die", fire=true, time=250})
        end
        return
    end

    --[[
    local cell = bandit:getCell()
    local bx, by, bz = bandit:getX(), bandit:getY(), bandit:getZ()

    if Bandit.HasActionTask(bandit) then return end

    for x = -2, 2 do
        for y = -2, 2 do
            local testSquare = cell:getGridSquare(bx + x, by + y, bz)
            if testSquare and testSquare:haveFire() then
                Bandit.ClearTasks(bandit)
                Bandit.AddTask(bandit, {action="Time", anim="Cough", time=200})
                return
            end
        end
    end
    ]]
end

-- reduces cooldown for bandit speech
local function ManageSpeechCooldown(brain)
    if brain.speech and brain.speech > 0 then
        brain.speech = brain.speech - 0.01
        if brain.speech < 0 then brain.speech = 0 end
        -- BanditBrain.Update(bandit, brain)
    end
end

local ClearTaskActionStates = {
    ["getup"] = true,
    ["getup-fromonback"] = true,
    ["getup-fromonfront"] = true,
    ["getup-fromsitting"] = true,
    ["staggerback"] = true,
    ["staggerback-knockeddown"] = true,
    ["onground"] = true,
    ["onground-ragdoll"] = true,
    ["onground-breathing"] = true,
    ["falldown"] = true,
    ["falldown-headleft"] = true,
    ["falldown-headleft-ragdoll"] = true,
    ["falldown-headright"] = true,
    ["falldown-headright-ragdoll"] = true,
    ["falldown-tophead"] = true,
    ["falldown-tophead-ragdoll"] = true,
    ["falldown-knifedead"] = true,
    ["falldown-knifedead-ragdoll"] = true,
    ["falldown-onknees"] = true,
    ["falldown-onknees-ragdoll"] = true,
    ["falldown-ragdoll"] = true,
    ["falldown-speardeath1"] = true,
    ["falldown-speardeath1-ragdoll"] = true,
    ["falldown-speardeath2"] = true,
    ["falldown-speardeath2-ragdoll"] = true,
    ["falldown-uppercut"] = true,
    ["falldown-uppercut-ragdoll"] = true,
    ["hitreaction"] = true,
    ["hitreaction-fencewindow"] = true,
    ["hitreaction-fencewindow-ragdoll"] = true,
    ["hitreaction-gettingup"] = true,
    ["hitreaction-hit"] = true,
    ["hitreaction-onfloor"] = true,
    ["hitreaction-ragdoll"] = true,
    ["hitreaction-shothead-bwd"] = true,
    ["hitreaction-shothead-bwd-ragdoll"] = true,
    ["hitreaction-shothead-fwd"] = true,
    ["hitreaction-shothead-fwd-ragdoll"] = true,
    ["hitreaction-shothead-fwd02"] = true,
    ["hitreaction-shothead-fwd02-ragdoll"] = true,
    ["knockeddown-headleft"] = true,
    ["knockeddown-headright"] = true,
    ["knockeddown-headtop"] = true,
    ["knockeddown-shotchestl"] = true,
    ["knockeddown-shotchestr"] = true,
    ["knockeddown-shotlegl"] = true,
    ["knockeddown-shotlegr"] = true,
    ["knockeddown-shotshoulderl"] = true,
    ["knockeddown-shotshoulderr"] = true,
    ["knockeddown-uppercut"] = true,
    ["staggerback-knockeddown-frombehind"] = true,
    ["staggerback-knockeddown-ragdoll"] = true,
    ["staggerback-ragdoll"] = true,
    ["vehiclecollision-bumped"] = true,
    ["vehiclecollision-falldown"] = true,
    ["vehiclecollision-onground"] = true,
    ["vehiclecollision-onground-dead"] = true,
    ["vehiclecollision-ragdoll"] = true,
    ["vehiclecollision-staggerback"] = true,
}

-- applies tweaks based on bandit action state
local function ManageActionState(bandit, modData)
    local asn = bandit:getActionStateName()
    

    -- Keep this branch allocation-free; it's called from OnZombieUpdate.
    if asn == "turnalerted" then
        bandit:changeState(zombieIdleState())
        bandit:clearAggroList()
        bandit:setTarget(nil)
        return true
    elseif asn =="thump" then
        bandit:changeState(zombieIdleState())
    elseif asn == "lunge" then
        bandit:setUseless(true)
        bandit:clearAggroList()
        bandit:setTarget(nil)
        return true
    elseif asn == "vehiclecollision-bumped" then
        -- Native collision checks can leave this flag set after contact ends.
        if bandit:getStateEventDelayTimer() <= 0 then
            bandit:setVehicleCollision(false)
        end
        banditClearTasks(bandit)
        return false
    elseif ClearTaskActionStates[asn] then
        banditClearTasks(bandit)
        return false
    end

    -- Default behavior (for undefined states)
    bandit:setTarget(nil)

    local brain = modData.brain
    bandit:setUseless(getGameMode() ~= "Multiplayer" or (brain and brain.stationary))

    return true
end

-- manages endurance regain tasks 
local function ManageEndurance(bandit, modData)

    if not SandboxVars.Bandits.General_LimitedEndurance then
        return {}
    end

    local brain = modData.brain
    if brain.endurance > 0 or brainHasActionTask(brain) then
        return {}
    end

    brain.endurance = 1

    local exhaustionTasks = {}
    local exhaustionTask = { action = "Time", anim = "Exhausted", time = 200, lock = true }

    for i = 1, 5 do
        exhaustionTasks[i] = exhaustionTask
    end

    return exhaustionTasks
end

-- manages tasks related to bandit health
local function ManageHealth(bandit, modData)
    local tasks = {}

    if SandboxVars.Bandits.General_BleedOut then
        local healing = false
        local health = bandit:getHealth()
        if health < 0.7 then
            local zx, zy = bandit:getX(), bandit:getY()

            -- purely visual so random allowed
            if zombRand(16) == 0 then
                local bx = zx - 0.5 + zombRandFloat(0.1, 0.9)
                local by = zy - 0.5 + zombRandFloat(0.1, 0.9)
                
                local chunk = bandit:getChunk()
                if chunk then 
                    chunk:addBloodSplat(bx, by, 0, zombRand(20))
                end

            end
            bandit:setHealth(health - 0.00005)
        end
    end

    if SandboxVars.Bandits.General_Infection then
        local brain = modData.brain
        if brain.infection and brain.infection > 0 then
            -- print ("INFECTION: " .. brain.infection)
            banditUpdateInfection(bandit, 0.001)
            if brain.infection >= 100 then
                banditClearTasks(bandit)
                local task = {action="Zombify", anim="Faint", lock=true, time=200}
                tableInsert(tasks, task)
            end
        end
    end
    return tasks
end

local function RemoveWindowFromPathing (bandit, square)
    if true then return end
    -- will need to unset for windows and windowframes too
    local recalc = false
    local objects = square:getObjects()
    for i = 0, objects:size() - 1 do
        local object = objects:get(i)
        local properties = object:getProperties()

        if properties then
            if properties:has(IsoFlagType.canPathN) then
                properties:unset(IsoFlagType.canPathN)
                recalc = true
            end
            if properties:has(IsoFlagType.canPathW) then
                properties:unset(IsoFlagType.canPathW)
                recalc = true
            end

            -- properties:unset(IsoFlagType.WindowN)
            -- properties:unset(IsoFlagType.WindowW)
        end
    end

    if recalc then
        square:RecalcProperties()
        square:RecalcAllWithNeighbours(true)
        if compatibilityGetGameVersion() >= 42 then
            square:setSquareChanged()
        end
    end
end



-- manages collisions with doors, windows, fences and other objects
local function ManageCollisions(bandit, modData)
    local tasks = {}

    local brain = modData.brain
    local task
    if brain and #brain.tasks > 0 then
        task = brain.tasks[1]
    end
    if not task then return tasks end
    if not (task.action == "Move" or task.action == "GoTo") then return tasks end

    local collided = bandit:isCollidedWithDoor() or bandit:isCollidedThisFrame() or bandit:isCollided()
    if not collided then return tasks end

    local square = bandit:getCurrentSquare()
    if not square then return tasks end

    -- west and north objects are ont the same square, east is x+1, south is y+1

    local bx = mathFloor(bandit:getX())
    local by = mathFloor(bandit:getY())
    local bz = bandit:getZ()
    local cell = cellGet()

    local fd = bandit:getForwardDirection()
    fd:setLength(1)
    local dx = mathFloor(fd:getX() + 0.5)
    local dy = mathFloor(fd:getY() + 0.5)
    local weapons = brain.weapons
    
    for offset = 0, 1 do
        local sx = bx + offset * dx
        local sy = by + offset * dy
        local square = cell:getGridSquare(sx, sy, bz)
        if square then

            local objects = square:getObjects()
            for i = 0, objects:size() - 1 do
                local object = objects:get(i)
                if object then
                    local properties = object:getProperties()

                    if properties then


                        -- WINDOW COLLISIONS
                        if isInstanceOf(object, "IsoWindow") then
                                
                            if bandit:isFacingObject(object, 0.5) then
                                
                                if object:isBarricaded() then
                                    if brain.hostile then
                                        local barricade = object:getBarricadeOnSameSquare()
                                        if not barricade then barricade = object:getBarricadeOnOppositeSquare() end
                                        local fx, fy
                                        if barricade then
                                            if properties:has(IsoFlagType.WindowN) then
                                                fx = barricade:getX()
                                                fy = barricade:getY() - 0.5
                                            else
                                                fx = barricade:getX() - 0.5
                                                fy = barricade:getY()
                                            end

                                        else
                                            barricade = object:getBarricadeOnOppositeSquare()
                                            if properties:has(IsoFlagType.WindowN) then
                                                fx = barricade:getX()
                                                fy = barricade:getY() + 0.5
                                            else
                                                fx = barricade:getX() + 0.5
                                                fy = barricade:getY()
                                            end
                                        end

                                        if SandboxVars.Bandits.General_RemoveBarricade and banditHasExpertise(bandit, Bandit.Expertise.Breaker) then
                                            if barricade:isMetal() or barricade:isMetalBar() then
                                                if not bandit:isPrimaryEquipped("Bandits.PropaneTorch") then
                                                    if not brainHasActionTask(brain) then
                                                        local stasks = weaponSwitch(bandit, "Bandits.PropaneTorch")
                                                        for _, t in iterPairs(stasks) do tableInsert(tasks, t) end
                                                    end
                                                end
                                                if not brainHasTaskType(brain, "UnbarricadeMetal") then
                                                    local task = {action="UnbarricadeMetal", anim="BlowtorchHigh", time=500, fx=fx, fy=fy, x=object:getSquare():getX(), y=object:getSquare():getY(), z=object:getSquare():getZ(), idx=object:getObjectIndex()}
                                                    tableInsert(tasks, task)
                                                end
                                                return tasks
                                            else
                                                anim = "RemoveBarricadeCrowbarMid"
                                                local planks = barricade:getNumPlanks()
                                                if planks == 2 or planks == 4 then
                                                    anim = "RemoveBarricadeCrowbarHigh"
                                                end
                                                if not bandit:isPrimaryEquipped("Base.Crowbar") then
                                                    if not brainHasActionTask(brain) then
                                                        local stasks = weaponSwitch(bandit, "Base.Crowbar")
                                                        for _, t in iterPairs(stasks) do tableInsert(tasks, t) end
                                                    end
                                                end
                                                if not brainHasTaskType(brain, "Unbarricade") then
                                                    local task = {action="Unbarricade", anim=anim, time=300, fx=fx, fy=fy, x=object:getSquare():getX(), y=object:getSquare():getY(), z=object:getSquare():getZ(), idx=object:getObjectIndex()}
                                                    tableInsert(tasks, task)
                                                end
                                                return tasks
                                            end
                                        else
                                            if not bandit:isPrimaryEquipped(weapons.melee) then
                                                if not brainHasActionTask(brain) then
                                                    local stasks = weaponSwitch(bandit, weapons.melee)
                                                    for _, t in iterPairs(stasks) do tableInsert(tasks, t) end
                                                end
                                            end
                                            if not brainHasTaskType(brain, "Destroy") then
                                                banditClearTasks(bandit)
                                                local task = {action="Destroy", anim="FrontKick", x=object:getSquare():getX(), y=object:getSquare():getY(), z=object:getSquare():getZ(), idx=object:getObjectIndex()}
                                                tableInsert(tasks, task)
                                            end
                                            return tasks
                                        end
                                    else
                                        RemoveWindowFromPathing(bandit, square)
                                    end

                                elseif not object:IsOpen() and not object:isSmashed() and not brainHasTaskType(brain, "SmashWindow") then
                                    if SandboxVars.Bandits.General_SmashWindow and (brain.hostile or brain.demolish) then
                                        local task = {action="SmashWindow", anim="WindowSmash", x=object:getSquare():getX(), y=object:getSquare():getY(), z=object:getSquare():getZ()}
                                        tableInsert(tasks, task)
                                        return tasks
                                    elseif not object:isPermaLocked() and not brainHasTaskType(brain, "OpenWindow") then
                                        local task = {action="OpenWindow", anim="WindowOpen", x=object:getSquare():getX(), y=object:getSquare():getY(), z=object:getSquare():getZ()}
                                        tableInsert(tasks, task)
                                        return tasks
                                    end

                                elseif object:canClimbThrough(bandit) then
                                    climbWindowState():setParams(bandit, object)
                                    bandit:changeState(climbWindowState())
                                    bandit:setBumpType("ClimbWindow")
                                    --[[local task = {action="ClimbFence", anim="ClimbWindow", lock=true}
                                    table.insert(tasks, task)]]
                                    return tasks      
                                end
                            end
                        end

                        -- DOOR COLLISIONS
                        local isDoor = isInstanceOf(object, "IsoDoor")
                        local isThumpable = not isDoor and isInstanceOf(object, "IsoThumpable")
                        if isDoor or (isThumpable and object:isDoor() == true) then
                            if bandit:isFacingObject(object, 0.5) then

                                if object:isBarricaded() then
                                    local barricade = object:getBarricadeOnSameSquare()
                                    local fx, fy
                                    if barricade then
                                        if properties:has(IsoFlagType.doorN) then
                                            fx = barricade:getX()
                                            fy = barricade:getY() - 1
                                        else
                                            fx = barricade:getX() - 1
                                            fy = barricade:getY()
                                        end

                                    else
                                        barricade = object:getBarricadeOnOppositeSquare()
                                        if properties:has(IsoFlagType.doorN) then
                                            fx = barricade:getX()
                                            fy = barricade:getY() + 1
                                        else
                                            fx = barricade:getX() + 1
                                            fy = barricade:getY()
                                        end
                                    end
                                    local sameSide = barricade:getSquare():getX() == bandit:getSquare():getX() and barricade:getSquare():getY() == bandit:getSquare():getY()

                                    if SandboxVars.Bandits.General_RemoveBarricade and banditHasExpertise(bandit, Bandit.Expertise.Breaker) and sameSide then
                                        anim = "RemoveBarricadeCrowbarMid"
                                        local planks = barricade:getNumPlanks()
                                        if planks == 2 or planks == 4 then
                                            anim = "RemoveBarricadeCrowbarHigh"
                                        end
                                        if not bandit:isPrimaryEquipped("Base.Crowbar") then
                                            if not brainHasActionTask(brain) then
                                                local stasks = weaponSwitch(bandit, "Base.Crowbar")
                                                for _, t in iterPairs(stasks) do tableInsert(tasks, t) end
                                            end
                                        end
                                        banditSay(bandit, "BREACH")
                                        if not brainHasTaskType(brain, "Unbarricade") then
                                            local task = {action="Unbarricade", anim=anim, time=300, fx=fx, fy=fy, x=object:getSquare():getX(), y=object:getSquare():getY(), z=object:getSquare():getZ(), idx=object:getObjectIndex()}
                                            tableInsert(tasks, task)
                                        end
                                        return tasks
                                    else
                                        if not bandit:isPrimaryEquipped(weapons.melee) then
                                            if not brainHasActionTask(brain) then
                                                local stasks = weaponSwitch(bandit, weapons.melee)
                                                for _, t in iterPairs(stasks) do tableInsert(tasks, t) end
                                            end
                                        end
                                        banditSay(bandit, "BREACH")
                                        if not brainHasTaskType(brain, "Destroy") then
                                            banditClearTasks(bandit)
                                            local task = {action="Destroy", anim="FrontKick", x=object:getSquare():getX(), y=object:getSquare():getY(), z=object:getSquare():getZ(), idx=object:getObjectIndex()}
                                            tableInsert(tasks, task)
                                        end
                                        return tasks
                                    end

                                elseif not object:IsOpen() then
                                    
                                    local doubleDoorIndex = getDoubleDoorIndex(object)
                                    local garageDoorIndex = -1
                                    if doubleDoorIndex < 0 then
                                        garageDoorIndex = getGarageDoorIndex(object)
                                    end
                                    local blocked, lockedByKey
                                    local hasKey = false
                                    if doubleDoorIndex > -1 then
                                        blocked = object:isLocked() or object:isLockedByKey() or object:isObstructed()
                                        if blocked then hasKey = banditHasKey(bandit, object) end
                                    elseif garageDoorIndex > -1 then
                                        -- Garage keys also select the normal-door branch.
                                        hasKey = banditHasKey(bandit, object)
                                    else
                                        lockedByKey = object:isLockedByKey()
                                        blocked = ((object:isLocked() or lockedByKey) and not object:isHoppable()
                                            and (not bandit:getCurrentSquare():getRoom() or properties:has("forceLocked")))
                                            or object:isObstructed()
                                        if blocked or lockedByKey then hasKey = banditHasKey(bandit, object) end
                                    end
                                    if doubleDoorIndex > -1 then

                                        if not hasKey and blocked then
                                            if bandit:isPrimaryEquipped(weapons.melee) then
                                                if not brainHasTaskType(brain, "Destroy") then
                                                    banditClearTasks(bandit)
                                                    local task = {action="Destroy", anim="FrontKick", x=object:getSquare():getX(), y=object:getSquare():getY(), z=object:getSquare():getZ(), idx=object:getObjectIndex()}
                                                    tableInsert(tasks, task)
                                                end
                                                return tasks
                                            else
                                                if not brainHasActionTask(brain) then
                                                    local stasks = weaponSwitch(bandit, weapons.melee)
                                                    for _, t in iterPairs(stasks) do tableInsert(tasks, t) end
                                                    return tasks
                                                end
                                            end
                                        else
                                            toggleDoubleDoor(object, true)
                                            notifyDoorToggled(bandit, object, true)
                                            local doorSound = properties:has("DoorSound") and properties:get("DoorSound") or "WoodDoor"
                                            doorSound = doorSound .. "Open"
                                            bandit:playSound(doorSound)
                                        end

                                    elseif not hasKey and garageDoorIndex > -1 then
                                    
                                        local exterior = bandit:getCurrentSquare():has(IsoFlagType.exterior)
                                        if brain.hostile and (object:isLocked() or object:isLockedByKey() or object:getModData().CustomLock or object:isObstructed()) then
                                            if bandit:isPrimaryEquipped(weapons.melee) then
                                                banditSay(bandit, "BREACH")
                                                if not brainHasTaskType(brain, "Destroy") then
                                                    banditClearTasks(bandit)
                                                    local task = {action="Destroy", anim="FrontKick", x=object:getSquare():getX(), y=object:getSquare():getY(), z=object:getSquare():getZ(), idx=object:getObjectIndex()}
                                                    tableInsert(tasks, task)
                                                end
                                                return tasks
                                            else
                                                if not brainHasActionTask(brain) then
                                                    local stasks = weaponSwitch(bandit, weapons.melee)
                                                    for _, t in iterPairs(stasks) do tableInsert(tasks, t) end
                                                    return tasks
                                                end
                                            end
                                        else
                                            toggleGarageDoor(object, true)
                                            notifyDoorToggled(bandit, object, true)
                                            local doorSound = properties:has("DoorSound") and properties:get("DoorSound") or "WoodDoor"
                                            doorSound = doorSound .. "Open"
                                            bandit:playSound(doorSound)
                                        end
                                    else

                                        -- door locks are complicated... 
                                        if not hasKey and blocked then
                                            if bandit:isPrimaryEquipped(weapons.melee) then
                                                banditSay(bandit, "BREACH")
                                                if not brainHasTaskType(brain, "Unbarricade") and not brainHasTaskType(brain, "Destroy") then
                                                    banditClearTasks(bandit)
                                                    local task = {action="Destroy", anim="FrontKick", x=object:getSquare():getX(), y=object:getSquare():getY(), z=object:getSquare():getZ(), idx=object:getObjectIndex()}
                                                    tableInsert(tasks, task)
                                                end
                                                return tasks
                                            else
                                                if not brainHasActionTask(brain) then
                                                    local stasks = weaponSwitch(bandit, weapons.melee)
                                                    for _, t in iterPairs(stasks) do tableInsert(tasks, t) end
                                                    return tasks
                                                end
                                            end
                                        else
                                            if garageDoorIndex > -1 then lockedByKey = object:isLockedByKey() end
                                            if hasKey and lockedByKey then
                                                object:setLockedByKey(false)
                                                local unlockSound = properties:has("DoorSound") and properties:get("DoorSound") .. "Unlock" or "UnlockDoor"
                                                bandit:playSound(unlockSound)
                                            end

                                            object:DirtySlice()
                                            IsoGridSquare.RecalcLightTime = -1.0
                                            square:InvalidateSpecialObjectPaths()
                                            object:ToggleDoorSilent()
                                            square:RecalcProperties()
                                            square:RecalcAllWithNeighbours(true)
                                            square:setSquareChanged()
                                            object:syncIsoObject(false, 1, nil, nil)
                                            triggerEvent("OnContainerUpdate")
                                            if compatibilityGetGameVersion() >= 42 then
                                                object:invalidateRenderChunkLevel(FBORenderChunk.DIRTY_OBJECT_MODIFY)
                                            end
                                            notifyDoorToggled(bandit, object, true)

                                            local doorSound = properties:has("DoorSound") and properties:get("DoorSound") or "WoodDoor"
                                            doorSound = doorSound .. "Open"
                                            bandit:playSound(doorSound)
                                            return tasks
                                        end
                                    end
                                end
                            else
                                bandit:faceThisObject(object)
                            end
                        end

                        -- LOW FENCE COLLISION
                        local lowFence = properties:get("FenceTypeLow")
                        if lowFence and object:isHoppable() then
                            if bandit:isFacingObject(object, 0.5) then
                                bandit:changeState(climbFenceState())
                                bandit:setBumpType("ClimbFenceEnd")
                                

                            
                            else
                                bandit:faceThisObject(object)
                            end
                            return tasks
                        end
                        

                        -- TALL FENCE COLLISION
                        local tallFence = properties:get("FenceTypeHigh")
                        if tallFence or object:isTallHoppable() then
                            bandit:setCollidable(false)
                            if bandit:isFacingObject(object, 0.5) then
                                bandit:setBumpType("ClimbFenceTall")
                            else
                                bandit:faceThisObject(object)
                            end
                            return tasks
                        end

                        -- THUMPABLE COLLISIONS
                        if SandboxVars.Bandits.General_DestroyThumpable and isThumpable and not lowFence and brain.hostile then
                            local isWallTo = bandit:getSquare():isSomethingTo(object:getSquare())
                            if not isWallTo then
                                if bandit:isPrimaryEquipped(weapons.melee) then
                                    banditClearTasks(bandit)
                                    local task = {action="Destroy", anim="FrontKick", x=object:getSquare():getX(), y=object:getSquare():getY(), z=object:getSquare():getZ(), soundEnd=object:getThumpSound()}
                                    tableInsert(tasks, task)
                                else
                                    if not brainHasActionTask(brain) then
                                        local stasks = weaponSwitch(bandit, weapons.melee)
                                        for _, t in iterPairs(stasks) do tableInsert(tasks, t) end
                                        return tasks
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    return tasks
end

local function CountNearbyFriendlies(zx, zy, maxDistAllowed, friendlies, friendliesBwd, combat, enemies, enemiesBwd, spatialIndex, cellSize)
    if (combat and friendliesBwd >= enemiesBwd) or (not combat and friendlies >= enemies - 1) then
        return friendlies, friendliesBwd
    end
    local friendlyList = BanditZombie.CacheLightFriendly
    local searchRadius = mathMin(5.2, maxDistAllowed)
    local minX, maxX = mathFloor((zx - searchRadius) / cellSize), mathFloor((zx + searchRadius) / cellSize)
    local minY, maxY = mathFloor((zy - searchRadius) / cellSize), mathFloor((zy + searchRadius) / cellSize)
    for kind = 1, 2 do
        local grid = kind == 1 and spatialIndex.zombies or spatialIndex.bandits
        for cellX = minX, maxX do
            local column = grid[cellX]
            if column then
                for cellY = minY, maxY do
                    local bucket = column[cellY]
                    if bucket then
                        for id, friendly in iterPairs(bucket.entries) do
                            if friendlyList[id] and friendly.brain and not friendly.brain.hostile then
                                local dx = zx - friendly.x
                                local dy = zy - friendly.y
                                if mathAbs(dx) + mathAbs(dy) < maxDistAllowed then
                                    local distSq = dx * dx + dy * dy
                                    if distSq < 27.04 then
                                        friendlies = friendlies + 1
                                        if distSq < 5.76 then
                                            friendliesBwd = friendliesBwd + 1
                                        end
                                        if (combat and friendliesBwd >= enemiesBwd) or (not combat and friendlies >= enemies - 1) then
                                            return friendlies, friendliesBwd
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return friendlies, friendliesBwd
end

local function GetEscapeTask(bandit, brain, zx, zy, zz, potentialEnemyList, escapeDistSq)
    local sx, sy = 0, 0
    local closestDistSq = math.huge
    local closestDX, closestDY = 0, 0
    local threatCount = 0

    for id, enemyLight in iterPairs(potentialEnemyList) do
        local dx = zx - enemyLight.x
        local dy = zy - enemyLight.y
        local distSq = dx*dx + dy*dy

        if distSq > 0.01 and distSq < escapeDistSq
            and areEnemies(enemyLight.brain, brain) then

            threatCount = threatCount + 1

            if distSq < closestDistSq then
                closestDistSq = distSq
                closestDX = dx
                closestDY = dy
            end

            local dist = mathSqrt(distSq)
            dx = dx / dist
            dy = dy / dist

            local weight = 1 / distSq
            sx = sx + dx * weight
            sy = sy + dy * weight
        end
    end

    -- Perpendicular bias prevents cancellation in symmetric crowds.
    if threatCount > 0 then
        local perpX = -sy
        local perpY = sx
        sx = sx + perpX * 0.25
        sy = sy + perpY * 0.25
    end

    local mag = mathSqrt(sx*sx + sy*sy)
    if mag < 0.001 then
        if closestDistSq < math.huge then
            local dist = mathSqrt(closestDistSq)
            sx = closestDX / dist
            sy = closestDY / dist
        else
            local angle = zombRandFloat(0, math.pi * 2)
            sx = mathCos(angle)
            sy = mathSin(angle)
        end
    else
        sx = sx / mag
        sy = sy / mag
    end

    if brain.escapeX and brain.escapeY then
        sx = sx * 0.7 + brain.escapeX * 0.3
        sy = sy * 0.7 + brain.escapeY * 0.3

        local smag = mathSqrt(sx*sx + sy*sy)
        if smag > 0 then
            sx = sx / smag
            sy = sy / smag
        end
    end

    brain.escapeX = sx
    brain.escapeY = sy

    local baseDist = 6
    local scale = mathMin(threatCount, 5) * 1.5
    local runDist = baseDist + scale
    local nbx = zx + sx * runDist
    local nby = zy + sy * runDist
    local nbz = zz

    banditClearTasks(bandit)
    local task = getMoveTask(0.01, nbx, nby, nbz, "Run", 12, false)
    task.time = 140 + threatCount * 30
    task.backwards = false
    return task
end

-- manages melee and weapon combat
local function ValidateCombatTarget(bandit, brain, enemy, isPlayer, zx, zy, zz, banditSquare)
    if not enemy or not enemy:isAlive() then return end
    if isPlayer then
        if not (brain.hostile or brain.hostileP) or isGhost(enemy) or enemy:isBehind(bandit) then return end
        if mathAbs(zz - enemy:getZ()) >= 2.5 then return end
    else
        local id = brain.combatTargetId
        local candidates = not brain.hostile and not brain.hostileP and not brain.loyal
            and BanditZombie.CacheLightThreat or BanditZombie.CacheLight
        if not candidates[id] or enemy:getHealth() <= 0 then return end
    end
    local dx, dy = zx - enemy:getX(), zy - enemy:getY()
    local distSq = dx * dx + dy * dy
    if distSq >= 1600 or (not isPlayer and mathAbs(dx) + mathAbs(dy) >= (brain.weaponsHold and 2 or 57)) then return end
    if not isPlayer and not areEnemies(brainGet(enemy), brain) then return end
    local enemySquare = enemy:getSquare()
    if not enemySquare or not bandit:CanSee(enemy) or banditSquare:isSomethingTo(enemySquare) then return end
    if CalcSpottedScore(enemy, distSq, enemySquare) <= 0.49 then return end
    return distSq
end

-- Acquisition and crowd assessment run only on the bandit's scheduled shard.
local function AcquireCombatTarget(bandit, brain, zx, zy, zz, banditSquare, enemyCharacter, bestDistSq)
    local retainTarget = enemyCharacter ~= nil
    local friendlies, friendliesBwd, enemies, enemiesBwd = 0, 0, 0, 0
    local bwdDistSq = 2.8 * 2.8
    if not retainTarget and (brain.hostile or brain.hostileP) then
        local playerList = getPlayers()
        for i = 0, playerList:size() - 1 do
            local player = playerList:get(i)
            if player and player:isAlive() and isInstanceOf(player, "IsoPlayer") and not isGhost(player)
                and not player:isBehind(bandit) then
                local dx, dy = zx - player:getX(), zy - player:getY()
                local distSq = dx * dx + dy * dy
                if distSq < bestDistSq and mathAbs(zz - player:getZ()) < 2.5 then
                    local playerSquare = player:getSquare()
                    if playerSquare and bandit:CanSee(player) and not banditSquare:isSomethingTo(playerSquare)
                        and CalcSpottedScore(player, distSq, playerSquare) > 0.49 then
                        enemyCharacter, bestDistSq = player, distSq
                    end
                end
            end
        end
    end
    local candidates = not brain.hostile and not brain.hostileP and not brain.loyal
        and BanditZombie.CacheLightThreat or BanditZombie.CacheLight
    local maxDistAllowed = brain.weaponsHold and 2 or 57
    local radius = brain.weaponsHold and 2 or 40
    local index, cellSize = BanditZombie.GetSpatialIndex()
    local minX, maxX = mathFloor((zx - radius) / cellSize), mathFloor((zx + radius) / cellSize)
    local minY, maxY = mathFloor((zy - radius) / cellSize), mathFloor((zy + radius) / cellSize)
    for kind = 1, 2 do
        local grid = kind == 1 and index.zombies or index.bandits
        for cellX = minX, maxX do
            local column = grid[cellX]
            if column then
                for cellY = minY, maxY do
                    local bucket = column[cellY]
                    if bucket then
                        for id, light in iterPairs(bucket.entries) do
                            if candidates[id] then
                                local dx, dy = zx - light.x, zy - light.y
                                if mathAbs(dx) + mathAbs(dy) < maxDistAllowed then
                                    if areEnemies(light.brain, brain) then
                                        local enemy = BanditZombie.Cache[id]
                                        if enemy then
                                            dx, dy = zx - enemy:getX(), zy - enemy:getY()
                                            local distSq = dx * dx + dy * dy
                                            if enemy:isAlive() and enemy:getHealth() > 0
                                                and ((not retainTarget and distSq < bestDistSq) or distSq < 100)
                                                and bandit:CanSee(enemy) then
                                                local enemySquare = enemy:getSquare()
                                                if enemySquare and not banditSquare:isSomethingTo(enemySquare)
                                                    and CalcSpottedScore(enemy, distSq, enemySquare) > 0.49 then
                                                    if distSq < 100 and not enemy:isProne() then
                                                        enemies = enemies + 1
                                                        if distSq < bwdDistSq then enemiesBwd = enemiesBwd + 1 end
                                                    end
                                                    if not retainTarget and distSq < bestDistSq then
                                                        enemyCharacter, bestDistSq = enemy, distSq
                                                    end
                                                end
                                            end
                                        end
                                    else
                                        local distSq = dx * dx + dy * dy
                                        if distSq < 27.04 then
                                            friendlies = friendlies + 1
                                            if distSq < 5.76 then friendliesBwd = friendliesBwd + 1 end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return enemyCharacter, bestDistSq, friendlies, friendliesBwd, enemies, enemiesBwd, index, cellSize
end

local function ManageCombat(bandit, modData, acquire)

    if bandit:isCrawling() then return {} end 
    local currentBrain = modData.brain
    if not currentBrain or currentBrain.sleeping then return {} end
    -- if bandit:getActionStateName() == "bumped" then return {} end

    local tasks = {}
    local zx, zy, zz = bandit:getX(), bandit:getY(), bandit:getZ()
    local banditSquare = bandit:getSquare()
    if not banditSquare then return {} end

    local brain = modData.brain
    local weapons = brain.weapons
    local isOutOfAmmo = brainIsOutOfAmmo(brain)
    local isOutside = banditSquare:isOutside()

    local bestDistSq = 1600
    local enemyCharacter, switchTo
    local resupplyEnabled = false
    local healing, reload, resupply = false, false, false
    local combat, switch, firing, stomp, shove, escape = false, false, false, false, false, false
    local maxRangeMelee, maxRangePistol, maxRangeRifle
    local maxRangeMeleeSq, maxRangeMeleeWithFixSq
    local maxRangePistolSq, maxRangePistolFireSq
    local maxRangeRifleSq, maxRangeRifleFireSq
    -- Reuse crowd assessment between acquisition ticks.
    local friendlies, friendliesBwd = brain.combatFriendlies or 0, brain.combatFriendliesBwd or 0
    local enemies, enemiesBwd = brain.combatEnemies or 0, brain.combatEnemiesBwd or 0
    local sx, sy = 0, 0

    -- THIS GOVERNS LOW-PRIORITY TASKS
    if not brainHasActionTask(brain) then
        
        -- HEALING FLAG
        local health = bandit:getHealth()    
        if health < 0.4 then
            healing = true
        end

        -- PEACFUL RELOAD FLAG
        local wp = weapons.primary
        if wp and wp.name then
            if (wp.type == "mag" and wp.bulletsLeft <= 0 and wp.magCount > 0) or
               (wp.type == "nomag" and wp.bulletsLeft < wp.ammoSize and wp.ammoCount > 0) or
               wp.racked == false then
                if bandit:isPrimaryEquipped(wp.name) then
                    reload = true
                end
            end
        end

        local ws = weapons.secondary
        if not reload and ws and ws.name then
            if (ws.type == "mag" and ws.bulletsLeft <= 0 and ws.magCount > 0) or
               (ws.type == "nomag" and ws.bulletsLeft < ws.ammoSize and ws.ammoCount > 0) or
               ws.racked == false then
                if bandit:isPrimaryEquipped(ws.name) then
                    reload = true
                end
            end
        end

        -- RESUPPLY FLAG
        if resupplyEnabled and (brain.hostile or brain.hostileP)
            and (brainIsBareHands(brain) or brainNeedResupplySlot(brain, "primary")
                or brainNeedResupplySlot(brain, "secondary")) then
            resupply = true
        end
    end

    -- SWITCH WEAPON DISTANCES
    local meleeDist = isOutside and 2.6 or 1.2
    local meleeDistPlayer = isOutside and 3.5 or 1.2
    local rifleDist = 5.5
    local escapeDist = 10 -- 5.2
    local meleeDistSq = meleeDist * meleeDist
    local meleeDistPlayerSq = meleeDistPlayer * meleeDistPlayer
    local meleeDistPlayerShootSq = (meleeDistPlayer + 1) * (meleeDistPlayer + 1)
    local escapeDistSq = escapeDist * escapeDist

    local potentialEnemyList = not brain.hostile and not brain.hostileP and not brain.loyal
        and BanditZombie.CacheLightThreat or BanditZombie.CacheLight
    if brain.combatTargetId then
        enemyCharacter = brain.combatTargetKind == "player"
            and getPlayerById(brain.combatTargetId) or nil
        if brain.combatTargetKind == "zombie" then
            enemyCharacter = BanditZombie.Cache[brain.combatTargetId]
        end
        bestDistSq = ValidateCombatTarget(bandit, brain, enemyCharacter,
            brain.combatTargetKind == "player", zx, zy, zz, banditSquare)
        if not bestDistSq then
            enemyCharacter, bestDistSq = nil, 1600
            brain.combatTargetId, brain.combatTargetKind = nil, nil
        end
    end
    local spatialIndex, cellSize
    if acquire then
        enemyCharacter, bestDistSq, friendlies, friendliesBwd, enemies, enemiesBwd, spatialIndex, cellSize =
            AcquireCombatTarget(bandit, brain, zx, zy, zz, banditSquare, enemyCharacter, bestDistSq)
        if enemyCharacter then
            brain.combatTargetId = getCharacterID(enemyCharacter)
            brain.combatTargetKind = isInstanceOf(enemyCharacter, "IsoPlayer") and "player" or "zombie"
        end
    end

    if enemyCharacter then
        local distSq = bestDistSq
        local potentialEnemy = enemyCharacter
        if brain.combatTargetKind == "player" then
            local lastPost = brain.lastPost
            if not lastPost then
                lastPost = {}
                brain.lastPost = lastPost
            end
            lastPost.x, lastPost.y, lastPost.z = enemyCharacter:getX(), enemyCharacter:getY(), enemyCharacter:getZ()
            lastPost.id, lastPost.d = brain.combatTargetId, enemyCharacter:getDirectionAngle()
            --determine if bandit will be in combat mode
            if weapons.melee then
                if not maxRangeMelee then
                    maxRangeMelee = GetMeleeRangeCached(weapons.melee)
                    if maxRangeMelee then
                        maxRangeMeleeSq = maxRangeMelee * maxRangeMelee
                        local meleeFixRange = maxRangeMelee + 0.1
                        maxRangeMeleeWithFixSq = meleeFixRange * meleeFixRange
                    end
                end

                if distSq <= meleeDistPlayerSq then
                    local prone = potentialEnemy:isProne()
                    if bandit:isPrimaryEquipped(weapons.melee) then
                        if maxRangeMeleeSq and distSq <= maxRangeMeleeSq then
                            local asn = enemyCharacter:getActionStateName()
                            shove = distSq < 0.25 and not prone and asn ~= "onground" and asn ~= "sitonground" and asn ~= "climbfence" and asn ~= "bumped"
                            combat = not shove
                        end
                    else
                        local asn = enemyCharacter:getActionStateName()
                        if distSq < 0.30 then
                            shove = true
                            combat = false
                        elseif maxRangeMelee and asn == "bumped" then
                            switch = true
                            switchTo = weapons.melee
                        end
                    end
                end
            end

            --determine if bandit will be in shooting mode
            if not isOutOfAmmo and distSq > meleeDistPlayerShootSq and not combat and not shove then
                if weapons.primary.name and weapons.primary.bulletsLeft > 0 then
                    if not maxRangeRifle then
                        maxRangeRifle = GetRangedRangeCached(weapons.primary.name, brain)
                        if maxRangeRifle then
                            maxRangeRifleSq = maxRangeRifle * maxRangeRifle
                            local maxRangeRifleFire = maxRangeRifle + rifleDist
                            maxRangeRifleFireSq = maxRangeRifleFire * maxRangeRifleFire
                        end
                    end
                    if maxRangeRifleSq and distSq < maxRangeRifleSq then
                        if bandit:isPrimaryEquipped(weapons.primary.name) then
                            if distSq < maxRangeRifleFireSq and IsShotClear(bandit, potentialEnemy) then
                                firing = true
                            end
                        elseif not reload then
                            banditSay(bandit, "SPOTTED")
                            switch = true
                            switchTo = weapons.primary.name
                        end
                    end
                elseif weapons.secondary.name and weapons.secondary.bulletsLeft > 0 then
                    if not maxRangePistol then
                        maxRangePistol = GetRangedRangeCached(weapons.secondary.name, brain)
                        if maxRangePistol then
                            maxRangePistolSq = maxRangePistol * maxRangePistol
                            local maxRangePistolFire = maxRangePistol + rifleDist
                            maxRangePistolFireSq = maxRangePistolFire * maxRangePistolFire
                        end
                    end
                    if maxRangePistolSq and distSq < maxRangePistolSq then
                        if bandit:isPrimaryEquipped(weapons.secondary.name) then
                            if distSq < maxRangePistolFireSq and IsShotClear(bandit, potentialEnemy) then
                                firing = true
                            end
                        elseif not reload then
                            banditSay(bandit, "SPOTTED")
                            switch = true
                            switchTo = weapons.secondary.name
                        end
                    end
                end
            end
        else
            if distSq <= 1 and mathAbs(zz - potentialEnemy:getZ()) < 0.8 then
                if enemyCharacter:isProne() then
                    stomp = true
                else
                    shove = true
                end
            elseif not isOutOfAmmo then
                if weapons.primary.name and weapons.primary.bulletsLeft > 0 then
                    if not maxRangeRifle then
                        maxRangeRifle = GetRangedRangeCached(weapons.primary.name, brain)
                        if maxRangeRifle then
                            maxRangeRifleSq = maxRangeRifle * maxRangeRifle
                            local maxRangeRifleFire = maxRangeRifle + rifleDist
                            maxRangeRifleFireSq = maxRangeRifleFire * maxRangeRifleFire
                        end
                    end
                    if maxRangeRifleSq and distSq < maxRangeRifleSq then
                        if bandit:isPrimaryEquipped(weapons.primary.name) then
                            if distSq < maxRangeRifleFireSq and IsShotClear(bandit, potentialEnemy) then
                                firing = true
                            end
                        elseif not reload then
                            banditSay(bandit, "SPOTTED")
                            switch = true
                            switchTo = weapons.primary.name
                            -- bandit:addLineChatElement("Primary" .. dist, 0.8, 0.8, 0.1)
                        end
                    end
                elseif weapons.secondary.name and weapons.secondary.bulletsLeft > 0 then
                    if not maxRangePistol then
                        maxRangePistol = GetRangedRangeCached(weapons.secondary.name, brain)
                        if maxRangePistol then
                            maxRangePistolSq = maxRangePistol * maxRangePistol
                            local maxRangePistolFire = maxRangePistol + rifleDist
                            maxRangePistolFireSq = maxRangePistolFire * maxRangePistolFire
                        end
                    end
                    if maxRangePistolSq and distSq < maxRangePistolSq then
                        if bandit:isPrimaryEquipped(weapons.secondary.name) then
                            if distSq < maxRangePistolFireSq and IsShotClear(bandit, potentialEnemy) then
                                firing = true
                            end
                        elseif not reload then
                            banditSay(bandit, "SPOTTED")
                            switch = true
                            switchTo = weapons.secondary.name
                            -- bandit:addLineChatElement("Secondary" .. dist, 0.8, 0.8, 0.1)
                        end
                    end
                end
            elseif distSq <= meleeDistSq then
                if bandit:isPrimaryEquipped(weapons.melee) then
                    if not maxRangeMelee then
                        maxRangeMelee = GetMeleeRangeCached(weapons.melee)
                        if maxRangeMelee then
                            maxRangeMeleeSq = maxRangeMelee * maxRangeMelee
                            local meleeFixRange = maxRangeMelee + 0.1
                            maxRangeMeleeWithFixSq = meleeFixRange * meleeFixRange
                        end
                    end
                    if maxRangeMeleeWithFixSq and distSq <= maxRangeMeleeWithFixSq then
                        combat = true
                    end
                else
                    switch = true
                    switchTo = weapons.melee
                    -- bandit:addLineChatElement("Melee" .. dist, 0.8, 0.8, 0.1)
                end
            end
        end
    end
    if acquire then
        if potentialEnemyList == BanditZombie.CacheLightThreat and (combat or enemies >= 2) then
            friendlies, friendliesBwd = CountNearbyFriendlies(zx, zy, brain.weaponsHold and 2 or 57,
                friendlies, friendliesBwd, combat, enemies, enemiesBwd, spatialIndex, cellSize)
        end
        brain.combatFriendlies, brain.combatFriendliesBwd = friendlies, friendliesBwd
        brain.combatEnemies, brain.combatEnemiesBwd = enemies, enemiesBwd
    end
    if getGameMode() == "Multiplayer" and IsWindowClose(bandit) then
        if bandit:getPrimaryHandItem() then
            bandit:setPrimaryHandItem(nil)
        end
        if bandit:getSecondaryHandItem() then
            bandit:setSecondaryHandItem(nil)
        end
        switch = false
    end
    
    if shove then
        if not brainHasTaskType(brain, "Push") then
            banditClearTasks(bandit)
            local veh = enemyCharacter:getVehicle()
            if veh then banditSay(bandit, "CAR") end

            if bandit:isFacingObject(enemyCharacter, 0.1) then
                local eid = getCharacterID(enemyCharacter)
                local task = {action="Push", anim="Shove", sound="AttackShove", endurance=-0.05, eid=eid, x=enemyCharacter:getX(), y=enemyCharacter:getY(), z=enemyCharacter:getZ()}
                tableInsert(tasks, task)
            else
                bandit:faceThisObject(enemyCharacter)
            end
        end

    elseif stomp then
        if not brainHasTaskTypes(brain, {"Smack"}) then
            banditClearTasks(bandit)

            local eid = getCharacterID(enemyCharacter)
            local task = {action="Smack", endurance=-0.03, shm=false, weapon=weapons.melee, eid=eid, x=enemyCharacter:getX(), y=enemyCharacter:getY(), z=enemyCharacter:getZ()}
            tableInsert(tasks, task)
        end

    elseif switch then
        if not brainHasActionTask(brain) then
            banditClearTasks(bandit)
            local stasks = weaponSwitch(bandit, switchTo)
            for _, t in iterPairs(stasks) do tableInsert(tasks, t) end
        end

    elseif combat then
        if not brainHasTaskTypes(brain, {"Smack", "Push", "Equip", "Unequip"}) then
            banditClearTasks(bandit)
            local veh = enemyCharacter:getVehicle()
            if veh then banditSay(bandit, "CAR") end

            if bandit:isFacingObject(enemyCharacter, 0.5) then
                local shouldHitMoving = false
                if enemiesBwd >= friendliesBwd + 1 then
                    shouldHitMoving = true
                end
                local eid = getCharacterID(enemyCharacter)
                local task = {action="Smack", endurance=-0.03, shm=shouldHitMoving, weapon=weapons.melee, eid=eid, x=enemyCharacter:getX(), y=enemyCharacter:getY(), z=enemyCharacter:getZ()}
                tableInsert(tasks, task)
            else
                bandit:faceThisObject(enemyCharacter)
            end

        
        elseif isInstanceOf(enemyCharacter, "IsoPlayer") and not banditHasActionTask(bandit) then
            local task = {action="Time", anim="Smoke", time=250}
            tableInsert(tasks, task)
            banditSay(bandit, "DEATH")
        end

    elseif enemies >= friendlies + 2 then
        if acquire and not brainHasMoveTask(brain) then
            tableInsert(tasks, GetEscapeTask(bandit, brain, zx, zy, zz, potentialEnemyList, escapeDistSq))
        end

    elseif compatibilityGetGameVersion() >= 42 and enemiesBwd >= 2 then
        if not banditHasMoveTask(bandit) and not banditHasTaskType(bandit, "Shove") and not banditHasTaskType(bandit, "Hit") then
            banditClearTasks(bandit)
            -- bandit:addLineChatElement("Slow", 0.8, 0.8, 0.1)
            local mrad = mathAtan2(sy, sx)
            local mdeg = mathDeg(mrad)
            local l = 1
            local nbx = zx + (l * mathCos(mrad))
            local nby = zy + (l * mathSin(mrad))
            local nbz = zz
            local task = getMoveTask(0.01, nbx, nby, nbz, "WalkBwdAim", l, false)
            task.backwards = true
            task.lock = false
            tableInsert(tasks, task)

        end

    elseif healing then
        if not brainHasTaskType(brain, "Bandage") then
            local task = {action="Bandage"}
            tableInsert(tasks, task)
        end

    elseif firing then
        if not brainHasTaskTypes(brain, {"Shoot", "Turn", "Aim", "Rack", "Equip", "Unequip", "Load", "Unload"}) then
            banditClearTasks(bandit)
            if enemyCharacter:isAlive() then
                
                local veh = enemyCharacter:getVehicle()
                if veh then banditSay(bandit, "CAR") end

                if bandit:isFacingObject(enemyCharacter, 0.1) then
                    for _, slot in iterPairs({"primary", "secondary"}) do
                        
                        if weapons[slot].name then

                            if weapons[slot].bulletsLeft > 0 then
                                if not weapons[slot].racked then
                                        local stasks = weaponRack(bandit, slot)
                                        for _, t in iterPairs(stasks) do tableInsert(tasks, t) end

                                elseif not banditIsAim(bandit) then
                                    local stasks = weaponAim(bandit, enemyCharacter, slot)
                                    for _, t in iterPairs(stasks) do tableInsert(tasks, t) end

                                elseif weapons[slot].bulletsLeft > 0 then
                                    local stasks = weaponShoot(bandit, enemyCharacter, slot)
                                    for _, t in iterPairs(stasks) do tableInsert(tasks, t) end

                                end

                                break

                            elseif (weapons[slot].type == "mag"  and weapons[slot].magCount > 0) or
                                (weapons[slot].type == "nomag" and weapons[slot].ammoCount > 0) then

                                banditSay(bandit, "RELOADING")

                                local stasks = weaponReload(bandit, slot)
                                for _, t in iterPairs(stasks) do tableInsert(tasks, t) end

                                break
                            end
                            
                        end
                    end
                else
                    bandit:faceThisObject(enemyCharacter)
                end

            elseif isInstanceOf(enemyCharacter, "IsoPlayer") then
                local task = {action="Time", anim="Smoke", time=250}
                tableInsert(tasks, task)
                banditSay(bandit, "DEATH")
            end

        end
    elseif reload then
        if not brainHasActionTask(brain) then
            for _, slot in iterPairs({"primary", "secondary"}) do
                if weapons[slot].name and bandit:isPrimaryEquipped(weapons[slot].name) then
                    banditClearTasks(bandit)
                    banditSay(bandit, "RELOADING")
                    local stasks = weaponReload(bandit, slot)
                    for _, t in iterPairs(stasks) do tableInsert(tasks, t) end
                end
            end
        end
    elseif resupplyEnabled and resupply then
        if not brainHasTask(brain) then
            local stasks = weaponResupply(bandit)
            for _, t in iterPairs(stasks) do tableInsert(tasks, t) end
        end
    end

    return tasks
end

-- manages multiplayer social distance hack
local function ManageSocialDistance(bandit, modData)
    local bx, by, bz = bandit:getX(), bandit:getY(), bandit:getZ()
    local brain = modData.brain
    
    if brain.hostile or brain.hostileP then return end

    local playerList = getPlayers()

    -- Iterate through players
    for i = 0, playerList:size() - 1 do
        local player = playerList:get(i)
        if player then
            -- Cache player's position and vehicle status
            local px, py, pz = player:getX(), player:getY(), player:getZ()
            local veh = player:getVehicle()
            local asn = bandit:getActionStateName()
            
            -- Calculate distance only once and check if conditions are met
            -- local dist = BanditUtils.DistToManhattan(bx, by, px, py)
            local distSq = ((bx - px) * (bx - px)) + ((by - py) * (by - py))
            if bz == pz and distSq < 9 and not veh and asn ~= "onground" then
                bandit:setUseless(true)
                break
            else
                bandit:setUseless(false)
            end
        end
    end
end

-- table of bandits being attacked by zombies
local biteTab = {}

local function AcquireZombieTarget(zx, zy, zz)
    local index, cellSize = BanditZombie.GetSpatialIndex()
    local minX, maxX = mathFloor((zx - 20) / cellSize), mathFloor((zx + 20) / cellSize)
    local minY, maxY = mathFloor((zy - 20) / cellSize), mathFloor((zy + 20) / cellSize)
    local bestId, bestDistSq = nil, 400
    for cellX = minX, maxX do
        local column = index.bandits[cellX]
        if column then
            for cellY = minY, maxY do
                local bucket = column[cellY]
                if bucket then
                    for id, light in iterPairs(bucket.entries) do
                        if mathAbs(light.z - zz) < 0.31 then
                            local dx, dy = light.x - zx, light.y - zy
                            local distSq = dx * dx + dy * dy
                            if distSq < bestDistSq and mathAbs(dx) + mathAbs(dy) <= 28 then
                                local bandit = BanditZombie.Cache[id]
                                if bandit and bandit:isAlive() and bandit:getVariableBoolean("Bandit") then
                                    bestId, bestDistSq = id, distSq
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return bestId
end

-- manages zombie behavior towards bandits
local function UpdateZombies(zombie, modData, id)

    if zombie:getVariableBoolean("Bandit") then return end

    local player = specificPlayer(0)
    if not player then return end

    local target = zombie:getTarget()
    if target and target:getVariableBoolean("Bandit") then
        zombie:setVariable("NoLungeAttack", true)
    else
        zombie:setVariable("NoLungeAttack", false) -- Re-enable lunge for zombies targeting players
    end

    local asn = zombie:getActionStateName()
    local zid = modData.zid
    if zid and biteTab[zid] and (zombie:getBumpType() == "Bite" or zombie:getBumpType() == "BiteLow") and asn == "bumped" then
        local tick = biteTab[zid].tick
        if tick == 14 then
            local bandit = biteTab[zid].bandit
            local dist = distTo(zombie:getX(), zombie:getY(), bandit:getX(), bandit:getY())
            if dist < 0.8 then 
                if zombRand(4) == 1 then
                    zombie:playSound("ZombieBite")
                else
                    zombie:playSound("ZombieScratch")
                end

                local teeth = compatibilityInstanceItem("Base.RollingPin")
                compatibilitySplash(bandit, teeth, zombie)
                bandit:setHitFromBehind(zombie:isBehind(bandit))
        
                if isInstanceOf(bandit, "IsoZombie") then
                    -- bandit:setHitAngle(zombie:getForwardDirection())
                    bandit:setPlayerAttackPosition(bandit:testDotSide(zombie))
                end
        
                if not bandit:isOnKillDone() and not banditHasTaskType(bandit, "Die") then
                    banditClearTasks(bandit)
                    -- bandit:setBumpDone(true)
                    bandit:Hit(teeth, zombie, 1.01, false, 1, false)
                    banditSay(bandit, "DRAGDOWN", true)
                    banditUpdateInfection(bandit, 0.001)

                    local h = bandit:getHealth()
                    local id = getCharacterID(bandit)
                    local args = {id=id, h=h}
                    sendCommand(specificPlayer(0), 'Sync', 'Health', args)
                end
            end
        elseif tick >= 16 then
            biteTab[zid] = nil
            modData.zid = nil
            return
        end
        biteTab[zid].tick = tick + 1
        return
    end


    local stuckTime = modData.stuckTime or 0

    --[[
    if ans == "turnalerted" then
        stuckTime = stuckTime + 1
        zombie:getModData().stuckTime = stuckTime

        -- If the zombie stays in turnalerted for too long (≈5 seconds)
        if stuckTime > 300 then
            zombie:getModData().stuckTime = 0
            zombie:setActionStateName("idle")
            zombie:setTurnDelta(0)
            zombie:setTurnAlertedValues(0, 0)
            zombie:resetModelNextFrame()
        end
    end]]

    if asn == "bumped" or asn == "onground" or asn == "climbfence" or asn == "getup" or asn == "turnalerted" then
        return
    end
    if zombie:isProne() then return end

    -- Recycle brain and handle useless state
    modData.brain = nil
    if zombie:isUseless() then
        zombie:setUseless(false)
    end

    -- Handle primary and secondary hand items
    local phi = zombie:getPrimaryHandItem()
    if phi then zombie:setPrimaryHandItem(nil) end
    local shi = zombie:getSecondaryHandItem()
    if shi then 
        zombie:setSecondaryHandItem(nil) 
    end

    -- Handle zombie target and teeth state
    local target = zombie:getTarget()
    if target and isInstanceOf(target, "IsoZombie") then
        zombie:setVariable("ZombieBiteDone", true)
        zombie:setNoTeeth(true)
    else
        zombie:setNoTeeth(false)
    end

    -- Clear invalid target
    --[[
    if target and (not target:isAlive() or not zombie:CanSee(target)) then
        zombie:setTarget(nil)
    end]]

    -- Stop sound if playing
    --[[
    local emitter = zombie:getEmitter()
    if emitter:isPlaying("ChainsawIdle") then
        emitter:stopSoundByName("ChainsawIdle")
    end]]

    -- Preserve nearby player priority before handling the remembered NPC target.
    local zx, zy, zz = zombie:getX(), zombie:getY(), zombie:getZ()

    local px, py, pz = player:getX(), player:getY(), player:getZ()
    local distPlayer2 = ((px - zx) * (px - zx)) + ((py - zy) * (py - zy))
    if distPlayer2 < 4 and mathAbs(pz - zz) < 0.3 then
        return
    end

    local acquire = mathAbs(id) % combatShardCount == combatPhase
    local targetId = modData.banditTargetId
    local bandit = targetId and BanditZombie.Cache[targetId]
    local bx, by, bz, dist2max
    if bandit and BanditZombie.CacheLightB[targetId] and bandit:isAlive() and bandit:getVariableBoolean("Bandit") then
        bx, by, bz = bandit:getX(), bandit:getY(), bandit:getZ()
        local dx, dy = bx - zx, by - zy
        dist2max = dx * dx + dy * dy
        if dist2max >= 400 or mathAbs(bz - zz) >= 0.31 then bandit = nil end
    else
        bandit = nil
    end
    if targetId and not bandit then
        if modData.banditPathTargetId == targetId and (not target
            or (isInstanceOf(target, "IsoZombie") and getZombieID(target) == targetId)) then
            zombie:getPathFindBehavior2():cancel()
            zombie:setPath2(nil)
        end
        if target and isInstanceOf(target, "IsoZombie") and getZombieID(target) == targetId then
            zombie:setTarget(nil)
        end
        modData.banditTargetId, modData.banditPathTargetId = nil, nil
    end
    if not bandit and acquire then
        targetId = AcquireZombieTarget(zx, zy, zz)
        modData.banditTargetId = targetId
        bandit = targetId and BanditZombie.Cache[targetId]
        if bandit then
            bx, by, bz = bandit:getX(), bandit:getY(), bandit:getZ()
            local dx, dy = bx - zx, by - zy
            dist2max = dx * dx + dy * dy
            if dist2max >= 400 or mathAbs(bz - zz) >= 0.31 then
                bandit, modData.banditTargetId = nil, nil
            end
        end
    end

    if bandit then
        --local player = BanditUtils.GetClosestPlayerLocation(zombie, true)
        
        -- Skip if player is closer than the bandit
        --if player.dist < enemy.dist then return end

        -- local bx, by, bz = bandit:getX(), bandit:getY(), bandit:getZ()
        -- local dist = math.sqrt(((banditCached.x - zx) * (banditCached.x - zx)) + ((banditCached.y - zy) * (banditCached.y - zy)))

        -- Standard movement if bandit is far

        if dist2max > 9 then
            -- zombie:addLineChatElement(tostring(ZombRand(100)) .. " far", 0.6, 0.6, 1)
            --
            if (modData.banditPathTargetId ~= targetId or acquire) and zombie:CanSee(bandit) then
                zombie:pathToCharacter(bandit)
                modData.banditPathTargetId = targetId
            end

        -- Approach bandit if in range
        else
            modData.banditPathTargetId = nil
            -- zombie:addLineChatElement(string.format("mid %.2f", dist2max), 0.6, 0.6, 1)
            
            -- local tempTarget = BanditUtils.CloneIsoPlayer(bandit)
            -- if zombie:CanSee(bandit) and zombie:CanSee(player) then
                -- if BanditCompatibility.GetGameVersion() >= 42 then
                    -- zombie:pathToCharacter(bandit)
                -- end
                -- if not zombie:getTarget() then
                    -- zombie:addLineChatElement(string.format("SPOTTED %.2f", enemy.dist), 0.6, 0.6, 1)
                    -- zombie:changeState(LungeState.instance())
                    -- zombie:getPathFindBehavior2():cancel()
                    -- zombie:setPath2(nil)

                    if zombie and bandit  then
                        zombie:spotted(bandit, true)
                        zombie:addAggro(bandit, 1)
                        zombie:setTarget(bandit)
                        zombie:setAttackedBy(bandit)
                   
                        --[[
                        zombie:spotted(bandit, true)
                        zombie:setTarget(bandit)
                        zombie:setAttackedBy(bandit)
                        ]]
                    end
                    
                    
                    --tempTarget:removeFromWorld()
                    -- tempTarget = nil

                -- end
            -- end
            if dist2max < 0.64 and mathAbs(zz - bz) < 0.3 then
                
                local zombieSquare = zombie:getSquare()
                local banditSquare = bandit:getSquare()
                if zombieSquare then
                    local isWallTo = zombieSquare:isSomethingTo(banditSquare)
                    if not isWallTo then


                        if zombie:isFacingObject(bandit, 0.3) then
                            -- Optimized close-range attack logic
                            local attackingZombiesNumber = 0
                            for id, attackingZombie in BanditZombie.IterateNearby(bx, by, false, 0.6) do
                                -- local distManhattan = BanditUtils.DistToManhattan(attackingZombie.x, attackingZombie.y, enemy.x, enemy.y)
                                if mathAbs(attackingZombie.x - bx) + mathAbs(attackingZombie.y - by) < 1 then
                                    -- local dist = BanditUtils.DistTo(attackingZombie.x, attackingZombie.y, enemy.x, enemy.y)
                                    local distSq = ((attackingZombie.x - bx) * (attackingZombie.x - bx)) + ((attackingZombie.y - by) * (attackingZombie.y - by))
                                    if distSq < 0.36 then
                                        attackingZombiesNumber = attackingZombiesNumber + 1
                                        if attackingZombiesNumber > 2 then break end
                                    end
                                end
                            end

                            -- If more than 2 zombies attacking, initiate death task
                            if attackingZombiesNumber > 2 then
                                if bandit:getActionStateName() == "onground" then
                                    banditSay(bandit, "DRAGDOWN", true)
                                    zombie:die()
                                else
                                    if not banditHasTaskType(bandit, "Die") then
                                        banditClearTasks(bandit)
                                        
                                        local task = {action="Die", lock=true, anim="Die", time=300}
                                        banditAddTask(bandit, task)
                                    end
                                end
                                return
                            end

                            if zombie:getBumpType() ~= "Bite" and zombie:getBumpType() ~= "BiteLow" and asn ~= "staggerback" then
                                -- prevents zombie into entering real attack state (we want simulate our own attack)
                                -- zombie:setVariable("bAttack", false)
                                bandit:setZombiesDontAttack(true)
                                if bandit:isProne() or bandit:isCrawling() then
                                    zombie:setBumpType("BiteLow")
                                else
                                    zombie:setBumpType("Bite")
                                end
                                local zid = getCharacterID(zombie)
                                modData.zid = zid
                                biteTab[zid] = {bandit=bandit, tick=0}
                                -- zombie:addLineChatElement("BITE", 0.8, 0.8, 0.1)
                            end
                        else
                            zombie:faceThisObject(bandit)
                        end
                    end
                end
            end
        end
    end
end


local function ProcessTask(bandit, task, modData)

    if not task.action then return end
    if not task.state then task.state = "NEW" end

    -- bandit:addLineChatElement(task.action .. tostring(ZombRand(1000), 0.8, 0.8, 0.1))

    if task.state == "NEW" then
        -- print ("new: " .. bandit:getActionStateName() .. " " .. bandit:getBumpType() .. " " .. bandit:getVariableString("BanditWalkType"))
        if not task.time then task.time = 1000 end
        
        local brain = modData.brain
        if brain then
            if task.action ~= "Shoot" and task.action ~= "Aim" and task.action ~= "Rack"  and task.action ~= "Load" and task.action ~= "Bandage" then
                brain.aim = false
            end
            if task.action ~= "Move" and task.action ~= "GoTo" and brain.moving then
                brain.moving = false
            end
        end

        if task.sound then
            local player = specificPlayer(0)
            if player then
                local play = true
                if task.soundDistMax then
                    local dist = distTo(bandit:getX(), bandit:getY(), player:getX(), player:getY())
                    if dist > task.soundDistMax then
                        play = false
                    end
                end

                if play then
                    local emitter = bandit:getEmitter()
                    if not emitter:isPlaying(task.sound) then
                        emitter:playSound(task.sound)
                    end
                end
            end
        end

        if task.anim then
            bandit:setBumpType(task.anim)
        end

        local done = ZombieActions[task.action].onStart(bandit, task)

        if done then 
            task.state = "WORKING"
            --Bandit.UpdateTask(bandit, task)
        end

    elseif task.state == "WORKING" then
        -- print ("working: " .. bandit:getActionStateName() .. " " .. bandit:getBumpType()  .. bandit:getVariableString("BanditWalkType"))
        -- normalize time speed
        --local decrement = 1 / ((getAverageFPS() + 0.5) * 0.01666667)
        local decrement = 1
        task.time = task.time - decrement

        local done = ZombieActions[task.action].onWorking(bandit, task)
        if done or task.time <= 0 then 

            if ZombieActions[task.action].onComplete then
                task.state = "COMPLETED"
            else
                local brain = modData.brain
                if brain then tableRemove(brain.tasks, 1) end
            end
            
        end

    elseif task.state == "COMPLETED" then
        -- print ("working: " .. bandit:getActionStateName() .. " " .. bandit:getBumpType() .. " " .. bandit:getVariableString("BanditWalkType"))
        if task.sound then
            local emitter = bandit:getEmitter()
            if not emitter:isPlaying(task.sound) then
                bandit:playSound(task.sound)
            end
        end
        
        if task.endurance then
            banditUpdateEndurance(bandit, task.endurance)
        end

        local done = ZombieActions[task.action].onComplete(bandit, task)

        if done then 
            local brain = modData.brain
            if brain then tableRemove(brain.tasks, 1) end
            -- bandit:setBumpDone(true)
            -- bandit:setBumpType("")
        end
    end
end

local function GenerateTask(bandit, modData)
    -- MANAGE BANDIT ENDURANCE LOSS
    -- local ts = getTimestampMs()
    local tasks = ManageEndurance(bandit, modData)
    -- local elapsed = getTimestampMs() - ts
    -- if elapsed > 1 then
    --     print ("ManageEndurance: " .. elapsed)
    -- end
    
    -- MANAGE BLEEDING AND HEALING
    if #tasks == 0 then
        -- local ts = getTimestampMs()
        tasks = ManageHealth(bandit, modData)
        -- local elapsed = getTimestampMs() - ts
        -- if elapsed > 1 then
        --    print ("ManageHealth: " .. elapsed)
        --end
        
    end

    -- MANAGE MELEE / SHOOTING TASKS
    if #tasks == 0  then
        local brain = modData.brain
        if brain then
            tasks = ManageCombat(bandit, modData, mathAbs(brain.id) % combatShardCount == combatPhase)
        end
    end

    -- MANAGE COLLISION TASKS
    if #tasks == 0 then
        -- local ts = getTimestampMs()
        tasks = ManageCollisions(bandit, modData)
        -- local elapsed = getTimestampMs() - ts
        -- if elapsed > 1 then
        --     print ("ManageCollisions: " .. elapsed)
        -- end
    end
    
    -- CUSTOM PROGRAM 
    local brain = modData.brain
    if #tasks == 0 and brain and not brainHasTask(brain) then
        local program = brain.program
        if program and program.name and program.stage  then
            -- local ts = getTimestampMs()
            local res = ZombiePrograms[program.name][program.stage](bandit)
            -- local elapsed = getTimestampMs() - ts
            -- if elapsed > 1 then
            --     print ("CustomProgram: " .. program.name .. " " .. program.stage .. " ".. elapsed)
            -- end
            if res.status and res.next then
                local currentBrain = modData.brain
                if currentBrain then currentBrain.program.stage = res.next end
                for _, task in iterPairs(res.tasks) do
                    tableInsert(tasks, task)
                end
            else
                local task = {action="Time", anim="Shrug", time=200}
                tableInsert(tasks, task)
            end
        end
    end
    

    if #tasks == 0 and brain and not brainHasTask(brain) then
        local currentBrain = modData.brain
        if currentBrain and not brainHasTask(currentBrain) and not bandit:isDead() and not bandit:getVehicle() then
            tableInsert(tasks, {action="Idle", time=100, x=bandit:getX(), y=bandit:getY(), z=bandit:getZ()})
        end
    end

    if #tasks > 0 then
        local brain = modData.brain
        for _, task in iterPairs(tasks) do
            tableInsert(brain.tasks, task)
        end
        -- BanditBrain.Update(zombie, brain)
    end
end

-- main function to handle bandits
local function OnBanditUpdate(zombie)
    -- local ts = getTimestampMs()
    -- if true then return end
    
    if serverCheck() then return end
    if not Bandit.Engine then return end
    if compatibilityIsReanimated(zombie) then return end
    if compatibilityIsRagdoll(zombie) then return end

    local isMP = getGameMode() == "Multiplayer"

    -- hack for multiplayer
    if isMP then
        local i1 = zombie:getPrimaryHandItem()
        local i2 = zombie:getSecondaryHandItem()
        if (i1 or i2) and IsWindowClose(zombie) then
            if i1 then
                zombie:setPrimaryHandItem(nil)
                zombie:setVariable("BanditPrimary", "")
                zombie:setVariable("BanditPrimaryType", "")
            end
            if i2 then
                zombie:setSecondaryHandItem(nil)
            end
        end
    end
    
    if zombie:isCrawling() then
        local target = zombie:getTarget()
        if target and isInstanceOf(target, "IsoPlayer") and not target:getVariableBoolean("Bandit") then
            local targetSquare = target:getSquare()
            local zombieSquare = zombie:getSquare()
            if targetSquare and zombieSquare then
                local zx, zy, zz = zombie:getX(), zombie:getY(), zombie:getZ()
                local px, py, pz = target:getX(), target:getY(), target:getZ()
                local dist2 = ((zx - px) * (zx - px)) + ((zy - py) * (zy - py))

                if dist2 < 0.64 and mathAbs(zz - pz) < 0.3 and zombie:CanSee(target) then
                    -- Check if there is no wall between zombie and player
                    
                    local isWallTo = zombieSquare:isSomethingTo(targetSquare)
                    if not isWallTo and zombie:isFacingObject(target, 0.3) then
                        -- Enable lunging for players
                        zombie:changeState(lungeState())
                        zombie:getPathFindBehavior2():cancel()
                        zombie:setPath2(nil)
                        return -- Important: Exit the function to avoid further processing
                    end
                end
            end
        end
    end
    
    local id = getZombieID(zombie)

    -- local cell = getCell()
    -- local world = getWorld()
    -- local gamemode = world:getGameMode()
    local modData = zombie:getModData()
    local brain = modData.brain
    local isBandit = zombie:getVariableBoolean("Bandit")
    local seatedVehicle = brain and zombie:getVehicle()
    if brain and seatedVehicle then
        if seatedVehicle:isRemovedFromWorld() or seatedVehicle:getSeat(zombie) == -1 then
            logPrint("[Bandit] Clearing orphaned vehicle reference for " .. toString(id))
            seatedVehicle:exit(zombie)
            zombie:setVehicle(nil)
            zombie:setCollidable(true)
            zombie:setInvulnerable(false)
            zombie:setUseless(false)
        elseif not zombie:isDead() then
            -- Seated bandits retain normal hostility, but not on-foot movement/combat AI.
            if not isBandit then banditBanditize(zombie, brain) end
            banditApplyVisuals(zombie, brain)
            banditSuppressZombieSounds(zombie)
            brain.inVehicle = true
            zombie:setVariable("Bandit", true)
            zombie:setUseless(true)
            zombie:setTarget(nil)
            zombie:clearAggroList()
            return
        end
    end
    if brain then brain.inVehicle = false end
    
    -- BANDITIZE ZOMBIES SPAWNED AND ENQUEUED BY SERVER
    -- OR ZOMBIFY IF HAS BEEN REMOVED FROM CLUSTER
    local gmd = getBanditClusterData(id)
    if gmd and gmd[id] then
        if not isBandit then
            brain = gmd[id]
            banditBanditize(zombie, brain)
            isBandit = zombie:getVariableBoolean("Bandit")
        end
    else
        -- orphan cull: only this mod dresses zombies in Naked* outfits, so a live
        -- Naked* zombie without a brain entry is an ex-bandit that lost its brain;
        -- the entry lookup already happened above, so this catches orphans within a
        -- single zombie update (SP/host only: on MP clients cluster data may lag).
        -- never cull a dying/dead bandit: its entry is removed on death while the
        -- body still updates through the death sequence, and removing it here would
        -- destroy the body before the engine turns it into a corpse
        if not clientCheck()
            and zombie:isAlive() and zombie:getHealth() > 0
            and not modData.isDeadBandit then
            local outfit = zombie:getOutfitName()
            if outfit and stringSub(outfit, 1, 5) == "Naked" then
                local zx, zy, zz = zombie:getX(), zombie:getY(), zombie:getZ()
                logPrint ("[BANDITS] removed orphaned bandit body, id " .. id .. " at " .. mathFloor(zx) .. "," .. mathFloor(zy) .. "," .. mathFloor(zz))
                zombie:removeFromWorld()
                zombie:removeFromSquare()
                return
            end
        end
        if isBandit then
            banditZombify(zombie)
            isBandit = zombie:getVariableBoolean("Bandit")
        end
    end
    
    if not isBandit then
        UpdateZombies(zombie, modData, id)
        isBandit = zombie:getVariableBoolean("Bandit")
    end

    local asn = zombie:getActionStateName()
    if asn == "onground" then
        local h = zombie:getHealth()
        if h <= 0 then
            zombie:setAttackedBy(cellGet():getFakeZombieForHit())
            zombie:die()
            isBandit = zombie:getVariableBoolean("Bandit")
        end
    end

    ------------------------------------------------------------------------------------------------------------------------------------
    -- BANDIT UPDATE AFTER THIS LINE
    ------------------------------------------------------------------------------------------------------------------------------------
    if not isBandit then
        zombie:setVariable("Zombie", true)
        return
    end
    
    if not brain then return end

    -- distant bandits are not updated by this mod so they need to be set useless
    -- to prevent game updating them as if they were zombies
    if BanditZombie.CacheLightB[id] then 
        zombie:setUseless(false)
    else
        zombie:setUseless(true)
        return
    end
    
    local bandit = zombie

    bandit:setAnimatingBackwards(false)

    -- WALKTYPE
    -- we do it this way, if walktype get overwritten by game engine we force our animations
    bandit:setWalkType(bandit:getVariableString("BanditWalkType"))
    -- bandit:addLineChatElement(bandit:getVariableString("BanditWalkType"))
    bandit:setSpeedMod(1)

    -- CANNIBALS
    if not brain.eatBody and bandit:getEatBodyTarget() then
        bandit:setEatBodyTarget(nil, false)
    end
    
    -- ADJUST HUMAN VISUALS
    banditApplyVisuals(bandit, brain)

    -- NO ZOMBIE SOUNDS
    banditSuppressZombieSounds(bandit)

    -- MANAGE BANDIT TORCH
    --
    ManageTorch(bandit, brain)

    -- MANAGE BANDIT CHAINSAW
    -- ManageChainsaw(bandit)

    -- MANAGE BANDIT BEING ON FIRE
    ManageOnFire(bandit)

    -- MANAGE BANDIT SPEECH COOLDOWN
    ManageSpeechCooldown(brain)

    -- ACTION STATE TWEAKS
    -- local ts = getTimestampMs()
    local continue = ManageActionState(bandit, modData)
    -- local elapsed = getTimestampMs() - ts
    -- if elapsed > 1 then
    --    print ("ManageActionState: " .. elapsed)
    -- end

    if not continue then return end
    
    -- COMPANION SOCIAL DISTANCE HACK
    -- local ts = getTimestampMs()
    if isMP then
        ManageSocialDistance(bandit, modData)
    end
    -- local elapsed = getTimestampMs() - ts
    -- if elapsed > 1 then
    --     print ("ManageSocialDistance: " .. elapsed)
    -- end

    -- CRAWLERS SCREAM OCASSINALLY
    if bandit:isCrawling() then
        banditSay(bandit, "DEAD")
    end

    GenerateTask(bandit, modData)

    local currentBrain = modData.brain
    local task = currentBrain and currentBrain.tasks[1]
    if task then
    
        -- local ts = getTimestampMs()
        ProcessTask(bandit, task, modData)
        -- local elapsed = getTimestampMs() - ts
        -- if elapsed > 1 then
        --     print ("ProcessTask " .. task.action .. "(" .. task.state .. "): " .. elapsed)
        -- end
    else
        local task = {action = "Idle", time = 100}
        ProcessTask(bandit, task, modData)
    end
end

local function OnHitZombie(zombie, attacker, bodyPartType, handWeapon)
    
    --[[
    local visuals = zombie:getHumanVisual()
    local femaleChance = zombie:isFemale() and 100 or 0
    local hairModel = visuals:getHairModel()
    local hairColor = visuals:getHairColor()
    local beardModel
    local beardColor
    if femaleChance == 0 then
        beardModel = visuals:getBeardModel()
        beardColor = visuals:getBeardColor()
    end
    
    visuals:setSkinTextureName("MaleBody01_Headless")
    visuals:setHairModel("Bald")
    zombie:resetModel()

    local outfit = "Naked" .. (1 + ZombRand(101))
    local zombieList = BanditCompatibility.AddZombiesInOutfit(zombie:getX(), zombie:getY(), zombie:getZ(), outfit, femaleChance, 
                                                              false, false, false, 
                                                              false, false, false,
                                                              1)

    if zombieList:size() > 0 then
        local head = zombieList:get(0)
        -- local head = createZombie(zombie:getX(), zombie:getY(), zombie:getZ(), nil, femaleChance, IsoDirections.fromAngle(zombie:getForwardDirection()))
        local headVisuals = head:getHumanVisual()
        local headItemVisuals = head:getItemVisuals()
        headItemVisuals:clear()
        head:dressInNamedOutfit("Naked1")
        headVisuals:setSkinTextureName("MaleBody01_Head")
        headVisuals:setHairModel(hairModel)
        headVisuals:setHairColor(hairColor)
        if femaleChance == 0 then
            headVisuals:setBeardModel(beardModel)
            headVisuals:setBeardColor(beardColor)
        end
        head:resetModel()
        head:resetModelNextFrame()
        head:setHealth(0)
    end
    ]]



    if not zombie:getVariableBoolean("Bandit") then return end

    local bandit = zombie

    Bandit.AddVisualDamage(bandit, handWeapon)
    Bandit.ClearTasks(bandit)
    Bandit.Say(bandit, "HIT", true)
    if Bandit.IsSleeping(bandit) then
        local task = {action="Time", lock=true, anim="GetUp", time=150}
        Bandit.ClearTasks(bandit)
        Bandit.AddTask(bandit, task)
        Bandit.SetSleeping(bandit, false)
        Bandit.SetProgramStage(bandit, "Prepare")
    end

    BanditPlayer.CheckFriendlyFire(bandit, attacker)

    if handWeapon:isRanged() and instanceof(attacker, "IsoPlayer") then
        local bodyPartTypes = {
            Foot_R = {},
            Foot_L = {},
            LowerLeg_R = {},
            LowerLeg_L = {},
            UpperLeg_R = {},
            UpperLeg_L = {},
            Groin = {serious = true},
            Neck = {serious = true},
            Head = {insta = true},
            Torso_Lower = {serious = true},
            Torso_Upper = {serious = true},
            UpperArm_R = {},
            UpperArm_L = {},
            ForeArm_R = {},
            ForeArm_L = {},
            Hand_R = {},
            Hand_L = {}
        }

        for k, tab in pairs(bodyPartTypes) do
            if BodyPartType[k] == bodyPartType then
                local idx = BodyPartType.ToIndex(bodyPartType)
                local def = bandit:getBodyPartClothingDefense(idx, false, true)
                local rnd = ZombRand(100)
                if rnd > def then
                    if tab.insta then
                        bandit:Kill(nil)
                        return
                    end
                    if tab.serious then
                        local maxDmg = handWeapon:getMaxDamage() or 1
                        local extraDmg = 0.26 * maxDmg
                        local health = bandit:getHealth() - extraDmg
                        if health <=0 then
                            bandit:Kill(nil)
                            return
                        else
                            bandit:setHealth(health)
                        end
                    end
                end
            end
        end
    end
end

local function OnZombieDead(bandit)

    if bandit:getVariableBoolean("Bandit") then 

        local brain = BanditBrain.Get(bandit)
        if brain then
            local modData = bandit:getModData()
            modData.braindead = modData.braindead or Bandit.MakeDeathSnapshot(brain)
            modData.brainId = brain.id
            Bandit.PrepareDeathVisuals(bandit)
        end

        local veh = bandit:getVehicle()
        if veh then veh:exit(bandit) end

        Bandit.Say(bandit, "DEAD", true)

        -- update player kills
        local player = getSpecificPlayer(0)
        local killer = bandit:getAttackedBy()
        if killer then
            if killer == player then
                player:setZombieKills(player:getZombieKills() - 1)
            end
        end

        -- warning: bwo overwrites CheckFriendlyFire
        local attacker = bandit:getAttackedBy()
        -- BanditPlayer.CheckFriendlyFire(bandit, attacker)

        -- deprovision
        bandit:setUseless(false)
        bandit:setReanim(false)
        bandit:setVariable("Bandit", false)
        bandit:setVariable("LimpSpeed", 0.3)
        bandit:setVariable("RunSpeed", 0.3)
        bandit:setVariable("WalkSpeed", 0.3)
        bandit:getModData().isDeadBandit = true

        if brain then
            BanditBrain.Remove(bandit)
        end

        --[[
        local bx, by = bandit:getX(), bandit:getY()
        local zombieList = BanditZombie.CacheLightZ
        for id, zombie in pairs(zombieList) do
            local dist = math.abs(bx - zombie.x) + math.abs(by - zombie.y)
            if dist < 10 then
                local zombie = BanditZombie.Cache[id]
                if zombie then
                    zombie:setEatBodyTarget(bandit, true)
                end
            end
        end
        ]]
    end

    --[[
    -- stale corpse removal hack fro b42, it replaces the dying zombie with a deadbody
    -- and copies most of the properties to look as the original 
    if SandboxVars.Bandits.General_CorpseSwapper and BanditCompatibility.GetGameVersion() >= 42 then
        local isSeen = false
        local playerList = BanditPlayer.GetPlayers()
        for i=0, playerList:size()-1 do
            local player = playerList:get(i)
            if player then
                if  player:CanSee(bandit) then
                    if bandit:getSquare():isCanSee(0) then
                        isSeen = true
                    end
                end
            end
        end

        --[[
        if not isSeen and not bandit:getVariableBoolean("BanditBecomingCorpse") then
            bandit:setVariable("BanditBecomingCorpse", true)
            bandit:getModData().isDeadBandit = false
            local wornItems = bandit:getWornItems()
            local inv = bandit:getInventory()
            local hv = bandit:getHumanVisual()
            local arrItems = ArrayList.new()
            inv:getAllEvalRecurse(predicateAll, arrItems)

            
            local bandit2 = createZombie(bandit:getX(), bandit:getY(), bandit:getZ(), nil, 0, IsoDirections.fromAngle(bandit:getForwardDirection()))
            local hv2 = bandit2:getHumanVisual()
            bandit2:setFemale(bandit:isFemale())
            hv2:setSkinTextureName(hv:getSkinTexture())
            hv2:setHairModel(hv:getHairModel())
            hv2:setBeardModel(hv:getHairModel())
            hv2:setHairColor(hv:getHairColor()) 
            hv2:setBeardColor(hv:getBeardColor())

            for it, _ in pairs(BanditUtils.ItemVisuals) do
                if ZombRand(3) == 0 and it:embodies("ZedDmg") then
                    hv2:addBodyVisualFromItemType(it)
                end
            end
    
            local maxIndex = BloodBodyPartType.MAX:index()
            for i = 0, maxIndex - 1 do
                local part = BloodBodyPartType.FromIndex(i)
                hv2:setBlood(part, 1)
                hv2:setDirt(part, 1)
            end
            
            bandit2:setWornItems(wornItems)
            bandit2:setAttachedItems(bandit:getAttachedItems())
            bandit2:getModData().isDeadBandit = false

            local body = IsoDeadBody.new(bandit2, false);
            inv2 = body:getContainer()
            for i = 0, wornItems:size() - 1 do
                local wornItem = wornItems:get(i)
                local item = wornItem:getItem()
                inv2:AddItem(item)
            end

            for i = 0, arrItems:size()-1 do
                local item = arrItems:get(i)
                inv2:AddItem(item)
            end

            bandit:removeFromSquare()
            bandit:removeFromWorld()
            
            bandit2:removeFromWorld()
            bandit2:removeFromSquare()
            -- print ("----- CORPSE SWAPPED ------")
        end
    end
    ]]

end

-- Cache FPS once per game minute; add one shard per 2 FPS lost below 30.
local function UpdateCombatSharding()
    combatFPS = getAverageFPS()
    if combatFPS >= 30 then
        combatShardCount = 1
    else
        combatShardCount = mathMin(16, 1 + math.ceil((30 - combatFPS) / 2))
    end
    -- Shared NPC/zombie acquisition count for profiling; retain the dynamic calculation above.
    combatShardCount = 32
    combatPhase = combatPhase % combatShardCount
end

-- Stagger NPC/zombie acquisition; reactions and existing tasks still run every tick.
local function OnCombatTick()
    combatPhase = (combatPhase + 1) % combatShardCount
end

local function perf()
    print ("BANDIT UPDATE REPORT: invocations: " .. "short: " .. iter1 .. "( " .. sum1.. "), medium: " .. iter2 .. "(" .. sum2 .. "), long: " .. iter3 .. "(" .. sum3.. ")")
    iter1 = 0
    iter2 = 0
    iter3 = 0
    sum1 = 0
    sum2 = 0
    sum3 = 0
end

Events.OnZombieUpdate.Remove(OnBanditUpdate)
Events.OnZombieUpdate.Add(OnBanditUpdate)

Events.OnTick.Remove(OnCombatTick)
Events.OnTick.Add(OnCombatTick)

Events.EveryOneMinute.Remove(UpdateCombatSharding)
Events.EveryOneMinute.Add(UpdateCombatSharding)

Events.OnHitZombie.Remove(OnHitZombie)
Events.OnHitZombie.Add(OnHitZombie)

Events.OnZombieDead.Remove(OnZombieDead)
Events.OnZombieDead.Add(OnZombieDead)

-- Events.EveryOneMinute.Remove(perf)
-- Events.EveryOneMinute.Add(perf)