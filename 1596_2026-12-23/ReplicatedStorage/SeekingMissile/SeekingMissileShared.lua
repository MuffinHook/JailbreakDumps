local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Std.Signal)
local GeomUtils = require(ReplicatedStorage.Std.GeomUtils)
local RunService = game:GetService("RunService")
local SeekingMissileUtils = require(ReplicatedStorage.SeekingMissile.SeekingMissileUtils)
local Raycast = require(ReplicatedStorage.Std.Raycast)
local SeekingMissileShared = {}

function SeekingMissileShared._init(p1)
    p1._throttle = 1
    p1.forwardDrag = SeekingMissileUtils.getForwardDrag(p1.obj)
    p1.lateralDrag = SeekingMissileUtils.getLateralDrag(p1.obj)
    p1.ignoreList = { p1.obj }
    p1.raycastParams = RaycastParams.new()
    p1.raycastParams.FilterDescendantsInstances = p1.ignoreList
    p1._lastTargetPosition = nil
    p1._seeking = false
    p1._onFireExplodeRemote = Signal.new()
    p1.maid:GiveTask(p1._onFireExplodeRemote)
    p1.onExploded = Signal.new()
    p1.maid:GiveTask(p1.onExploded)
    p1.flagApplyingThrust = false
    p1.onApplyingThrustChanged = Signal.new()
    p1.maid:GiveTask(p1.onApplyingThrustChanged)
end

function SeekingMissileShared._getTargetPosition(p2)
    local obj = p2.obj
    local targetPos = SeekingMissileUtils.getTargetPos(obj)
    local Value = p2.targetPartObj.Value

    if Value then
        targetPos = Value.Position
    end

    return targetPos
end

