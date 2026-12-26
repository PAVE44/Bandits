BanditCompatibility = BanditCompatibility or {}

-- compatibility wrappers

BanditCompatibility.GetGameVersion = function()
    return 42
end

BanditCompatibility.GetConfigPath = function()
    return "bandits" .. getFileSeparator() -- that'll be common/bandits/
end

BanditCompatibility.GetModPrefix = function()
    return "\\"
end

BanditCompatibility.GetLegacyItem = function(itemFullType)
    return itemFullType
end

BanditCompatibility.SetRandomCondition = function(item, m)
    item:setCondition(ZombRand(item:getConditionMax() * m) + 1)

    if item:hasHeadCondition() then
        item:setHeadCondition(ZombRand(item:getHeadConditionMax() * 0.8) + 1)
    end
    return item
end

BanditCompatibility.GetClickedSquare = function()
    local fetch = ISWorldObjectContextMenu.fetchVars
    return fetch.clickedSquare
end

BanditCompatibility.GetGuardpostKey = function()
    local options = PZAPI.ModOptions:getOptions("Bandits")
    return options:getOption("POSTS"):getValue()
end

BanditCompatibility.InstanceItem = function(itemFullType)
    local item
    if not itemFullType then
        print ("[BANDITS][WARN] Instance item no item type specified!")
        return
    end

    item = instanceItem(itemFullType)

    if item then
        return item
    else
        print ("[BANDITS][WARN] Item " .. itemFullType .. " not found!")
    end
end

BanditCompatibility.Splash = function(bandit, item, zombie)
    local splatNo = item:getSplatNumber()
    for i=0, splatNo do
        bandit:splatBlood(3, 0.3)
    end
    bandit:splatBloodFloorBig()
    bandit:playBloodSplatterSound()

        --[[
        local test = IsoZombieGiblets.GibletType
        for i=1, 2 do
            IsoZombieGiblets.new(
                "A",
                bandit:getCell(),
                bandit:getX(),
                bandit:getY(),
                bandit:getZ() + 0.5,
                bandit:getHitDir():getX() * ZombRandFloat(0, 0.5),
                bandit:getHitDir():getY() * ZombRandFloat(0, 0.5)
            )
        end
        
        local rwb = getWorld():getRandomizedWorldBase()
        rwb:addTrailOfBlood(bandit:getX(), bandit:getY(), bandit:getZ() + 0.6, 34, 14)
        ]]

end

BanditCompatibility.PlayerVoiceSound = function(player, sound)
    player:playerVoiceSound(sound)
end

BanditCompatibility.StartMuzzleFlash = function(shooter)
    local patched = shooter.isBanditMuzzleFlashPatch
    if patched then
        shooter:startMuzzleFlash()
    else
        -- muzzle light
        local square = shooter:getSquare()
        local lightSource = IsoLightSource.new(square:getX(), square:getY(), square:getZ(), 0.8, 0.8, 0.7, 18, 1)
        getCell():addLamppost(lightSource)

        -- muzzle flash sprite, client-rendered per shooter (see BanditProjectile.lua)
        if BanditMuzzleFlash then
            BanditMuzzleFlash.Add(shooter:getX(), shooter:getY(), shooter:getZ(), shooter:getDirectionAngle())
        end
    end
end

BanditCompatibility.IsReanimatedForGrappleOnly = function(zombie)
    return zombie:isReanimatedForGrappleOnly()
end

BanditCompatibility.IsRagdoll = function(zombie)
    return zombie:isRagdoll()
end

BanditCompatibility.AddZombiesInOutfit = function(x, y, z, outfit, femaleChance, crawler, isFallOnFront, isFakeDead, knockedDown, isInvulnerable, isSitting, health)
    return addZombiesInOutfit(x, y, z, 1, outfit, femaleChance, crawler, isFallOnFront, isFakeDead, knockedDown, isInvulnerable, isSitting, health)
end

BanditCompatibility.AddId = function(zombie, fullname)
    local itemName = "Base.IDcard"
    if zombie:isFemale() then itemName = "Base.IDcard_Female" end
    local item = instanceItem(itemName)
    item:setName("ID Card:" .. fullname)
    zombie:addItemToSpawnAtDeath(item)
end

-- A reloaded Lua module or saved body must initialize suppression again.
local soundSuppressionToken = {}

BanditCompatibility.ResetZombieSoundSuppression = function(bandit)
    bandit:getModData().banditSoundSuppression = nil
end

BanditCompatibility.SurpressZombieSounds = function(bandit)
    local desc = bandit:getDescriptor()
    local modData = bandit:getModData()
    local prefix = desc:getVoicePrefix()
    if modData.banditSoundSuppression == soundSuppressionToken and prefix == "NotAZombie" then return end

    modData.banditSoundSuppression = nil
    if prefix ~= "NotAZombie" then desc:setVoicePrefix("NotAZombie") end
    local emitter = bandit:getEmitter()
    emitter:stopSoundByName("FemaleZombieVoiceA")
    emitter:stopSoundByName("FemaleZombieVoiceB")
    emitter:stopSoundByName("FemaleZombieVoiceC")
    emitter:stopSoundByName("FemaleZombieSprinterVoiceA")
    emitter:stopSoundByName("FemaleZombieSprinterVoiceB")
    emitter:stopSoundByName("MaleZombieVoiceA")
    emitter:stopSoundByName("MaleZombieVoiceB")
    emitter:stopSoundByName("MaleZombieVoiceC")
    emitter:stopSoundByName("MaleZombieSprinterVoiceA")
    emitter:stopSoundByName("MaleZombieSprinterVoiceB")
    modData.banditSoundSuppression = soundSuppressionToken
