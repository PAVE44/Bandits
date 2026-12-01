local root = assert(arg[1], "expected Bandits mod directory")
local bodyLocations = {"Shirt", "Pants", "Shoes", "Hat", "Jacket"}
BanditCompatibility = {
    GetBodyLocationsOrdered = function() return bodyLocations end,
    InstanceItem = function(itemType)
        if itemType == "Base.Missing" then return nil end
        return {allowRandomTint = function() return itemType ~= "Base.Fixed" end}
    end,
}
BanditUtils = {dec2rgb = function(value)
    return {r = math.floor(value / 65536) / 255, g = math.floor(value % 65536 / 256) / 255, b = value % 256 / 255}
end}
ImmutableColor = {new = function(r, g, b, a) return {r = r, g = g, b = b, a = a} end}
ItemVisual = {new = function()
    return {
        setItemType = function(self, value) self.itemType = value end,
        setClothingItemName = function(self, value) self.clothingItemName = value end,
        setTint = function(self, value) self.tint = value end,
    }
end}
assert(loadfile(root .. "\\42.22\\media\\lua\\shared\\Bandit.lua"))()

local visuals = {}
local list = {
    clear = function() visuals = {} end,
    add = function(_, visual) visuals[visual.itemType] = visual end,
}
local bandit = {
    getWornItems = function() return {clear = function() end} end,
    getItemVisuals = function() return list end,
    resetModel = function() end,
}
local brain = {
    rnd = {0, 0, 0},
    tint = {},
    clothing = {Shirt = "Base.Shirt", Pants = "Base.Pants", Shoes = "Base.Shoes", Hat = "Base.Fixed", Jacket = "Base.Missing"},
}
local function equal(actual, expected)
    return actual and actual.r == expected.r / 255 and actual.g == expected.g / 255
        and actual.b == expected.b / 255 and actual.a == 1
end
local names = {}
for name in pairs(Bandit.ColorSets) do names[#names + 1] = name end
table.sort(names)
for i, name in ipairs(names) do
    brain.rnd[3] = i - 1
    Bandit.ApplyClothing(bandit, brain)
    local palette = Bandit.ColorSets[name]
    local seen = {}
    for _, itemType in ipairs({"Base.Shirt", "Base.Pants", "Base.Shoes"}) do
        local tint = assert(visuals[itemType].tint)
        local found
        for colorIndex, color in ipairs(palette) do
            if equal(tint, color) then found = colorIndex end
        end
        assert(found, "item tint must come from the selected palette")
        seen[found] = true
    end
    assert(seen[1] and seen[2] and seen[3], "body locations should select all three colors")
    assert(visuals["Base.Fixed"].tint == nil and visuals["Base.Missing"] == nil)
end

brain.rnd[3] = 7
Bandit.ApplyClothing(bandit, brain)
local shirtTint = visuals["Base.Shirt"].tint
brain.clothing.Shirt = "Base.OtherShirt"
brain.id = 987654
bodyLocations = {"Shoes", "Pants", "Shirt", "Hat", "Jacket"}
Bandit.ApplyClothing(bandit, brain)
local newTint = visuals["Base.OtherShirt"].tint
assert(shirtTint.r == newTint.r and shirtTint.g == newTint.g and shirtTint.b == newTint.b,
    "color must depend on location, not item type, body ID or iteration order")
brain.rnd[3] = 7 + #names
Bandit.ApplyClothing(bandit, brain)
newTint = visuals["Base.OtherShirt"].tint
assert(shirtTint.r == newTint.r and shirtTint.g == newTint.g and shirtTint.b == newTint.b,
    "palette selection must wrap around")

brain.tint.Shirt = 0x123456
Bandit.ApplyClothing(bandit, brain)
assert(equal(visuals["Base.OtherShirt"].tint, {r = 0x12, g = 0x34, b = 0x56}), "explicit tint must win")
brain.tint.Shirt = 0
Bandit.ApplyClothing(bandit, brain)
assert(equal(visuals["Base.OtherShirt"].tint, {r = 0, g = 0, b = 0}), "black explicit tint must win")
print("clothing palette tests passed")
