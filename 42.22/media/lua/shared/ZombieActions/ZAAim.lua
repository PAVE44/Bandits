ZombieActions = ZombieActions or {}

ZombieActions.Aim = {}
ZombieActions.Aim.onStart = function(zombie, task)
    task.tick = 1
    zombie:setBumpType(task.anim)
    Bandit.SetAim(zombie, true)
    zombie:setVariable("BanditWalkType", "WalkAim")
    return true
end

ZombieActions.Aim.onWorking = function(zombie, task)
    task.tick = task.tick + 1
    zombie:faceLocationF(task.x, task.y)
    if zombie:getBumpType() ~= task.anim then 
        if task.tick < 3 then
            zombie:setBumpType(task.anim)
            -- print (task.tick .. " " .. task.anim)
        else
            return true
        end
    end
    return false
end
