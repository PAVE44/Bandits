local root = assert(arg[1], "expected Bandits mod directory")
BanditUtils = {IsController = function() return true end}
BanditCompatibility = {GetGameVersion = function() return 42 end}
for _, file in ipairs({"ZAMove", "ZAGoTo"}) do
    assert(loadfile(root .. "\\42.22\\media\\lua\\shared\\ZombieActions\\" .. file .. ".lua"))()
end

local zombie = {
    x = 0, y = 0,
    getX = function(self) return self.x end,
    getY = function(self) return self.y end,
    isCollidedWithDoor = function() return false end,
    isCollidedThisFrame = function() return false end,
    isCollided = function() return false end,
    setVariable = function() end,
    setAnimatingBackwards = function() end,
    getVariableBoolean = function() return true end,
}

for _, action in ipairs({"Move", "GoTo"}) do
    local onWorking = ZombieActions[action].onWorking
    zombie.x = 0
    assert(not onWorking(zombie, {x = 10, y = 0, reach = 1.5}), action .. " must keep going outside the radius")
    zombie.x = 8.6
    assert(onWorking(zombie, {x = 10, y = 0, reach = 1.5}), action .. " must end inside the radius")
    assert(not onWorking(zombie, {x = 10, y = 0}), action .. " without a radius must not end early")
end
print("move reach tests passed")
