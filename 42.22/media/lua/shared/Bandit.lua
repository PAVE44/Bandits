Bandit = Bandit or {}

Bandit.SoundTab = Bandit.SoundTab or {}
Bandit.SoundTab.SPOTTED =           {prefix = "ZSSpotted_", chance = 70, randMax = 6, length = 10}
Bandit.SoundTab.HIT =               {prefix = "ZSHit_", chance = 100, randMax = 14, length = 0.1}
Bandit.SoundTab.BREACH =            {prefix = "ZSBreach_", chance = 80, randMax = 6, length = 10}
Bandit.SoundTab.RELOADING =         {prefix = "ZSReloading_", chance = 80, randMax = 6, length = 4}
Bandit.SoundTab.CAR =               {prefix = "ZSCar_", chance = 90, randMax = 6, length = 4}
Bandit.SoundTab.DEATH =             {prefix = "ZSDeath_", chance = 70, randMax = 8, length = 6}
Bandit.SoundTab.DEAD =              {prefix = "ZSDead_", chance = 100, randMax = 6, length = 3}
Bandit.SoundTab.BURN =              {prefix = "ZSBurn_", chance = 100, randMax = 3, length = 8}
Bandit.SoundTab.DRAGDOWN =          {prefix = "ZSDragdown_", chance = 100, randMax = 3, length = 8}
Bandit.SoundTab.INSIDE =            {prefix = "ZSInside_", chance = 25, randMax = 3, length = 25}
Bandit.SoundTab.OUTSIDE =           {prefix = "ZSOutside_", chance = 25, randMax = 3, length = 25}
Bandit.SoundTab.UPSTAIRS =          {prefix = "ZSUpstairs_", chance = 25, randMax = 1, length = 25}
Bandit.SoundTab.ROOM_KITCHEN =      {prefix = "ZSRoom_Kitchen_", chance = 25, randMax = 1, length = 25}
Bandit.SoundTab.ROOM_BATHROOM =     {prefix = "ZSRoom_Bathroom_", chance = 25, randMax = 1, length = 25}
Bandit.SoundTab.DEFENDER_SPOTTED =  {prefix = "ZSDefender_Spot_", chance = 80, randMax = 4, length = 8}
Bandit.SoundTab.THIEF_SPOTTED =     {prefix = "ZSThief_Spot_", chance = 80, randMax = 6, length = 12}

Bandit.SoundStopList = Bandit.SoundStopList or {}
table.insert(Bandit.SoundStopList, "BeginRemoveBarricadePlank")
table.insert(Bandit.SoundStopList, "BlowTorch")
table.insert(Bandit.SoundStopList, "GeneratorAddFuel")
table.insert(Bandit.SoundStopList, "GeneratorRepair")
table.insert(Bandit.SoundStopList, "GetWaterFromTapMetalBig")

Bandit.VisualDamage = {}

Bandit.VisualDamage.Melee = {"ZedDmg_BACK_Slash", "ZedDmg_BellySlashLeft", "ZedDmg_BellySlashRight", "ZedDmg_BELLY_Slash", 
                             "ZedDmg_ChestSlashLeft", "ZedDmg_CHEST_Slash", "ZedDmg_FaceSkullLeft", "ZedDmg_FaceSkullRight", 
                             "ZedDmg_HeadSlashCentre01", "ZedDmg_HeadSlashCentre02", "ZedDmg_HeadSlashCentre03", "ZedDmg_HeadSlashLeft01", 
                             "ZedDmg_HeadSlashLeft02", "ZedDmg_HeadSlashLeft03", "ZedDmg_HeadSlashLeftBack01", "ZedDmg_HeadSlashLeftBack02", 
                             "ZedDmg_HeadSlashRight01", "ZedDmg_HeadSlashRight02", "ZedDmg_HeadSlashRight03", "ZedDmg_HeadSlashRightBack01", 
                             "ZedDmg_HeadSlashRightBack02", "ZedDmg_HEAD_Skin", "ZedDmg_HEAD_Slash", "ZedDmg_Mouth01", 
                             "ZedDmg_Mouth02", "ZedDmg_MouthLeft", "ZedDmg_MouthRight", "ZedDmg_NoChin", 
                             "ZedDmg_NoEarLeft", "ZedDmg_NoEarRight", "ZedDmg_NoNose", "ZedDmg_ShoulderSlashLeft", 
                             "ZedDmg_ShoulderSlashRight", "ZedDmg_SkullCap", "ZedDmg_SkullUpLeft", "ZedDmg_SkullUpRight"}

Bandit.VisualDamage.Gun = {"ZedDmg_BulletBelly01", "ZedDmg_BulletBelly02", "ZedDmg_BulletBelly03", "ZedDmg_BulletChest01", 
                           "ZedDmg_BulletChest02", "ZedDmg_BulletChest03", "ZedDmg_BulletChest04", "ZedDmg_BulletFace01",
                           "ZedDmg_BulletFace02", "ZedDmg_BulletForehead01", "ZedDmg_BulletForehead02", "ZedDmg_BulletForehead03",
                           "ZedDmg_BulletLeftTemple", "ZedDmg_BulletRightTemple", "ZedDmg_BELLY_Bullet", "ZedDmg_BELLY_Shotgun",
                           "ZedDmg_CHEST_Bullet", "ZedDmg_CHEST_Shotgun", "ZedDmg_HEAD_Bullet", "ZedDmg_HEAD_Shotgun",
                           "ZedDmg_ShotgunBelly", "ZedDmg_ShotgunChestCentre", "ZedDmg_ShotgunChestLeft", "ZedDmg_ShotgunChestRight",
                           "ZedDmg_ShotgunFaceFull", "ZedDmg_ShotgunFaceLeft", "ZedDmg_ShotgunFaceRight", "ZedDmg_ShotgunLeft",
                           "ZedDmg_ShotgunRight"}

Bandit.Expertise = {}
Bandit.Expertise.Assasin = 1
Bandit.Expertise.Breaker = 2
Bandit.Expertise.Electrician = 3
Bandit.Expertise.Cook = 4
Bandit.Expertise.Goblin = 5
Bandit.Expertise.Infected = 6
Bandit.Expertise.Mechanic = 7
Bandit.Expertise.Medic = 8
Bandit.Expertise.Recon = 9
Bandit.Expertise.Thief = 10
Bandit.Expertise.Repairman = 11
Bandit.Expertise.Tracker = 12
Bandit.Expertise.Trapper = 13
Bandit.Expertise.Traitor = 14
Bandit.Expertise.Sacrificer = 15
Bandit.Expertise.Zombiemaster = 16

Bandit.ColorSets = {
    ["Classic elegance"] = {
        {r=36, g=59, b=85},
        {r=245, g=243, b=238},
        {r=193, g=154, b=107}
    },
    ["Earthy tones"] = {
        {r=96, g=107, b=69},
        {r=216, g=195, b=165},
        {r=96, g=69, b=45}
    },
    ["Urban casual"] = {
        {r=56, g=60, b=64},
        {r=114, g=47, b=64},
        {r=191, g=195, b=199}
    },
    ["Coastal"] = {
        {r=135, g=182, b=213},
        {r=216, g=195, b=165},
        {r=245, g=243, b=238}
    },
    ["Autumn"] = {
        {r=163, g=79, b=50},
        {r=73, g=53, b=42},
        {r=233, g=223, b=200}
    },
    ["Modern minimal"] = {
        {r=34, g=34, b=34},
        {r=154, g=154, b=147},
        {r=234, g=230, b=220}
    },
    ["Forest"] = {
        {r=41, g=76, b=58},
        {r=181, g=139, b=90},
        {r=240, g=233, b=216}
    },
    ["Refined casual"] = {
        {r=40, g=91, b=90},
        {r=168, g=153, b=133},
        {r=233, g=223, b=200}
    },
    ["Warm contrast"] = {
        {r=188, g=98, b=69},
        {r=41, g=59, b=86},
        {r=215, g=194, b=163}
    },
    ["Scandinavian"] = {
        {r=120, g=149, b=168},
        {r=197, g=201, b=201},
        {r=66, g=71, b=75}
    },
    ["Military inspired"] = {
        {r=133, g=128, b=90},
        {r=37, g=37, b=37},
        {r=213, g=194, b=161}
    },
    ["Burgundy elegance"] = {
        {r=112, g=47, b=66},
        {r=66, g=66, b=66},
        {r=217, g=203, b=181}
    },
    ["Mediterranean"] = {
        {r=70, g=107, b=145},
        {r=186, g=104, b=77},
        {r=240, g=233, b=218}
    },
    ["Muted sophistication"] = {
        {r=154, g=166, b=139},
        {r=89, g=67, b=55},
        {r=240, g=232, b=214}
    },
    ["Winter"] = {
        {r=32, g=45, b=69},
        {r=113, g=53, b=71},
        {r=197, g=200, b=202}
    },
    ["Natural simplicity"] = {
        {r=115, g=123, b=80},
        {r=228, g=216, b=194},
        {r=80, g=59, b=48}
    },
    ["Contemporary"] = {
        {r=83, g=107, b=128},
        {r=166, g=108, b=67},
        {r=59, g=61, b=64}
    },
    ["Warm neutrals"] = {
        {r=81, g=57, b=46},
        {r=191, g=149, b=103},
        {r=240, g=229, b=210}
    },
    ["Subtle colour"] = {
        {r=184, g=135, b=135},
        {r=104, g=112, b=75},
        {r=65, g=65, b=65}
    },
    ["Bold casual"] = {
        {r=196, g=154, b=53},
        {r=38, g=61, b=89},
        {r=80, g=58, b=44}
    },
    ["Dusty rose"] = {
        {r=196, g=143, b=152},
        {r=65, g=65, b=71},
        {r=217, g=200, b=181}
    },
    ["Rose elegance"] = {
        {r=184, g=117, b=131},
        {r=99, g=63, b=89},
        {r=240, g=232, b=220}
    },
    ["Lavender casual"] = {
        {r=169, g=154, b=197},
        {r=89, g=109, b=133},
        {r=199, g=199, b=202}
    },
    ["Violet contrast"] = {
        {r=101, g=68, b=119},
        {r=189, g=149, b=107},
        {r=238, g=226, b=204}
    },
    ["Mauve sophistication"] = {
        {r=167, g=125, b=145},
        {r=80, g=59, b=59},
        {r=184, g=176, b=165}
    },
    ["Soft romantic"] = {
        {r=217, g=166, b=172},
        {r=146, g=157, b=130},
        {r=241, g=233, b=221}
    },
    ["Purple elegance"] = {
        {r=89, g=54, b=95},
        {r=193, g=141, b=155},
        {r=198, g=197, b=201}
    },
    ["Rosewood"] = {
        {r=133, g=77, b=89},
        {r=116, g=118, b=83},
        {r=214, g=194, b=165}
    },
    ["Pastel violet"] = {
        {r=184, g=167, b=209},
        {r=129, g=153, b=173},
        {r=239, g=229, b=212}
    },
    ["Berry tones"] = {
        {r=132, g=61, b=97},
        {r=212, g=160, b=169},
        {r=65, g=64, b=71}
    },
    ["Warm mauve"] = {
        {r=188, g=133, b=133},
        {r=150, g=132, b=119},
        {r=80, g=59, b=50}
    },
    ["Midnight violet"] = {
        {r=64, g=51, b=79},
        {r=183, g=127, b=141},
        {r=185, g=187, b=194}
    }
}

