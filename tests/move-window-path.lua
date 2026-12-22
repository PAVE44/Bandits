local root = assert(arg[1], "expected Bandits mod directory")
BanditUtils = {
    DistTo = function() return 5 end,
    IsController = function() return true end,
}
BanditBrain = {Get = function(zombie) return zombie.brain end}
assert(loadfile(root .. "\\42.22\\media\\lua\\shared\\ZombieActions\\ZAMove.lua"))()

local function check(brain, wasCrawler, shouldAvoid, fail)
    local crawling = wasCrawler
    local requested = false
    local targetSet = false
    local crawlerChanges = 0
    local variables = {}
    local finder = {
        pathToLocationF = function(_, x, y, z)
            assert(x == 10 and y == 20 and z == 0)
            targetSet = true
        end,
        update = function()
            assert(crawling, "path request must see crawler state")
            requested = true
            if fail then error("path request failed") end
        end,
    }
    local zombie = {
        brain = brain,
        setVariable = function(_, key, value) variables[key] = value end,
        getCurrentSquare = function() return {isFree = function() return true end} end,
        getX = function() return 0 end,
        getY = function() return 0 end,
        getPathFindBehavior2 = function() return finder end,
        isCrawling = function() return crawling end,
        setCrawler = function(_, value)
            crawlerChanges = crawlerChanges + 1
            crawling = value
        end,
    }
    local task = {x = 10, y = 20, z = 0, walkType = "Walk"}
    local ok, err = pcall(ZombieActions.Move.onStart, zombie, task)
    assert(targetSet and requested == shouldAvoid)
    assert(crawlerChanges == (shouldAvoid and 2 or 0))
    assert(crawling == wasCrawler, "original crawler state must be restored")
    if fail then
        assert(not ok and tostring(err):find("path request failed", 1, true))
    else
        assert(ok and variables.bPathfind and variables.bMoving == false)
    end
end

check({hostile = false, hostileP = false}, false, true, false)
check({hostile = false, hostileP = false}, true, true, false)
check({hostile = false, hostileP = false}, false, true, true)
check({hostile = true, hostileP = false}, false, false, false)
check({hostile = false, hostileP = true}, false, false, false)
check({hostile = true, hostileP = true}, false, false, false)
check(nil, false, false, false)
print("move window path tests passed")
