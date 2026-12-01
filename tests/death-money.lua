local root = assert(arg[1], "expected Bandits mod directory")
BanditCompatibility = {
    InstanceItem = function(itemType)
        local modData = {}
        return {fullType = itemType, getModData = function() return modData end}
    end,
}
ZombRand = function() return 99 end
assert(loadfile(root .. "\\42.22\\media\\lua\\shared\\Bandit.lua"))()
Bandit.HasExpertise = function() return false end

local items
local zombie = {
    clearItemsToSpawnAtDeath = function() items = {} end,
    addItemToSpawnAtDeath = function(_, item) items[#items + 1] = item end,
}
local function check(money, bundles, singles)
    local brain = {money = money, weapons = {}, permaInv = {{fullType = "Base.Apple"}}}
    Bandit.UpdateItemsToSpawnAtDeath(zombie, brain)
    local counts = {["Base.MoneyBundle"] = 0, ["Base.Money"] = 0, ["Base.Apple"] = 0}
    for _, item in ipairs(items) do
        assert(counts[item.fullType] ~= nil, "unexpected item " .. item.fullType)
        counts[item.fullType] = counts[item.fullType] + 1
        assert(item:getModData().preserve, "death items must be preserved")
    end
    assert(counts["Base.MoneyBundle"] == bundles and counts["Base.Money"] == singles,
        "incorrect money items for " .. tostring(money))
    assert(counts["Base.Apple"] == 1, "permanent inventory must remain intact")
end
check(nil, 0, 0)
check(0, 0, 0)
check(-1, 0, 0)
check(99, 0, 99)
check(100, 1, 0)
check(101, 1, 1)
check(250, 2, 50)
check(100.9, 1, 0)
print("death money tests passed")
