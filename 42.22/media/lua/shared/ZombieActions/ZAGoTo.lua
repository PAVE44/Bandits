ZombieActions = ZombieActions or {}

ZombieActions.GoTo = {}
ZombieActions.GoTo.onStart = function(zombie, task)

    zombie:setVariable("BanditWalkType", task.walkType)

    if not Bandit.IsMoving(zombie) then
        local dist = BanditUtils.DistTo(zombie:getX(), zombie:getY(), task.x, task.y)
        if dist > 2 then
            local bump
            if task.walkType == "Run" then
                bump = "IdleToRun"
            elseif task.walkType == "Walk" then
                bump = "IdleToWalk"
            end

            if bump then
                zombie:setBumpType(bump)
            end
        end
        Bandit.SetMoving(zombie, true)
    elseif task.walkType == "Run" then
        local shouldTurn = false
        local faceDir = zombie:getDirectionAngle()
        local targetDir = BanditUtils.CalcAngle(zombie:getX(), zombie:getY(), task.x, task.y)
        local angleDifference = faceDir - targetDir
        if angleDifference > 180 then
            angleDifference = angleDifference - 360
        elseif angleDifference < -180 then
            angleDifference = angleDifference + 360
        end
        if math.abs(angleDifference) > 130 then
            shouldTurn = true
            local bump = "IdleToRun"
            zombie:faceLocationF(task.x, task.y)
            zombie:setBumpType(bump)
        end
    end

    if BanditUtils.IsController(zombie) then
        zombie:pathToLocationF(task.x, task.y, task.z)
    end

    return true
end

ZombieActions.GoTo.onWorking = function(zombie, task)

    -- optional arrival radius: passes through an intermediate point instead of stopping on it
    if task.reach then
        local dx, dy = task.x - zombie:getX(), task.y - zombie:getY()
        if dx * dx + dy * dy <= task.reach * task.reach then return true end
    end

    return false
end

ZombieActions.GoTo.onComplete = function(zombie, task)
    return true
end