local colorSetNames = {}
Bandit.RebuildColorSets = function()
    colorSetNames = {}
    for name in pairs(Bandit.ColorSets) do
        table.insert(colorSetNames, name)
    end
    table.sort(colorSetNames)
end
Bandit.RebuildColorSets()

Bandit.Engine = true

local function predicateAll(item)
    return true
end

local function cleanUpVisuals(bandit)
    local itemVisuals = bandit:getItemVisuals()
    itemVisuals:clear()

    -- Cleanup item visuals
    for i = 0, itemVisuals:size() - 1 do
        local item = itemVisuals:get(i)
        if item then
            for j = 0, maxIndex - 1 do
                local part = BloodBodyPartType.FromIndex(j)
                item:removeHole(j)
                item:setBlood(part, 0)
                item:setDirt(part, 0)
            end
            item:setInventoryItem(nil)
        end
    end

    local banditVisuals = bandit:getHumanVisual()
    banditVisuals:removeDirt()
    banditVisuals:removeBlood()

    -- Cleanup blood/dirt
    local maxIndex = BloodBodyPartType.MAX:index()
    for i = 0, maxIndex - 1 do
        local part = BloodBodyPartType.FromIndex(i)
        banditVisuals:setBlood(part, 0)
        banditVisuals:setDirt(part, 0)
    end

    -- Remove bandit-specific body visuals
    local bodyVisuals = banditVisuals:getBodyVisuals()
    local toRemove, toRemoveCount = {}, 0
    for i = 0, bodyVisuals:size() - 1 do
        local item = bodyVisuals:get(i)
        if item and BanditUtils.ItemVisuals[item:getItemType()] then
            toRemoveCount = toRemoveCount + 1
            toRemove[toRemoveCount] = item:getItemType()
        end
    end
    for i = 1, toRemoveCount do
        banditVisuals:removeBodyVisualFromItemType(toRemove[i])
    end

end

local function applyBody(bandit, brain)
    local banditVisuals = bandit:getHumanVisual()
    if brain.skin then
        banditVisuals:setSkinTextureName(Bandit.GetSkinTexture(brain.female, brain.skin))
        --banditVisuals:setSkinTextureName("MaleCustom")
    end

    if brain.hairType then
        banditVisuals:setHairModel(Bandit.GetHairStyle(brain.female, brain.hairType)) 
    end

    if not bandit:isFemale() and brain.beardType then
        local beardModel = Bandit.GetBeardStyle(brain.female, brain.beardType)
        if beardModel then
            banditVisuals:setBeardModel(beardModel) 
        end
    end

    if brain.hairColor then
        local hairColor = Bandit.GetHairColor(brain.hairColor)
        local icolor = ImmutableColor.new(hairColor.r, hairColor.g, hairColor.b)
        banditVisuals:setHairColor(icolor) 
        banditVisuals:setBeardColor(icolor) 
    end
end