function SeekingMissileShared._run(p3)
    p3.lastDistance = (1/0)
    p3.lastDistanceImprovement = 0

    local v1 = false
    local v2 = false
    local v3 = false
    local startTime = os.clock()
    local n1 = 0
    local objPosition = p3.obj.Position

    p3.runMaid:GiveTask(RunService.Heartbeat:Connect(function(dt)
        local now = os.clock()
        local obj = p3.obj
        local AssemblyMass = obj.AssemblyMass
        local targetPosition = SeekingMissileShared._getTargetPosition(p3)

        assert(targetPosition ~= nil, "missing targetPosition")

        local _lastTargetPosition = p3._lastTargetPosition or targetPosition

        p3._lastTargetPosition = targetPosition

        local localVelocity = obj.CFrame:VectorToObjectSpace(obj.AssemblyLinearVelocity)
        local vector = Vector3.new(0, 0, localVelocity.Z)
        local v4 = localVelocity - vector
        local v5 = math.abs(localVelocity.Z)
        local Magnitude = localVelocity.Magnitude
        local v6 = targetPosition - _lastTargetPosition
        local v7 = v6.Magnitude / dt
        local distance = (targetPosition - obj.Position).Magnitude

        n1 = (n1 * 24 + v7) / 25

        local _throttle = p3._throttle
        local n2 = 1
        local v8 = targetPosition
        local Position2 = obj.Position

        if v6.Magnitude > 0.1 then
            local v10 = n1
            local direction = v6.Unit

            if distance < 500 then
                n2 = if math.max(400, n1 * 5 / 3) < Magnitude then _throttle * 0.95 else _throttle * 1.05
            end

            local v11 = GeomUtils.getTrajectoryInterceptTime(Position2, v5, targetPosition, v10, direction) or 0

            if v11 > 0 then
                v8 = targetPosition + direction * v10 * v11
            end
        end

        _throttle += (n2 - _throttle) * 0.9

        local throttle = math.clamp(_throttle, 0, 1)

        p3._throttle = throttle

        if p3._seeking then
            p3.alignOrientation.CFrame = CFrame.lookAt(obj.Position, v8)
        else
            p3.alignOrientation.CFrame = obj.CFrame
        end

        local flagApplyingThrust = now - startTime > SeekingMissileUtils.getDropDuration(obj)

        if flagApplyingThrust ~= p3.flagApplyingThrust then
            p3.flagApplyingThrust = flagApplyingThrust
            p3.onApplyingThrustChanged:Fire(flagApplyingThrust)
        end

        local force

        if flagApplyingThrust then
            local currentLateralForce = -p3.lateralDrag * v4

            if not p3._currentLateralForce then
                p3._currentLateralForce = currentLateralForce
            end

            local alpha = dt <= 0.02 and 1 or dt <= 0.05 and 0.3 or 0.1

            p3._currentLateralForce = p3._currentLateralForce:Lerp(currentLateralForce, alpha)

            local _currentLateralForce = p3._currentLateralForce
            local v12 = -p3.forwardDrag * vector * math.abs(vector.Magnitude)

            force = Vector3.new(0, 0, -1) * AssemblyMass * 9.81 * 20 * SeekingMissileUtils.getAccel(obj) * throttle + v12 + _currentLateralForce
        else
            force = Vector3.new(0, 0, 0)
        end

        p3.vectorForce.Force = force

        local distance2 = (targetPosition - obj.Position).Magnitude
        local lifeSpan = SeekingMissileUtils.getLifeSpan(obj)

        if p3._seeking then
            if distance2 < p3.lastDistance - 0.1 then
                p3.lastDistanceImprovement = now
            end

            if now - p3.lastDistanceImprovement > SeekingMissileUtils.getNoImprovementExplodeDuration(obj) then
                SeekingMissileShared._explode(p3)
            end

            p3.lastDistance = distance2

            local v13 = objPosition
            local v14 = math.min(1, (now - startTime) / lifeSpan)
            local v15 = v14 * 12 + (1 - v14) * 3

            if distance2 <= v15 then
                SeekingMissileShared._explode(p3)
            end

            if GeomUtils.calcRayIntersectSphere(v13, Position2, targetPosition, v15) then
                SeekingMissileShared._explode(p3)
            end
        end

        local v9 = Position2 - objPosition

        if v9.Magnitude > 0.001 then
            local raycastParams = RaycastParams.new()

            raycastParams.FilterDescendantsInstances = p3.ignoreList
            raycastParams.IgnoreWater = true

            local hit = Raycast.collidable(objPosition, v9.Unit, v9.Magnitude, raycastParams, function(part)
                if part:GetAttribute("InvisibleToBullets") == true then
                    return false
                end

                return part.CanCollide
            end)

            if hit then
                SeekingMissileShared._explode(p3, hit.Position + hit.Normal * 0.5)
            end
        end

        if not v1 and lifeSpan <= now - startTime then
            v1 = true
            SeekingMissileShared._explode(p3)
        end

        if not v2 and now - startTime > SeekingMissileUtils.getConnectHitAfterDuration(obj) then
            v2 = true
            SeekingMissileShared._detectHit(p3)
        end

        if not v3 and now - startTime > SeekingMissileUtils.getSeekAfterDuration(obj) then
            v3 = true
            SeekingMissileShared._enableSeeking(p3)
        end

        objPosition = Position2
    end))
    p3.alignOrientation.MaxTorque = 10000000000000
    p3.runMaid:GiveTask(function()
        p3.vectorForce.Force = Vector3.new()
        p3.alignOrientation.MaxTorque = 0
    end)
end

function SeekingMissileShared._explode(p4, p5: vector?)
    if p4._didExplode then
        return
    end

    p4._didExplode = true

    local point = p5 or p4.obj.Position
    local Value = p4.targetPartObj.Value
    local localPoint

    if Value and (Value.Position - point).Magnitude < 32 then
        localPoint = Value.CFrame:PointToObjectSpace(point)
    else
        Value = nil
    end

    p4.onExploded:Fire(point, Value, localPoint)
    task.defer(p4.runMaid.DoCleaning, p4.runMaid)
end

function SeekingMissileShared._detectHit(p6)
    if not p6._didExplode then
        p6.runMaid:GiveTask(p6.obj.Touched:Connect(function(hit)
            if hit.Transparency > 0.5 then
                return
            end

            for _, ancestor in p6.ignoreList do
                if hit:IsDescendantOf(ancestor) then
                    return false
                end
            end

            SeekingMissileShared._explode(p6)
        end))
    end
end

function SeekingMissileShared._enableSeeking(p7)
    p7._seeking = true
end

return SeekingMissileShared