end

BanditCompatibility.HaveRoofFull = function(square)
    return square:haveRoofFull()
end

BanditCompatibility.GetMovementSpeed = function(object)
    local tempo = IsoGameCharacter.getTempo()
    tempo:setX(object:getX() - object:getLastX())
    tempo:setY(object:getY() - object:getLastY())
    return tempo:getLength()
end

BanditCompatibility.GetScopeRange = function(scope)
    return scope:getMaxSightRange()
end

BanditCompatibility.GetMaxRange = function(weapon)
    local wrange = weapon:getMaxRange()
    local scope = weapon:getWeaponPart("Scope")
    if scope then
        wrange = wrange + scope:getMaxSightRange()
    end
    return wrange
end

BanditCompatibility.UsesExternalMagazine = function(weapon)
    return weapon:usesExternalMagazine()
end

BanditCompatibility.setParameterValueByName = function(emitter, sid, name, mat)
    emitter:setParameterValueByName(sid, name, mat)
    return false
end

BanditCompatibility.UpdateCompatibility = function()
    if not getActivatedMods():contains('\66\97\110'..'\100\105\116\115\50') then
        Bandit.Engine = false
    end
end
Events.EveryTenMinutes.Add(BanditCompatibility.UpdateCompatibility)

BanditCompatibility.GetBodyLocations = function(weapon)
    return {
        Head = {"Hat", "FullHat", "SCBA", "Ears", "EarTop", "Nose"},
        Face = {"Mask", "MaskEyes", "Eyes", "RightEye", "LeftEye"},
        Neck = {"Neck", "Necklace", "Necklace_Long", "Scarf", "Gorget"},
        Suit = {"FullSuit", "FullSuitHead", "Boilersuit", "Torso1Legs1", "Dress", "LongDress", "BathRobe", "Tail"},
        TopShirt = {"TankTop", "Tshirt", "ShortSleeveShirt", "Jersey", "Shirt"},
        TopJacket = {"Jacket", "JacketHat", "Jacket_Down", "JacketHat_Bulky", "Jacket_Bulky", "JacketSuit", "FullTop"},
        TopExtra = {"TorsoExtraVest", "VestTexture", "TorsoExtraVestBullet", "Cuirass", "Sweater", "SweaterHat", "TorsoExtra"},
        Underwear = {"Underwear", "UnderwearBottom", "UnderwearTop", "UnderwearExtra1", "UnderwearExtra2", "Codpiece"},
        TopArmor = {"ShoulderpadRight", "ShoulderpadLeft", "ForeArm_Right", "ForeArm_Left", "Elbow_Right", "Elbow_Left"},
        Hands = {"Hands", "HandsRight", "HandsLeft", "RightWrist", "Right_MiddleFinger", "Right_RingFinger", "LeftWrist", "Left_MiddleFinger", "Left_RingFinger"},
        Bags = {"FannyPackFront", "FannyPackBack", "Webbing", "Satchel", "Back"},
        Holsters = {"AmmoStrap", "AnkleHolster", "BeltExtra", "ShoulderHolster"},
        Bottom = {"Pants", "Pants_Skinny", "PantsExtra", "Legs1", "ShortPants", "ShortsShort", "LongSkirt", "Skirt"},
        BottomArmor = {"Thigh_Right", "Thigh_Left", "Knee_Right", "Knee_Left", "Calf_Right", "Calf_Left"},
        Feet = {"Socks", "Shoes"}
    }
end

BanditCompatibility.GetBodyLocationsOrdered = function()
    return {
        "UnderwearBottom", "UnderwearTop", "UnderwearExtra1", "UnderwearExtra2", "Underwear", "Codpiece", "Torso1Legs1", "Legs1",
        "Ears", "EarTop", "Nose", "Hat", "FullHat", "SCBA",
        "Mask", "MaskEyes", "Eyes", "RightEye", "LeftEye",
        "Neck", "Necklace", "Necklace_Long", "Gorget", "Scarf",
        "Pants", "Pants_Skinny", "PantsExtra", "ShortPants", "ShortsShort", "LongSkirt", "Skirt", "Dress", "LongDress",
        "TankTop", "Tshirt", "ShortSleeveShirt", "Shirt", "Jersey",
        "VestTexture", "Sweater", "SweaterHat", "TorsoExtraVest", "Cuirass", "TorsoExtra",
        "Jacket", "JacketHat", "Jacket_Down", "JacketHat_Bulky", "Jacket_Bulky", "JacketSuit", "FullTop",
        "RightWrist", "Right_MiddleFinger", "Right_RingFinger", "LeftWrist", "Left_MiddleFinger", "Left_RingFinger", "Hands", "HandsRight", "HandsLeft",
        "BathRobe", "FullSuit", "FullSuitHead", "Boilersuit", "Tail", "TorsoExtraVestBullet",
        "ShoulderpadRight", "ShoulderpadLeft", "Elbow_Right", "Elbow_Left", "ForeArm_Right", "ForeArm_Left",
        "Thigh_Right", "Thigh_Left", "Knee_Right", "Knee_Left", "Calf_Right", "Calf_Left",
        "FannyPackFront", "FannyPackBack", "Webbing", "Satchel", "Back",
        "AmmoStrap", "AnkleHolster", "BeltExtra", "ShoulderHolster",
        "Socks", "Shoes"
    }
end