local function applyClothing(bandit, brain)
    -- we will apply out own clothes below
    bandit:getWornItems():clear()

    local itemVisuals = bandit:getItemVisuals()
    itemVisuals:clear()

    -- items must be applied in a good order, hence the double loop
    for _, bodyLocationDef in pairs(BanditCompatibility.GetBodyLocationsOrdered()) do
        for bodyLocation, itemType in pairs(brain.clothing) do
            if bodyLocation == bodyLocationDef then
                local item = BanditCompatibility.InstanceItem(itemType)
                if item then

                    local itemVisual = ItemVisual.new()
                    itemVisual:setItemType(itemType)
                    itemVisual:setClothingItemName(itemType)

                    if item:allowRandomTint() then
                        if brain.tint[bodyLocation] then
                            local color = BanditUtils.dec2rgb(brain.tint[bodyLocation])
                            local immutableColor = ImmutableColor.new(color.r, color.g, color.b, 1)
                            itemVisual:setTint(immutableColor)
                        else
                            local palette = Bandit.ColorSets[colorSetNames[brain.rnd[3] % #colorSetNames + 1]]
                            local hash = 0
                            for i = 1, #bodyLocation do
                                hash = (hash * 31 + string.byte(bodyLocation, i)) % 2147483647
                            end
                            local color = palette[hash % #palette + 1]
                            itemVisual:setTint(ImmutableColor.new(color.r / 255, color.g / 255, color.b / 255, 1))
                        end
                    end

                    itemVisuals:add(itemVisual)
                end
            end
        end
    end

    if brain.bag and brain.bag.name then
        local item = BanditCompatibility.InstanceItem(brain.bag.name)
        if item then
            --[[
            local clothingItem = item:getClothingItem()
            local itemVisual = banditVisuals:addClothingItem(itemVisuals, clothingItem)]]

            local itemVisual = ItemVisual.new()
            itemVisual:setItemType(brain.bag.name)
            itemVisual:setClothingItemName(brain.bag.name)
            local immutableColor = ImmutableColor.new(0.1, 0.1, 0.1, 1)
            itemVisual:setTint(immutableColor)
            itemVisuals:add(itemVisual)
        end
        -- bandit:setWornItem(item:canBeEquipped(), item)
    end
end

local function applyAttachments(bandit, brain)

    -- Cleanup stuck items
    local attachedItems = bandit:getAttachedItems()
    for i = attachedItems:size() - 1, 0, -1 do
        local item = attachedItems:get(i):getItem()
        if item then
            bandit:removeAttachedItem(item)
        end
    end

    if isServer() then return end

    for _, slot in pairs({"primary", "secondary", "melee"}) do

        -- skip attaching wapon if it is already held
        local alreadyHeld = false
        local heldItem = bandit:getPrimaryHandItem()
        if heldItem and heldItem:getFullType() == brain.weapons[slot].name then
            alreadyHeld = true
        end

        if brain.weapons[slot].name and not alreadyHeld then
            local weapon = BanditCompatibility.InstanceItem(brain.weapons[slot].name)

            if weapon then
                weapon = BanditUtils.ModifyWeapon(weapon, brain)

                local attachmentType = weapon:getAttachmentType()

                for _, def in pairs(ISHotbarAttachDefinition) do
                    if def.type == "HolsterRight" or def.type == "Back" or def.type == "SmallBeltLeft" then
                        if def.attachments then
                            for k, v in pairs(def.attachments) do
                                if k == attachmentType then
                                    bandit:setAttachedItem(v, weapon)
                                    weapon:setAttachedToModel(v)
                                    weapon:setAttachedSlotType(def.type)
                                    -- print ("Attaching " .. brain.weapons[slot].name .. " to " .. def.type .. " slot " .. v)
                                    break
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end

function Bandit.Banditize(zombie, brain)
    BanditBrain.Update(zombie, brain)
    BanditCompatibility.ResetZombieSoundSuppression(zombie)
    zombie:setNoTeeth(true)
    zombie:setVariable("Bandit", true)
    zombie:setVariable("Zombie", false)
    zombie:getModData().isDeadBandit = false
    zombie:setVariable("LimpSpeed", 0.80)
    zombie:setVariable("RunSpeed", 0.65 + ZombRandFloat(0, 0.05))
    zombie:setVariable("WalkSpeed", 0.98 + ZombRandFloat(0, 0.05))
    zombie:setVariable("BanditPrimary", "")
    zombie:setVariable("BanditSecondary", "")
    zombie:setWalkType("Walk")
    zombie:setVariable("BanditWalkType", "Walk")

    -- Skips native testDefense, which assumes a player with moodles.
    zombie:setVariable("ZombieHitReaction", "Chainsaw")
    zombie:setVariable("NoLungeTarget", true)
    zombie:getEmitter():stopAll()
    zombie:setPrimaryHandItem(nil)
    zombie:setSecondaryHandItem(nil)
    zombie:resetEquippedHandsModels()
    zombie:clearAttachedItems()
    zombie:setTurnAlertedValues(-5, 5)
    zombie:getModData().brainId = brain.id
    zombie:getDescriptor():setVoicePrefix("Bandit")
    BanditZombie.Update(zombie)
end

function Bandit.Zombify(bandit)
    BanditCompatibility.ResetZombieSoundSuppression(bandit)
    bandit:setNoTeeth(false)
    bandit:setUseless(false)
    bandit:setVariable("Bandit", false)
    bandit:setVariable("Zombie", true)
    bandit:setVariable("BanditPrimary", "")
    bandit:setVariable("BanditSecondary", "")
    bandit:setVariable("BanditWalkType", "")
    bandit:setPrimaryHandItem(nil)
    bandit:setSecondaryHandItem(nil)
    bandit:resetEquippedHandsModels()
    bandit:clearAttachedItems()
    bandit:getModData().brainId = nil

    local sprinterPercentage = SandboxVars.ZombieLore.SprinterPercentage
    if sprinterPercentage then
        if ZombRand(100) < sprinterPercentage then
            local variant = 1 + ZombRand(5)
            if variant == 1 then
                bandit:setWalkType("sprint1")
            elseif variant == 2 then
                bandit:setWalkType("sprint2")
            elseif variant == 3 then
                bandit:setWalkType("sprint3")
            elseif variant == 4 then
                bandit:setWalkType("sprint4")
            else
                bandit:setWalkType("sprint")
            end
        else
            bandit:setWalkType("2")
        end
    else
        bandit:setWalkType("2")
    end

    local prefix = "MaleZombie"
    if bandit:isFemale() then
        prefix = "FemaleZombie"
    end
    local desc = bandit:getDescriptor()
    desc:setVoicePrefix(prefix)

    local skinMap = {
        ["MaleBody01"] = "M_ZedBody01_level1",
        ["MaleBody01a"] = "M_ZedBody01_level1",
        ["MaleBody02"] = "M_ZedBody02_level1",
        ["MaleBody02a"] = "M_ZedBody02_level1",
        ["MaleBody03"] = "M_ZedBody03_level1",
        ["MaleBody03a"] = "M_ZedBody03_level1",
        ["MaleBody04"] = "M_ZedBody03_level1",
        ["MaleBody04a"] = "M_ZedBody03_level1",
        ["MaleBody05"] = "M_ZedBody04_level1",
        ["MaleBody05a"] = "M_ZedBody04_level1",
        ["FemaleBody01"] = "F_ZedBody01_level1",
        ["FemaleBody02"] = "F_ZedBody02_level1",
        ["FemaleBody03"] = "F_ZedBody03_level1",
        ["FemaleBody04"] = "F_ZedBody03_level1",
        ["FemaleBody05"] = "F_ZedBody04_level1",
    }

    local hv = bandit:getHumanVisual()
    local skin = hv:getSkinTexture()
    if skinMap[skin] then
        hv:setSkinTextureName(skinMap[skin])
    end
    bandit:resetModel()

    BanditBrain.Remove(bandit)
    BanditZombie.Update(bandit)
end

function Bandit.ForceSyncPart(zombie, syncData)
    sendClientCommand(getSpecificPlayer(0), 'Commands', 'BanditUpdatePart', syncData)
end

function Bandit.ApplyClothing(bandit, brain)
    applyClothing(bandit, brain)
    bandit:resetModel()
    -- Bandit.UpdateItemsToSpawnAtDeath(bandit, brain)
end

function Bandit.ApplyBody(bandit, brain)
    applyBody(bandit, brain)
    bandit:resetModel()
end

function Bandit.ApplyAttachments(bandit, brain)
    applyAttachments(bandit, brain)
    bandit:resetModel()
end

local function copyDeathValue(value, copies)
    local valueType = type(value)
    if valueType == "number" or valueType == "string" or valueType == "boolean" then
        return value
    end
    if valueType ~= "table" then return nil end

    copies = copies or {}
    if copies[value] then return copies[value] end

    local result = {}
    copies[value] = result
    for key, childValue in pairs(value) do
        local copiedKey = copyDeathValue(key, copies)
        local copiedValue = copyDeathValue(childValue, copies)
        if copiedKey ~= nil and copiedValue ~= nil then
            result[copiedKey] = copiedValue
        end
    end
    return result
end

function Bandit.MakeDeathSnapshot(brain)
    if not brain then return nil end

    local snapshot = {}
    local transient = {
        tasks = true,
        origin = true,
        virtual = true,
        remote = true,
        recycle = true,
        lastSeen = true,
        bornCoords = true,
        spawnedAtMs = true,
        needRestore = true
    }
    for key, value in pairs(brain) do
        if not transient[key] then
            snapshot[key] = copyDeathValue(value)
        end
    end
    return snapshot
end

function Bandit.PrepareDeathVisuals(bandit)
    if bandit:isUsingWornItems() then return end

    bandit:getWornItems():setFromItemVisuals(bandit:getItemVisuals())
    bandit:onWornItemsChanged()
    bandit:resetModelNextFrame()
end

local function populateMaterializedDeathBag(bandit, generatedBag)
    if not generatedBag then return end

    local inventory = bandit:getInventory()
    local materializedBag = inventory:getItemFromType(generatedBag:getFullType())
    if not materializedBag or not materializedBag:getInventory() then
        inventory:AddItem(generatedBag)
        return
    end

    local generatedInventory = generatedBag:getInventory()
    if not generatedInventory then return end

    local targetInventory = materializedBag:getInventory()
    local generatedItems = generatedInventory:getItems()
    for i = generatedItems:size() - 1, 0, -1 do
        targetInventory:AddItem(generatedItems:get(i))
    end
    materializedBag:getModData().preserve = true
end

function Bandit.PrepareDeathInventory(bandit, brain)
    local modData = bandit:getModData()
    if modData.deathInventoryPrepared then
        return modData.braindead
    end

    local snapshot = Bandit.MakeDeathSnapshot(brain or modData.braindead)
    if not snapshot then return nil end

    modData.braindead = snapshot
    modData.brainId = snapshot.id
    modData.isDeadBandit = true

    BanditBrain.Update(bandit, snapshot)
    Bandit.ApplyBody(bandit, snapshot)
    Bandit.ApplyClothing(bandit, snapshot)
    local generatedBag = Bandit.UpdateItemsToSpawnAtDeath(bandit, snapshot)
    bandit:DoZombieInventory()
    populateMaterializedDeathBag(bandit, generatedBag)

    BanditBrain.Remove(bandit)

    modData.deathInventoryPrepared = true
    return snapshot
end

-- applies human look for a banditized zombie
function Bandit.ApplyVisuals(bandit, brain)
    if not bandit then return end
    if not brain.cid then return end

    local banditVisuals = bandit:getHumanVisual()
    if not banditVisuals then return end

    local skin = banditVisuals:getSkinTexture()
    if not skin or skin:find("^FemaleBody") or skin:find("^MaleBody") then return end
    --if not skin or skin:find("^MaleCustom") then return end

    bandit:setFemaleEtc(brain.female)
    bandit:setHealth(brain.health)

    cleanUpVisuals(bandit)
    applyBody(bandit, brain)
    applyClothing(bandit, brain)
    applyAttachments(bandit, brain)

    -- Reset model to apply changes
    bandit:resetModel()

    -- Bandit.UpdateItemsToSpawnAtDeath(bandit, brain)
end

function Bandit.AddTask(zombie, task)
    local brain = BanditBrain.Get(zombie)
    if brain then

        if #brain.tasks > 9 then
            print ("[BANDITS][WARN] Task queue too big, flushing!")
            brain.tasks = {}
        end

        table.insert(brain.tasks, task)
        -- BanditBrain.Update(zombie, brain)
    end
end

function Bandit.AddTaskFirst(zombie, task)
    local brain = BanditBrain.Get(zombie)
    if brain then

        if #brain.tasks > 9 then
            print ("[BANDITS][WARN] Task queue too big, flushing!")
            brain.tasks = {}
        end

        table.insert(brain.tasks, 1, task)
        -- BanditBrain.Update(zombie, brain)
    end
end

function Bandit.GetTask(zombie)
    local brain = BanditBrain.Get(zombie)
    if brain then
        if #brain.tasks > 0 then
            return brain.tasks[1]
        end
    end
    return nil
end

function Bandit.HasTask(zombie)
    local brain = BanditBrain.Get(zombie)
    if brain then
        return BanditBrain.HasTask(brain)
    end
end

function Bandit.HasTaskType(zombie, taskType)
    local brain = BanditBrain.Get(zombie)
    if brain then
        return BanditBrain.HasTaskType(brain, taskType)
    end
end

function Bandit.HasMoveTask(zombie)
    local brain = BanditBrain.Get(zombie)
    if brain then
        return BanditBrain.HasMoveTask(brain)
    end
end

function Bandit.HasActionTask(zombie)
    local brain = BanditBrain.Get(zombie)
    if brain then
        return BanditBrain.HasActionTask(brain)
    end
end

function Bandit.UpdateTask(zombie, task)
    local brain = BanditBrain.Get(zombie)
    if brain then
        table.remove(brain.tasks, 1)
        table.insert(brain.tasks, 1, task)
        --BanditBrain.Update(zombie, brain)
    end
end

function Bandit.RemoveTask(zombie)
    local brain = BanditBrain.Get(zombie)
    if brain then
        table.remove(brain.tasks, 1)
        -- BanditBrain.Update(zombie, brain)
    end
end

function Bandit.ClearTasks(zombie)
    local brain = BanditBrain.Get(zombie)
    if brain then
        local newtasks = {}
        for _, task in pairs(brain.tasks) do
            if task.lock == true then
                table.insert(newtasks, task)
            end
        end

        brain.tasks = newtasks
        -- BanditBrain.Update(zombie, brain)
    end

    local emitter = zombie:getEmitter()
    local stopList = Bandit.SoundStopList

    for _, stopSound in pairs(stopList) do
        if emitter:isPlaying(stopSound) then
            emitter:stopSoundByName(stopSound)
        end
    end
end

function Bandit.ClearMoveTasks(zombie)
    local brain = BanditBrain.Get(zombie)
    if brain then
        local newtasks = {}
        for _, task in pairs(brain.tasks) do
            if task.action ~= "Move" and task.action ~= "GoTo" then
                table.insert(newtasks, task)
            end
        end

        brain.tasks = newtasks
        -- BanditBrain.Update(zombie, brain)
    end
end

function Bandit.ClearOtherTasks(zombie, exception)
    local brain = BanditBrain.Get(zombie)
    if brain then
        local newtasks = {}
        for _, task in pairs(brain.tasks) do
            if task.lock == true or task.action == exception then
                table.insert(newtasks, task)
            end
        end

        brain.tasks = newtasks
        -- BanditBrain.Update(zombie, brain)
    end
end

function Bandit.UpdateEndurance(zombie, delta)
    local brain = BanditBrain.Get(zombie)
    if brain then
        if not brain.endurance then brain.endurance = 1.00 end
        brain.endurance = brain.endurance + delta
        if brain.endurance < 0 then brain.endurance = 0 end
        if brain.endurance > 1 then brain.endurance = 1 end
        -- BanditBrain.Update(zombie, brain)
    end
end

function Bandit.GetInfection(zombie)
    local brain = BanditBrain.Get(zombie)
    if brain then
        if not brain.infection then brain.infection = 0 end
        return brain.infection
    end
    return nil
end

function Bandit.UpdateInfection(zombie, delta)
    local brain = BanditBrain.Get(zombie)
    if brain then
        if not brain.infection then brain.infection = 0 end
        brain.infection = brain.infection + delta
        -- if brain.infection > 90 then print (brain.infection) end
        -- BanditBrain.Update(zombie, brain)
    end
end

function Bandit.ForceStationary(zombie, stationary)
    local brain = BanditBrain.Get(zombie)
    if brain then
        brain.stationary = stationary
        -- BanditBrain.Update(zombie, brain)
    end
end

function Bandit.IsForceStationary(zombie)
    local brain = BanditBrain.Get(zombie)
    if brain then
        return brain.stationary
    end
end

function Bandit.SetNearFire(zombie, nearFire)
    local brain = BanditBrain.Get(zombie)
    if brain then
        brain.nearFire = nearFire
        -- BanditBrain.Update(zombie, brain)
    end
end

function Bandit.IsNearFire(zombie)
    local brain = BanditBrain.Get(zombie)
    if brain then
        return brain.nearFire
    end
end

function Bandit.SetSleeping(zombie, sleeping)
    local brain = BanditBrain.Get(zombie)
    if brain then
        brain.sleeping = sleeping
        -- BanditBrain.Update(zombie, brain)
    end
end

function Bandit.IsSleeping(zombie)
    local brain = BanditBrain.Get(zombie)
    if brain then
        return brain.sleeping
    end
end

function Bandit.SetAim(zombie, aim)
    local brain = BanditBrain.Get(zombie)
    if brain then
        brain.aim = aim
        -- BanditBrain.Update(zombie, brain)
    end
end

function Bandit.IsAim(zombie)
    local brain = BanditBrain.Get(zombie)
    if brain then
        return brain.aim
    end
end

function Bandit.SetMoving(zombie, moving)
    local brain = BanditBrain.Get(zombie)
    if brain then
        brain.moving = moving
        -- BanditBrain.Update(zombie, brain)
    end
end

function Bandit.IsMoving(zombie)
    local brain = BanditBrain.Get(zombie)
    if brain then
        return brain.moving
    end
end


function Bandit.HasExpertise(zombie, exp)
    local brain = BanditBrain.Get(zombie)
    if brain and brain.exp then
        for _, v in pairs(brain.exp) do
            if v == exp then return true end
        end
    end
    return false
end

-- Functions that require brain sync below

-- Bandit ownership
function Bandit.GetMaster(zombie)
    local brain = BanditBrain.Get(zombie)
    if brain then
        return brain.master
    end
end

function Bandit.SetMaster(zombie, master)
    local brain = BanditBrain.Get(zombie)
    if brain then
        brain.master = master
        -- BanditBrain.Update(zombie, brain)
        -- sendClientCommand(getPlayer(), 'Commands', 'BanditUpdate', brain)
    end
end

-- Bandit Programs
function Bandit.GetProgram(zombie)
    local brain = BanditBrain.Get(zombie)
    if brain then
        return brain.program
    end
end

function Bandit.SetProgram(zombie, program, programParams)
    local brain = BanditBrain.Get(zombie)
    if brain then
        brain.program = {}
        brain.program.name = program
        brain.program.stage = "Prepare"

        -- BanditBrain.Update(zombie, brain)
    end
    -- sendClientCommand(getPlayer(), 'Commands', 'BanditUpdate', brain)
end

function Bandit.SetProgramStage(zombie, stage)
    local brain = BanditBrain.Get(zombie)
    if brain then
        brain.program.stage = stage
        -- BanditBrain.Update(zombie, brain)
    end
    -- sendClientCommand(getPlayer(), 'Commands', 'BanditUpdate', brain)
end

-- Bandit hostility
function Bandit.SetHostile(zombie, hostile)
    local brain = BanditBrain.Get(zombie)
    if brain then
        brain.hostile = hostile
        -- BanditBrain.Update(zombie, brain)
    end
end

function Bandit.SetHostileP(zombie, hostileP)
    local brain = BanditBrain.Get(zombie)
    if brain then
        brain.hostileP = hostileP
        -- BanditBrain.Update(zombie, brain)
    end
end

function Bandit.IsHostile(zombie)
    local brain = BanditBrain.Get(zombie)
    if brain then
        return brain.hostile or brain.hostileP
    end
end

-- Bandit weapons
function Bandit.GetWeapons(zombie)
    local brain = BanditBrain.Get(zombie)
    if brain then
        return brain.weapons
    end
end

function Bandit.GetBestWeapon(zombie)
    local brain = BanditBrain.Get(zombie)
    if brain then
        local weapons = brain.weapons
        if weapons.primary.bulletsLeft > 0 or 
           (weapons.primary.type == "mag" and weapons.primary.magCount > 0) or 
           (weapons.primary.type == "nomag" and weapons.primary.ammoCount > 0) then

            return weapons.primary.name
        elseif weapons.secondary.bulletsLeft > 0 or 
           (weapons.secondary.type == "mag" and weapons.secondary.magCount > 0) or 
           (weapons.secondary.type == "nomag" and weapons.secondary.ammoCount > 0) then

            return weapons.secondary.name
        else
            return weapons.melee
        end
    end
end

function Bandit.IsOutOfAmmo(zombie)
    local brain = BanditBrain.Get(zombie)
    if brain then
        return BanditBrain.IsOutOfAmmo(brain)
    end
end

function Bandit.IsBareHands(zombie)
    local brain = BanditBrain.Get(zombie)
    if brain then
        return BanditBrain.IsBareHands(brain)
    end
end

function Bandit.SetHands(zombie, itemType)
    local brain = BanditBrain.Get(zombie)
    local primaryItem = BanditCompatibility.InstanceItem(itemType)
    primaryItem = BanditUtils.ModifyWeapon(primaryItem, brain)

    zombie:setPrimaryHandItem(primaryItem)
    zombie:setVariable("BanditPrimary", itemType)

    local hands
    if primaryItem:IsWeapon() then
        local primaryItemType = WeaponType.getWeaponType(primaryItem)

        if primaryItemType == WeaponType.UNARMED then
            hands = "barehand"
        elseif primaryItemType == WeaponType.FIREARM then
            hands = "rifle"
        elseif primaryItemType == WeaponType.HANDGUN then
            hands = "handgun"
        elseif primaryItemType == WeaponType.HEAVY then
            hands = "twohanded"
        elseif primaryItemType == WeaponType.ONE_HANDED then
            hands = "onehanded"
        elseif primaryItemType == WeaponType.SPEAR then
            hands = "spear"
        elseif primaryItemType == WeaponType.TWO_HANDED then
            hands = "twohanded"
        elseif primaryItemType == WeaponType.THROWING then
            hands = "throwing"
        elseif primaryItemType == WeaponType.CHAINSAW then
            hands = "chainsaw"
        else
            hands = "onehanded"
        end
    else
        hands = "item"
    end

    zombie:setVariable("BanditPrimaryType", hands)
end

function Bandit.NeedResupplySlot(zombie, slot)
    local brain = BanditBrain.Get(zombie)
    if brain then
        return BanditBrain.NeedResupplySlot(brain, slot)
    end
end

function Bandit.SetWeapons(zombie, weapons)
    local brain = BanditBrain.Get(zombie)
    if brain then
        brain.weapons = weapons
        -- BanditBrain.Update(zombie, brain)
        -- Bandit.UpdateItemsToSpawnAtDeath(zombie, brain)
        -- sendClientCommand(getPlayer(), 'Commands', 'BanditUpdate', brain)
    end
end

-- This translates weapons, loot, inventory to actual items to be
-- spawned at bandit death
function Bandit.UpdateItemsToSpawnAtDeath(zombie, brain)
    
    local weapons = brain.weapons
    --zombie:setPrimaryHandItem(nil)
    --zombie:resetEquippedHandsModels()
    zombie:clearItemsToSpawnAtDeath()

    -- keyring / id
    if brain.fullname then
        BanditCompatibility.AddId(zombie, brain.fullname)
    end

    -- update inventory
    --[[
    local inventory = zombie:getInventory()
    local items = ArrayList.new()
    inventory:getAllEvalRecurse(predicateAll, items)
    for i=0, items:size()-1 do
        local item = items:get(i)
        item:getModData().preserve = true
        zombie:addItemToSpawnAtDeath(item)
    end
    ]]

    -- update weapons that the bandit has
    if weapons.melee and weapons.melee ~= "Base.BareHands" then 
        local item = BanditCompatibility.InstanceItem(weapons.melee)
        if item then
            item:getModData().preserve = true
            item = BanditCompatibility.SetRandomCondition(item, 0.8)
            zombie:addItemToSpawnAtDeath(item)
        end
    end

    if weapons.primary then
        if weapons.primary.name then

            local gun = BanditCompatibility.InstanceItem(weapons.primary.name)
            if gun then
                gun = BanditUtils.ModifyWeapon(gun, brain)
                gun:getModData().preserve = true
                gun = BanditCompatibility.SetRandomCondition(gun, 0.8)
                zombie:addItemToSpawnAtDeath(gun)
            end

            if weapons.primary.type == "mag" and weapons.primary.magName then
                local mag = BanditCompatibility.InstanceItem(weapons.primary.magName)
                if mag then
                    mag:getModData().preserve = true
                    mag:setCurrentAmmoCount(weapons.primary.bulletsLeft)
                    mag:setMaxAmmo(weapons.primary.magSize)
                    zombie:addItemToSpawnAtDeath(mag)
                end

                for i=1, weapons.primary.magCount do
                    local mag = BanditCompatibility.InstanceItem(weapons.primary.magName)
                    if mag then
                        mag:getModData().preserve = true
                        mag:setCurrentAmmoCount(weapons.primary.magSize)
                        mag:setMaxAmmo(weapons.primary.magSize)
                        zombie:addItemToSpawnAtDeath(mag)
                    end
                end
            elseif weapons.primary.type == "nomag" and weapons.primary.ammoName then
                for i=1, weapons.primary.ammoCount do
                    local ammo = BanditCompatibility.InstanceItem(weapons.primary.ammoName)
                    if ammo then
                        ammo:getModData().preserve = true
                        zombie:addItemToSpawnAtDeath(ammo)
                    end
                end
            end
        end
    end

    if weapons.secondary then
        if weapons.secondary.name then

            local gun = BanditCompatibility.InstanceItem(weapons.secondary.name)
            if gun then
                gun = BanditUtils.ModifyWeapon(gun, brain)
                gun:getModData().preserve = true
                gun = BanditCompatibility.SetRandomCondition(gun, 0.8)
                zombie:addItemToSpawnAtDeath(gun)
            end

            if weapons.secondary.type == "mag" and weapons.secondary.magName then
                local mag = BanditCompatibility.InstanceItem(weapons.secondary.magName)
                if mag then
                    mag:getModData().preserve = true
                    mag:setCurrentAmmoCount(weapons.secondary.bulletsLeft)
                    mag:setMaxAmmo(weapons.secondary.magSize)
                    zombie:addItemToSpawnAtDeath(mag)
                end

                for i=1, weapons.secondary.magCount do
                    local mag = BanditCompatibility.InstanceItem(weapons.secondary.magName)
                    if mag then
                        mag:getModData().preserve = true
                        mag:setCurrentAmmoCount(weapons.secondary.magSize)
                        mag:setMaxAmmo(weapons.secondary.magSize)
                        zombie:addItemToSpawnAtDeath(mag)
                    end
                end
            elseif weapons.secondary.type == "nomag" and weapons.secondary.ammoName then
                for i=1, weapons.secondary.ammoCount do
                    local ammo = BanditCompatibility.InstanceItem(weapons.secondary.ammoName)
                    if ammo then
                        ammo:getModData().preserve = true
                        zombie:addItemToSpawnAtDeath(ammo)
                    end
                end
            end
        end
    end

    if brain.keys then
        for _, keyId in pairs(brain.keys) do
            local item = BanditCompatibility.InstanceItem("Base.Key1")
            item:setKeyId(keyId)
            item:setName("Unknown Key")
            item:getModData().preserve = true
            zombie:addItemToSpawnAtDeath(item)
        end
    end

    if brain.money and brain.money >= 1 then
        local money = math.floor(brain.money)
        local bundleValue = 100
        for i = 1, math.floor(money / bundleValue) do
            local item = BanditCompatibility.InstanceItem("Base.MoneyBundle")
            if item then
                item:getModData().preserve = true
                zombie:addItemToSpawnAtDeath(item)
            end
        end
        for i = 1, money % bundleValue do
            local item = BanditCompatibility.InstanceItem("Base.Money")
            if item then
                item:getModData().preserve = true
                zombie:addItemToSpawnAtDeath(item)
            end
        end
    end

    if brain.permaInv then
        for _, itemData in pairs(brain.permaInv) do
            local itemType = itemData.fullType
            local item = BanditCompatibility.InstanceItem(itemType)
            if item then
                if itemData.weight then
                    item:setActualWeight(itemData.weight)
                end
                if itemData.calories then
                    item:setCalories(itemData.calories)
                end
                if itemData.lipids then
                    item:setLipids(itemData.lipids)
                end
                if itemData.proteins then
                    item:setProteins(itemData.proteins)
                end
                if itemData.carbohydrates then
                    item:setCarbohydrates(itemData.carbohydrates)
                end
                if itemData.hungerChange then
                    item:setHungChange(itemData.hungerChange)
                end
                if itemData.baseHunger then
                    item:setBaseHunger(itemData.baseHunger)
                end
                if itemData.thirstChange then
                    item:setThirstChange(itemData.thirstChange)
                end
                if itemData.unhappyChange then
                    item:setUnhappyChange(itemData.unhappyChange)
                end
                if itemData.boredomChange then
                    item:setBoredomChange(itemData.boredomChange)
                end
                if itemData.extraItems then
                    for i, extraItem in ipairs(itemData.extraItems) do
                        item:addExtraItem(extraItem)
                    end
                    item:setIsCookable(true)
                end
                if itemData.cooked then
                    item:setCooked(true)
                    item:setHeat(2.5)
                end
                if itemData.dirty then
                    item:setDirtiness(itemData.dirty)
                end
                if itemData.blood then
                    item:setBloodLevel(itemData.blood)
                end
                if itemData.wet then
                    item:setWetness(itemData.wet)
                end

                local md = item:getModData()
                md.BWO = md.BWO or {}
                if itemData.BWO then
                    for k, v in pairs(itemData.BWO) do
                        md.BWO[k] = v
                    end
                end

                if md.BWO.name then
                    item:setName(md.BWO.name)
                end
                
                md.preserve = true
                zombie:addItemToSpawnAtDeath(item)
            end
        end
    end

    -- update loot items that the bandit has
    --[[
    local loot = brain.loot
    if loot then
        for _, itemType in pairs(brain.loot) do
            local item = BanditCompatibility.InstanceItem(itemType)
            if item then
                if item:IsDrainable() then
                    item:setUses(1+ZombRand(2))
                elseif item:IsWeapon() then
                    item:setCondition(1+ZombRand(3))
                end
                zombie:addItemToSpawnAtDeath(item)
            end
        end
    end]]

    -- clothing
    --[[
    if brain.clothing then
        for _, itemType in pairs(brain.clothing) do
            local item = BanditCompatibility.InstanceItem(itemType)
            item:getModData().preserve = true
            zombie:addItemToSpawnAtDeath(item)
        end
    end]]

    local bag
    if brain.bag and brain.bag.name then
        bag = BanditCompatibility.InstanceItem(brain.bag.name)
        if bag then
            bag:getModData().preserve = true
        end
    end

    local loot = {}
    local lootBag = {}
    -- update loot

    -- essential loot
    table.insert(loot, {itemType="Base.WaterBottle", chance=12, n=1})
    table.insert(loot, {itemType="Base.HandTorch", chance=33, n=1})
    table.insert(loot, {itemType="Base.Soap2", chance=40, n=1})

    table.insert(lootBag, {itemType="Base.TinnedBeans", chance=3, n=4})
    table.insert(lootBag, {itemType="Base.CannedCarrots2", chance=4, n=4})
    table.insert(lootBag, {itemType="Base.CannedChili", chance=5, n=4})
    table.insert(lootBag, {itemType="Base.CannedCorn", chance=5, n=4})
    table.insert(lootBag, {itemType="Base.CannedCornedBeef", chance=2, n=4})
    table.insert(lootBag, {itemType="Base.CannedFruitCocktail", chance=2, n=4})
    table.insert(lootBag, {itemType="Base.CannedMushroomSoup", chance=3, n=4})
    table.insert(lootBag, {itemType="Base.CannedPeaches", chance=3, n=4})
    table.insert(lootBag, {itemType="Base.CannedPeas", chance=4, n=4})
    table.insert(lootBag, {itemType="Base.CannedPineapple", chance=1, n=4})
    table.insert(lootBag, {itemType="Base.CannedPotato2", chance=3, n=4})
    table.insert(lootBag, {itemType="Base.CannedSardines", chance=4, n=4})
    table.insert(lootBag, {itemType="Base.TinnedSoup", chance=4, n=4})
    table.insert(lootBag, {itemType="Base.CannedBolognese", chance=4, n=4})
    table.insert(lootBag, {itemType="Base.CannedTomato2", chance=3, n=4})
    table.insert(lootBag, {itemType="Base.TinOpener", chance=25, n=1})
    table.insert(lootBag, {itemType="Base.WaterBottle", chance=20, n=2})
    table.insert(lootBag, {itemType="Base.Book", chance=10, n=2})
    
    -- experise loot
    if Bandit.HasExpertise(zombie, Bandit.Expertise.Assasin) then
    end

    if Bandit.HasExpertise(zombie, Bandit.Expertise.Breaker) then
        table.insert (loot, {itemType="Base.Crowbar", chance=100, n=1})
        table.insert (loot, {itemType="Base.BlowTorch", chance=100, n=1})
        table.insert (loot, {itemType="Base.WeldingMask", chance=100, n=1})
        table.insert (lootBag, {itemType="Base.Sledgehammer", chance=1, n=1})
        table.insert (lootBag, {itemType="Base.PropaneTank", chance=4, n=1})
        table.insert (lootBag, {itemType="Base.BookMetalWelding1", chance=10, n=1})
        table.insert (lootBag, {itemType="Base.BookMetalWelding2", chance=8, n=1})
        table.insert (lootBag, {itemType="Base.BookMetalWelding3", chance=6, n=1})
        table.insert (lootBag, {itemType="Base.BookMetalWelding4", chance=4, n=1})
        table.insert (lootBag, {itemType="Base.BookMetalWelding5", chance=2, n=1})
        table.insert (lootBag, {itemType="Base.MetalworkMag1", chance=3, n=1})
        table.insert (lootBag, {itemType="Base.MetalworkMag2", chance=3, n=1})
        table.insert (lootBag, {itemType="Base.MetalworkMag3", chance=3, n=1})
        table.insert (lootBag, {itemType="Base.MetalworkMag4", chance=3, n=1})
    end

    if Bandit.HasExpertise(zombie, Bandit.Expertise.Electrician) then
        table.insert (loot, {itemType="Base.Screwdriver", chance=100, n=1})
        table.insert (lootBag, {itemType="Base.LightBulbBox", chance=10, n=1})
        table.insert (lootBag, {itemType="Base.ElectricWire", chance=20, n=3})
        table.insert (lootBag, {itemType="Base.ElectronicsScrap", chance=30, n=5})
        table.insert (lootBag, {itemType="Base.BookElectrician1", chance=10, n=1})
        table.insert (lootBag, {itemType="Base.BookElectrician2", chance=8, n=1})
        table.insert (lootBag, {itemType="Base.BookElectrician3", chance=6, n=1})
        table.insert (lootBag, {itemType="Base.BookElectrician4", chance=4, n=1})
        table.insert (lootBag, {itemType="Base.BookElectrician5", chance=2, n=1})
        table.insert (lootBag, {itemType="Base.ElectronicsMag1", chance=3, n=1})
        table.insert (lootBag, {itemType="Base.ElectronicsMag2", chance=3, n=1})
        table.insert (lootBag, {itemType="Base.ElectronicsMag3", chance=3, n=1})
        table.insert (lootBag, {itemType="Base.ElectronicsMag4", chance=3, n=1})
        table.insert (lootBag, {itemType="Base.ElectronicsMag5", chance=3, n=1})
    end

    if Bandit.HasExpertise(zombie, Bandit.Expertise.Cook) then
        table.insert (lootBag, {itemType="Base.Pot", chance=30, n=1})
        table.insert (lootBag, {itemType="Base.Pan", chance=30, n=1})
        table.insert (lootBag, {itemType="Base.Salt", chance=30, n=1})
        table.insert (lootBag, {itemType="Base.Pepper", chance=20, n=1})
        table.insert (lootBag, {itemType="Base.Spoon", chance=20, n=1})
        table.insert (lootBag, {itemType="Base.Spatula", chance=20, n=1})
        table.insert (lootBag, {itemType="Base.Bowl", chance=20, n=2})
        table.insert (lootBag, {itemType="Base.KitchenKnife", chance=50, n=1})
        table.insert (lootBag, {itemType="Base.Charcoal", chance=20, n=2})
        table.insert (lootBag, {itemType="Base.Matches", chance=50, n=1})
        table.insert (lootBag, {itemType="camping.CampfireKit", chance=10, n=1})
        table.insert (lootBag, {itemType="Base.BookCooking1", chance=10, n=1})
        table.insert (lootBag, {itemType="Base.BookCooking2", chance=8, n=1})
        table.insert (lootBag, {itemType="Base.BookCooking3", chance=6, n=1})
        table.insert (lootBag, {itemType="Base.BookCooking4", chance=4, n=1})
        table.insert (lootBag, {itemType="Base.BookCooking5", chance=2, n=1})
        table.insert (lootBag, {itemType="Base.BookButchering1", chance=10, n=1})
        table.insert (lootBag, {itemType="Base.BookButchering2", chance=8, n=1})
        table.insert (lootBag, {itemType="Base.BookButchering3", chance=6, n=1})
        table.insert (lootBag, {itemType="Base.BookButchering4", chance=4, n=1})
        table.insert (lootBag, {itemType="Base.BookButchering5", chance=2, n=1})
        table.insert (lootBag, {itemType="Base.CookingMag1", chance=3, n=1})
        table.insert (lootBag, {itemType="Base.CookingMag2", chance=3, n=1})
        table.insert (lootBag, {itemType="Base.CookingMag3", chance=3, n=1})
        table.insert (lootBag, {itemType="Base.CookingMag4", chance=3, n=1})
        table.insert (lootBag, {itemType="Base.CookingMag5", chance=3, n=1})
        table.insert (lootBag, {itemType="Base.CookingMag6", chance=3, n=1})
    end

    if Bandit.HasExpertise(zombie, Bandit.Expertise.Goblin) then
    end

    if Bandit.HasExpertise(zombie, Bandit.Expertise.Infected) then
    end

    if Bandit.HasExpertise(zombie, Bandit.Expertise.Mechanic) then
        table.insert (loot, {itemType="Base.Wrench", chance=100, n=1})
        table.insert (loot, {itemType="Base.LugWrench", chance=100, n=1})
        table.insert (loot, {itemType="Base.Jack", chance=100, n=1})
        table.insert (loot, {itemType="Base.PetrolCan", chance=20, n=1})
        table.insert (lootBag, {itemType="Base.ScrewsBox", chance=7, n=1})
        table.insert (lootBag, {itemType="Base.BookMechanic1", chance=10, n=1})
        table.insert (lootBag, {itemType="Base.BookMechanic2", chance=8, n=1})
        table.insert (lootBag, {itemType="Base.BookMechanic3", chance=6, n=1})
        table.insert (lootBag, {itemType="Base.BookMechanic4", chance=4, n=1})
        table.insert (lootBag, {itemType="Base.BookMechanic5", chance=2, n=1})
        table.insert (lootBag, {itemType="Base.MechanicMag1", chance=3, n=1})
        table.insert (lootBag, {itemType="Base.MechanicMag2", chance=3, n=1})
        table.insert (lootBag, {itemType="Base.MechanicMag3", chance=3, n=1})
    end

    if Bandit.HasExpertise(zombie, Bandit.Expertise.Medic) then
        table.insert (loot, {itemType="Base.Bandage", chance=100, n=2})
        table.insert (lootBag, {itemType="Base.SutureNeedle", chance=50, n=1})
        table.insert (lootBag, {itemType="Base.AlcoholBandage", chance=7, n=10})
        table.insert (lootBag, {itemType="Base.BandageBox", chance=7, n=1})
        table.insert (lootBag, {itemType="Base.SutureNeedle", chance=30, n=3})
        table.insert (lootBag, {itemType="Base.SutureNeedleBox", chance=10, n=1})
        table.insert (lootBag, {itemType="Base.SutureNeedleHolder", chance=33, n=1})
        table.insert (lootBag, {itemType="Base.Tweezers", chance=33, n=1})
        table.insert (lootBag, {itemType="Base.Stethoscope", chance=17, n=1})
        table.insert (lootBag, {itemType="Base.Antibiotics", chance=9, n=3})
        table.insert (lootBag, {itemType="Base.Disinfectant", chance=20, n=1})
        table.insert (lootBag, {itemType="Base.Pills", chance=80, n=2})
        table.insert (lootBag, {itemType="Base.AlcoholWipes", chance=33, n=2})
        table.insert (lootBag, {itemType="Base.BookFirstAid1", chance=10, n=1})
        table.insert (lootBag, {itemType="Base.BookFirstAid2", chance=8, n=1})
        table.insert (lootBag, {itemType="Base.BookFirstAid3", chance=6, n=1})
        table.insert (lootBag, {itemType="Base.BookFirstAid4", chance=4, n=1})
        table.insert (lootBag, {itemType="Base.BookFirstAid5", chance=2, n=1})
    end

    if Bandit.HasExpertise(zombie, Bandit.Expertise.Recon) then
        table.insert (lootBag, {itemType="Base.BookForaging1", chance=10, n=1})
        table.insert (lootBag, {itemType="Base.BookForaging2", chance=8, n=1})
        table.insert (lootBag, {itemType="Base.BookForaging3", chance=6, n=1})
        table.insert (lootBag, {itemType="Base.BookForaging4", chance=4, n=1})
        table.insert (lootBag, {itemType="Base.BookForaging5", chance=2, n=1})
        table.insert (lootBag, {itemType="Base.LouisvilleMap1", chance=20, n=1})
        table.insert (lootBag, {itemType="Base.LouisvilleMap2", chance=20, n=1})
        table.insert (lootBag, {itemType="Base.LouisvilleMap3", chance=20, n=1})
        table.insert (lootBag, {itemType="Base.LouisvilleMap4", chance=20, n=1})
        table.insert (lootBag, {itemType="Base.LouisvilleMap5", chance=20, n=1})
        table.insert (lootBag, {itemType="Base.LouisvilleMap6", chance=20, n=1})
        table.insert (lootBag, {itemType="Base.LouisvilleMap7", chance=20, n=1})
        table.insert (lootBag, {itemType="Base.LouisvilleMap8", chance=20, n=1})
        table.insert (lootBag, {itemType="Base.LouisvilleMap9", chance=20, n=1})
        table.insert (lootBag, {itemType="Base.MarchRidgeMap", chance=20, n=1})
        table.insert (lootBag, {itemType="Base.MuldraughMap", chance=20, n=1})
        table.insert (lootBag, {itemType="Base.RiversideMap", chance=20, n=1})
        table.insert (lootBag, {itemType="Base.RosewoodMap", chance=20, n=1})
        table.insert (lootBag, {itemType="Base.WestpointMap", chance=20, n=1})
    end

    if Bandit.HasExpertise(zombie, Bandit.Expertise.Thief) then
    end

    if Bandit.HasExpertise(zombie, Bandit.Expertise.Repairman) then
        table.insert (loot, {itemType="Base.Hammer", chance=100, n=1})
        table.insert (lootBag, {itemType="Base.Woodglue", chance=20, n=3})
        table.insert (lootBag, {itemType="Base.DuctTape", chance=20, n=3})
        table.insert (lootBag, {itemType="Base.Epoxy", chance=20, n=1})
        table.insert (lootBag, {itemType="Base.BatteryBox", chance=10, n=3})
        table.insert (lootBag, {itemType="Base.BookMaintenance1", chance=10, n=1})
        table.insert (lootBag, {itemType="Base.BookMaintenance2", chance=8, n=1})
        table.insert (lootBag, {itemType="Base.BookMaintenance3", chance=6, n=1})
        table.insert (lootBag, {itemType="Base.BookMaintenance4", chance=4, n=1})
        table.insert (lootBag, {itemType="Base.BookMaintenance5", chance=2, n=1})
    end

    if Bandit.HasExpertise(zombie, Bandit.Expertise.Tracker) then
        local city = BanditUtils.GetCity(zombie)
        if city then
            local maps = BanditUtils.GetCityMap(city)
            for i=1, #maps do
                table.insert (lootBag, {itemType=maps[i], chance=100, n=1})
            end
        end
        table.insert (loot, {itemType="Base.Pencil", chance=100, n=1})
        table.insert (loot, {itemType="Base.Eraser", chance=20, n=1})
        table.insert (lootBag, {itemType="Base.BookTracking1", chance=10, n=1})
        table.insert (lootBag, {itemType="Base.BookTracking2", chance=8, n=1})
        table.insert (lootBag, {itemType="Base.BookTracking3", chance=6, n=1})
        table.insert (lootBag, {itemType="Base.BookTracking4", chance=4, n=1})
        table.insert (lootBag, {itemType="Base.BookTracking5", chance=2, n=1})
    end

    if Bandit.HasExpertise(zombie, Bandit.Expertise.Trapper) then
        table.insert (lootBag, {itemType="Base.TrapCage", chance=10, n=1})
        table.insert (lootBag, {itemType="Base.TrapSnare", chance=10, n=1})
        table.insert (lootBag, {itemType="Base.BookTrapping1", chance=10, n=1})
        table.insert (lootBag, {itemType="Base.BookTrapping2", chance=8, n=1})
        table.insert (lootBag, {itemType="Base.BookTrapping3", chance=6, n=1})
        table.insert (lootBag, {itemType="Base.BookTrapping4", chance=4, n=1})
        table.insert (lootBag, {itemType="Base.BookTrapping5", chance=2, n=1})
    end

    if Bandit.HasExpertise(zombie, Bandit.Expertise.Traitor) then
    end

    if Bandit.HasExpertise(zombie, Bandit.Expertise.Sacrificer) then
    end

    if Bandit.HasExpertise(zombie, Bandit.Expertise.Zombiemaster) then
    end

    -- personal loot
    -- idea: add personal story letters
    local personality = brain.personality or {}
    if personality.alcoholic then
        table.insert(loot, {itemType="Base.Vodka", chance=50, n=3})
        table.insert(loot, {itemType="Base.Whiskey", chance=40, n=2})
        table.insert(loot, {itemType="Base.Gin", chance=30, n=1})
    end

    if personality.smoker then
        table.insert(loot, {itemType="Base.CigaretteSingle", chance=15, n=20})
        table.insert(loot, {itemType="Base.Lighter", chance=30, n=1})
    end

    if personality.compulsiveCleaner then
        table.insert(lootBag, {itemType="Base.Soap2", chance=50, n=20})
        table.insert(lootBag, {itemType="Base.ToiletPaper", chance=50, n=20})
    end

    if personality.comicsCollector then
        table.insert(lootBag, {itemType="Base.ComicBook", chance=50, n=30})
    end

    if personality.gameCollector then
        table.insert(lootBag, {itemType="Base.VideoGame", chance=50, n=7})
    end

    if personality.hottieCollector then
        table.insert(lootBag, {itemType="Base.HottieZ", chance=50, n=30})
    end

    if personality.toyCollector then
        table.insert(lootBag, {itemType="Base.Doll", chance=50, n=20})
    end

    if personality.underwearCollector then
        local i = 1 + ZombRand(5)
        if i == 1 then
            table.insert(lootBag, {itemType="Base.Underpants_White", chance=50, n=30})
        elseif i == 2 then
            table.insert(lootBag, {itemType="Base.Underpants_Black", chance=50, n=30})
        elseif i == 3 then
            table.insert(lootBag, {itemType="Base.FrillyUnderpants_Black", chance=50, n=30})
        elseif i == 4 then
            table.insert(lootBag, {itemType="Base.FrillyUnderpants_Pink", chance=50, n=30})
        elseif i == 5 then
            table.insert(lootBag, {itemType="Base.FrillyUnderpants_Red", chance=50, n=30})
        end
    end

    if personality.videoCollector then
    end

    if personality.fromPoland then
        table.insert(loot, {itemType="Base.Perogies", chance=50, n=30})
    end

    -- save loot
    for _, tab in pairs(loot) do
        for i=1, tab.n do
            local r = ZombRand(100)
            if tab.chance > r then
                local item = BanditCompatibility.InstanceItem(BanditCompatibility.GetLegacyItem(tab.itemType))
                if item then
                    item:getModData().preserve = true
                    zombie:addItemToSpawnAtDeath(item)
                else
                    print ("[BANDITS][WARN] Unknown item: " .. tab.itemType)
                end
            end
        end
    end

    -- save loot in bag
    if bag then
        for _, tab in pairs(lootBag) do
            for i=1, tab.n do
                local r = ZombRand(100)
                if tab.chance > r then
                    local item = BanditCompatibility.InstanceItem(BanditCompatibility.GetLegacyItem(tab.itemType))
                    if item then
                        bag:getInventory():AddItem(item)
                    else
                        print ("[BANDITS][WARN] Unknown item: " .. tab.itemType)
                    end
                end
            end
        end
    
        return bag
    end
    
end

function Bandit.SurpressZombieSounds(bandit)
    BanditCompatibility.SurpressZombieSounds(bandit)
end

function Bandit.PickVoiceByGender(female)
    local maleOptions = {"1", "2", "3", "4"} -- , "14", "16", "18", "21"}
    local femaleOptions = {"1", "2"}

    if female then
        return BanditUtils.Choice(femaleOptions)
    else
        return BanditUtils.Choice(maleOptions)
    end
end

function Bandit.PickVoice(zombie)
    return Bandit.PickVoiceByGender(zombie:isFemale())
end

function Bandit.Say(zombie, phrase, force)
    local brain = BanditBrain.Get(zombie)
    if not brain then return end
    
    if not force and brain.speech and brain.speech > 0 then return end
    if force then zombie:getEmitter():stopAll() end
    
    local player = getSpecificPlayer(0)
    if not player then return end

    local dist = BanditUtils.DistTo(player:getX(), player:getY(), zombie:getX(), zombie:getY())
    
    if dist <= 14 then
        local voice

        local sex = "Male"
        if zombie:isFemale() then 
            sex = "Female" 
        end

        if brain.voice then 
            voice = brain.voice
        else
            -- if voice was not assigned on spawn then preserve backward compatibility
            if zombie:isFemale() then 
                voice = 1 + math.abs(brain.id) % 2
            else
                voice = 1 + math.abs(brain.id) % 4
            end
        end

        local config = Bandit.SoundTab[phrase]
        if config then
            local r = ZombRand(100)
            if r < config.chance then
                local sound = config.prefix .. sex .. "_" .. voice .. "_" .. tostring(1 + ZombRand(config.randMax))
                local length = config.length or 2

                -- text captions
                if SandboxVars.Bandits.General_Captions then
                    local text = "IGUI_Bandits_Speech_" .. sound
                    if brain.hostile or brain.hostileP then
                        zombie:addLineChatElement(getText(text), 0.8, 0.1, 0.1)
                    else
                        zombie:addLineChatElement(getText(text), 0.1, 0.8, 0.1)
                    end
                end

                -- audiable speech
                if SandboxVars.Bandits.General_Speak then

                    local emitter = zombie:getEmitter()
                    if not emitter:isPlaying(sound) then
                        local id = emitter:playSound(sound)
                        -- print ("played sound: " .. sound .. " with id: " .. tostring(id))
                        emitter:setVolume(id, BanditUtils.FixVolume(1))
                    end
                    
                    --zombie:getEmitter():playVocals(sound)
                end

                brain.speech = length

            end
        end
    end

end

function Bandit.SayLocation(bandit, targetSquare)
    local banditSquare = bandit:getSquare()
    local targetBuilding = targetSquare:getBuilding()
    local banditBuilding = banditSquare:getBuilding()

    if targetBuilding and not banditBuilding then
        Bandit.Say(bandit, "INSIDE")
    end
    if not targetBuilding and banditBuilding then
        Bandit.Say(bandit, "OUTSIDE")
    end
    if targetBuilding and banditBuilding then
        if bandit:getZ() < targetSquare:getZ() then
            Bandit.Say(bandit, "UPSTAIRS")
        else
            local room = targetSquare:getRoom()
            if room then
                local roomName = room:getName()
                if roomName == "kitchen" then
                    Bandit.Say(bandit, "ROOM_KITCHEN")
                end
                if roomName == "bathroom" then
                    Bandit.Say(bandit, "ROOM_BATHROOM")
                end
            end
        end
    end
end

function Bandit.AddVisualDamage(bandit, handWeapon)
    
    if handWeapon then
        local itemVisual
        local weaponType = WeaponType.getWeaponType(handWeapon)
        if weaponType == WeaponType.FIREARM or weaponType == WeaponType.HANDGUN then
            itemVisual = BanditUtils.Choice(Bandit.VisualDamage.Gun)
        else
            itemVisual = BanditUtils.Choice(Bandit.VisualDamage.Melee)
        end

        bandit:addVisualDamage(itemVisual)
    end
end

function Bandit.GetCombatWalktype(bandit, enemy, dist)
    local world = getWorld()
    local cm = world:getClimateManager()
    local dls = cm:getDayLightStrength()

    local walkType = "Walk"

    if dls < 0.3 then
        if SandboxVars.Bandits.General_SneakAtNight then
            walkType = "SneakWalk"
        end
    end

    if bandit and dist then
        if dist > 7 then
            walkType = "Run"
        elseif dist > 4 then
            walkType = "Walk"
        else
            walkType = "WalkAim"
        end

        if enemy then

            local enemyWeapon = enemy:getPrimaryHandItem()
            if enemyWeapon and enemyWeapon:IsWeapon() then
                local weaponType = WeaponType.getWeaponType(enemyWeapon)
                if weaponType == WeaponType.FIREARM or weaponType == WeaponType.HANDGUN then
                    walkType = "Run"
                end
            end
            
            local banditWeapon = bandit:getPrimaryHandItem()
            if banditWeapon and banditWeapon:IsWeapon() then
                local weaponType = WeaponType.getWeaponType(banditWeapon)
                if weaponType == WeaponType.FIREARM or weaponType == WeaponType.HANDGUN then
                    local wrange = BanditCompatibility.GetMaxRange(banditWeapon)

                    if dist > wrange + 10 then
                        walkType = "Run"
                    elseif dist > wrange + 4 then
                        walkType = "Walk"
                    else
                        walkType = "WalkAim"
                    end
                end
            end

        end

        if bandit:getHealth() < 0.8 then
            walkType = "Limp"
        end 
    end
    return walkType
end

function Bandit.HasKey(bandit, object)
    local brain = BanditBrain.Get(bandit)
    local square = object:getSquare()
    local def = square and square:getBuildingDef()

    if not def and square then
        local fd = bandit:getForwardDirection()
        fd:setLength(2)
        local vx = bandit:getX() + fd:getX()
        local vy = bandit:getY() + fd:getY()
        local frontSquare = getCell():getGridSquare(vx, vy, bandit:getZ())
        def = frontSquare and frontSquare:getBuildingDef()
    end

    if not def then return false end
    local bid = def:getX() .. "-" .. def:getY()
    return brain.keys and brain.keys[bid] ~= nil
end

function Bandit.GetSkinTexture(female, idx)
    if female then
        return "FemaleBody0" .. tostring(idx)
    else
        return "MaleBody0" .. tostring(idx) .. "a"
        --return "MaleBody0" .. tostring(idx)
    end
end

function Bandit.GetHairColor(idx)
    local desc = SurvivorFactory.CreateSurvivor(SurvivorType.Neutral, false)
    local hairColors = desc:getCommonHairColor()
    local tab = {}
    local info = ColorInfo.new()
    for i=1, hairColors:size() do
        local color = hairColors:get(i-1)
        info:set(color:getRedFloat(), color:getGreenFloat(), color:getBlueFloat(), 1)
        table.insert(tab, { r=info:getR(), g=info:getG(), b=info:getB() })
    end
    return tab[idx]
end

Bandit.femaleHairStyles = {
    "Bald",
    "Bob",
    "BobCurly",
    "Braids",
    "Buffont",
    "Bun",
    "BunCurly",
    "Fresh",
    "CentreParting",
    "Cornrows",
    "Demi",
    "Spike",
    "FlatTop",
    "GreasedBack",
    "Grungey",
    "GrungeyBehindEars",
    "Grungey02",
    "GrungeyParted",
    "LeftParting",
    "Long",
    "Longcurly",
    "Long2",
    "Long2curly",
    "LongBraids",
    "CentrePartingLong",
    "LongBraids02",
    "MohawkFan",
    "MohawkFlat",
    "MohawkShort",
    "MohawkSpike",
    "Kate",
    "KateCurly",
    "OverLeftEye",
    "OverEye",
    "OverEyeCurly",
    "PonyTail",
    "PonyTailBraids",
    "Back",
    "Rachel",
    "RachelCurly",
    "RightParting",
    "ShortCurly",
    "LibertySpikes",
    "TopCurls",
}

Bandit.maleHairStyles = {
    "Bald",
    "Baldspot",
    "Braids",
    "Buffont",
    "Fresh",
    "CentreParting",
    "Cornrows",
    "CrewCut",
    "Spike",
    "Donny",
    "Fabian",
    "FabianCurly",
    "FlatTop",
    "GreasedBack",
    "Grungey",
    "GrungeyBehindEars",
    "LeftParting",
    "LongBraids",
    "CentrePartingLong",
    "LongBraids02",
    "Messy",
    "MessyCurly",
    "MohawkFan",
    "MohawkFlat",
    "MohawkShort",
    "MohawkSpike",
    "Mullet",
    "MulletCurly",
    "Picard",
    "PonyTail",
    "PonyTailBraids",
    "Recede",
    "RightParting",
    "Short",
    "ShortHatCurly",
    "ShortAfroCurly",
    "LibertySpikes",
    "Metal",
}

Bandit.beardStyles = {
    "",
    "Chin",
    "Chops",
    "Full",
    "Goatee",
    "BeardOnly",
    "Long",
    "Moustache",
    "PointyChin",  
    "LongScruffy",
}

function Bandit.GetHairStyle(female, idx)
    if female then
        return Bandit.femaleHairStyles[idx]
    else
        return Bandit.maleHairStyles[idx]
    end
    --[[
    local hairStyles = getAllHairStyles(female)
    local tab = {}
    for i=1, hairStyles:size() do
        local styleId = hairStyles:get(i-1)
        local hairStyle = female and getHairStylesInstance():FindFemaleStyle(styleId) or getHairStylesInstance():FindMaleStyle(styleId)
        if not hairStyle:isNoChoose() then
            table.insert(tab, styleId)
        end
    end
    return tab[idx]
    ]]
end

function Bandit.GetBeardStyle(female, idx)
    if female then return end
    return Bandit.beardStyles[idx]

    --[[
    local tab = {}
    local beardStyles = getAllBeardStyles()
    for i=1, beardStyles:size() do
        local styleId = beardStyles:get(i-1)
        table.insert(tab, styleId)
    end
    return tab[idx]

    ]]

end

