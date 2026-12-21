local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GeomUtils = require(ReplicatedStorage.Std.GeomUtils)
local Interval = require(ReplicatedStorage.Std.Interval)
local Region = require(ReplicatedStorage.Std.Region)
local Signal = require(ReplicatedStorage.Std.Signal)
local RegionUtils = require(ReplicatedStorage.Std.Region.RegionUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local Raycast = require(ReplicatedStorage.Std.Raycast)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local NPCConsts = require(ReplicatedStorage.NPC.NPCConsts)
local NPCUtils = require(ReplicatedStorage.NPC.NPCUtils)
local DestructibleConsts = require(ReplicatedStorage.Game.Destructible.DestructibleConsts)
local NPCShared = {}

function NPCShared.setup(p1)
    local obj = p1.obj

    p1.maid:GiveTask(function()
        if p1._path then
            p1._path:Destroy()
            p1._path = nil
        end

        p1._waypoints = nil
    end)
    p1._waypoints = nil
    p1._nextWaypointIndex = nil
    p1.maid.reachedConnection = nil
    p1._lastJump = 0
    p1.onWaypoint = Signal.new()
    p1.shouldMoveToNextWaypointFunc = function()
        return true
    end
    p1.lookAtConstraint = nil
    p1.maid:GiveTask(RxInstanceUtils.observeOneChildNamed(obj, NPCConsts.LOOK_AT_CONSTRAINT_NAME, function(lookAtConstraint, maid)
        p1.lookAtConstraint = lookAtConstraint
        maid:GiveTask(function()
            p1.lookAtConstraint = nil
        end)
    end))

    local function updateTarget()
        local maid = Maid.new()

        p1.maid.targetMaid = maid

        if not p1:IsLocallyOwned() or p1.customUpdateTarget and p1:customUpdateTarget(maid) == true then
            return
        end

        local targetType = NPCUtils.getTargetType(obj)

        if targetType then
            if targetType == NPCConsts.DEST_TYPE.OBJ then
                if NPCUtils.getTarget(obj) then
                    maid:GiveTask(RunService.PostSimulation:Connect(function()
                        if not obj.PrimaryPart then
                            return
                        end

                        local target = NPCUtils.getTarget(obj)
                        local Position = target.Position
                        local Magnitude = (target.Velocity * Vector3.new(1, 0, 1)).Magnitude
                        local PrimaryPartPosition = obj.PrimaryPart.Position
                        local speed = obj.PrimaryPart.Velocity.Magnitude
                        local v1 = if Magnitude > 0.1 then (target.Velocity * Vector3.new(1, 0, 1)).Unit else Vector3.new(0, 0, 0)
                        local trajectoryInterceptTime = GeomUtils.getTrajectoryInterceptTime(
                            PrimaryPartPosition,
                            speed,
                            Position,
                            Magnitude,
                            v1
                        )
                        local Magnitude2 = ((Position - PrimaryPartPosition) * Vector3.new(1, 0, 1)).Magnitude

                        if not trajectoryInterceptTime then
                            trajectoryInterceptTime = math.clamp(Magnitude2 / 36, 0, 1) * 3
                        end

                        local pathfindTo = Position

                        if NPCUtils.getExtrapolateTargetMovement(obj) then
                            pathfindTo += v1 * Magnitude * trajectoryInterceptTime
                        end

                        local v2 = true
                        local v3 = true

                        if p1.hasAllowedRegion then
                            v2 = p1.allowedRegion:CastPoint(Position)
                            v3 = p1.allowedRegion:CastPoint(PrimaryPartPosition)
                        end

                        local homePosition = NPCUtils.getHomePosition(obj)

                        if v2 then
                            NPCShared.goTo(p1, pathfindTo)
                        elseif homePosition and not v3 then
                            NPCShared.goTo(p1, homePosition)
                        else
                            NPCShared.move(p1.humanoid, Vector3.new(0, 0, 0))
                        end
                    end))
                end
            elseif targetType == NPCConsts.DEST_TYPE.POS then
                local target = NPCUtils.getTarget(obj)

                if target then
                    maid:GiveTask(RunService.Heartbeat:Connect(function()
                        NPCShared.goTo(p1, target)
                    end))
                end
            elseif targetType == NPCConsts.DEST_TYPE.IDLE then
                local pathfindTo

                maid:GiveTask(RunService.Heartbeat:Connect(function()
                    if pathfindTo then
                        NPCShared.goTo(p1, pathfindTo)
                    end
                end))
                maid:GiveTask(Interval.every(2):Connect(function()
                    local target = NPCUtils.getTarget(obj)

                    if not target then
                        return
                    end

                    local v4 = GeomUtils.randomPointOnCircle() * 16

                    if math.random() < 0.5 then
                        pathfindTo = target + Vector3.new(v4.X, 0, v4.Y)
                    end
                end))
            else
                error("invalid targeType", targetType)
            end
        end
    end

    updateTarget()
    p1.maid:GiveTask(obj:GetAttributeChangedSignal(NPCConsts.DEST_POS_ATTR_NAME):Connect(updateTarget))
    p1.maid:GiveTask(obj:GetAttributeChangedSignal(NPCConsts.DEST_TYPE_ATTR_NAME):Connect(updateTarget))
    p1.maid:GiveTask(RxInstanceUtils.observeOneChildNamed(obj, NPCConsts.DEST_OBJ_VALUE_NAME, function(p2, maid)
        updateTarget()
        maid:GiveTask(p2.Changed:Connect(updateTarget))
    end))
    p1.maid:GiveTask(obj:GetAttributeChangedSignal(NPCConsts.NETWORK_OWNER_ID_ATTR_NAME):Connect(updateTarget))

    local function updateLookAt()
        local maid = Maid.new()

        p1.maid.lookAtMaid = maid

        if not p1:IsLocallyOwned() then
            return
        end

        local lookAtType = NPCUtils.getLookAtType(obj)

        if lookAtType then
            if lookAtType == NPCConsts.DEST_TYPE.OBJ then
                local look = NPCUtils.getLookAt(obj)

                if not look then
                    return
                end

                maid.runtime = RunService.Heartbeat:Connect(function()
                    NPCShared.lookAt(p1, look.Position)
                end)
            elseif lookAtType == NPCConsts.DEST_TYPE.POS then
                local look2 = NPCUtils.getLookAt(obj)

                if not look2 then
                    return
                end

                maid.runtime = RunService.Heartbeat:Connect(function()
                    NPCShared.lookAt(p1, look2)
                end)
            end
        end

        maid:GiveTask(function()
            if p1.lookAtConstraint then
                p1.lookAtConstraint.Enabled = false
            end
        end)
    end

    updateLookAt()
    p1.maid:GiveTask(obj:GetAttributeChangedSignal(NPCConsts.LOOK_AT_POS_ATTR_NAME):Connect(updateLookAt))
    p1.maid:GiveTask(obj:GetAttributeChangedSignal(NPCConsts.LOOK_AT_TYPE_ATTR_NAME):Connect(updateLookAt))
    p1.maid:GiveTask(RxInstanceUtils.observeOneChildNamed(obj, NPCConsts.LOOK_AT_OBJ_VALUE_NAME, function(p3, maid)
        updateLookAt()
        maid:GiveTask(p3.Changed:Connect(updateLookAt))
    end))
    p1.maid:GiveTask(obj:GetAttributeChangedSignal(NPCConsts.NETWORK_OWNER_ID_ATTR_NAME):Connect(updateLookAt))
    p1.maid:GiveTask(Interval.every(1):Connect(function()
        NPCShared._createNewPath(p1)
        NPCShared._updatePathfind(p1)
    end))
    p1.maid:GiveTask(Interval.every(1):Connect(function()
        if p1:IsLocallyOwned() then
            local t1 = {
                [Enum.HumanoidStateType.Dead] = true,
                [Enum.HumanoidStateType.Running] = true,
                [Enum.HumanoidStateType.Jumping] = true,
                [Enum.HumanoidStateType.Landed] = true,
                [Enum.HumanoidStateType.Freefall] = true
            }
            local humanoid = p1.humanoid

            for _, enumItem in ipairs(Enum.HumanoidStateType:GetEnumItems()) do
                if enumItem ~= Enum.HumanoidStateType.None and humanoid:GetStateEnabled(enumItem) and not t1[enumItem] then
                    humanoid:SetStateEnabled(enumItem, false)
                end
            end

            if not t1[humanoid:GetState()] then
                humanoid:ChangeState(Enum.HumanoidStateType.Running)
            end
        end
    end))

    local raycastParams = RaycastParams.new()

    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
    raycastParams.FilterDescendantsInstances = {}
    raycastParams.IgnoreWater = true
    p1.occlusionCastParams = raycastParams
    p1.maid:GiveTask(Interval.every(1):Connect(function()
        raycastParams.FilterDescendantsInstances = NPCShared._buildOcclusionBlacklist(p1)
    end))
    p1.allowedRegion = Region.new(RegionUtils.NilCondition)
    p1.maid:GiveTask(p1.allowedRegion)
    p1.hasAllowedRegion = false
    p1.maid:GiveTask(RxInstanceUtils.observeOneChildNamed(obj, NPCConsts.ALLOWED_PRISMS_FOLDER_NAME, function(parent, maid)
        maid:GiveTask(RxInstanceUtils.observeChildren(parent, function(p4, maid)
            local t2 = {
                c = CFrame.new(),
                s = Vector3.new()
            }

            maid:GiveTask(RxInstanceUtils.observeOneChildNamed(p4, "c", function(c)
                t2.c = c.Value
            end))
            maid:GiveTask(RxInstanceUtils.observeOneChildNamed(p4, "s", function(s)
                t2.s = s.Value
            end))
            maid:GiveTask((p1.allowedRegion:AddPrism(t2)))

            local function f()
                p1.hasAllowedRegion = #parent:GetChildren() > 0
            end

            p1.hasAllowedRegion = #parent:GetChildren() > 0
            maid:GiveTask(f)
        end))
    end))
    p1.maid:GiveTask(RxInstanceUtils.observeOneChildNamed(obj, NPCConsts.HOME_POSITION_OBJ_NAME, function(p5, maid)
        local function update()
            p1.homePosition = NPCUtils.getHomePosition(obj)
        end

        p1.homePosition = NPCUtils.getHomePosition(obj)
        maid:GiveTask(p5.Changed:Connect(update))
        maid:GiveTask(function()
            p1.homePosition = nil
        end)
    end))
end

function NPCShared._buildOcclusionBlacklist(p6)
    local occlusionBlacklist = { p6.obj }
    local seen = {}

    for _, humanoid in CollectionService:GetTagged("Humanoid") do
        seen[humanoid] = true
        table.insert(occlusionBlacklist, humanoid.Parent)
    end

    for _, player in ipairs(Players:GetPlayers()) do
        if player.Character then
            local Humanoid = player.Character:FindFirstChild("Humanoid")

            if Humanoid and not seen[Humanoid.Parent] then
                table.insert(occlusionBlacklist, Humanoid.Parent)
            end
        end
    end

    for _, v5 in CollectionService:GetTagged(DestructibleConsts.SPAWN_TAG_NAME) do
        if v5:FindFirstChild(DestructibleConsts.INSTANCE_VALUE_NAME)
            and v5[DestructibleConsts.INSTANCE_VALUE_NAME].Value then
            table.insert(occlusionBlacklist, v5[DestructibleConsts.INSTANCE_VALUE_NAME].Value)
        end
    end

    return occlusionBlacklist
end

function NPCShared._createNewPath(p7)
    if p7._path then
        p7._path:Destroy()
        p7._path = nil
    end

    p7._path = PathfindingService:CreatePath({
        AgentHeight = 4,
        AgentRadius = 2,
        WaypointSpacing = (1/0),
        Costs = p7.agentCosts
    })
end

function NPCShared.pathfindTo(p8, pathfindTo)
    p8._pathfindTo = pathfindTo
end

function NPCShared._updatePathfind(p9)
    local _pathfindTo = p9._pathfindTo

    if _pathfindTo then
        local success = pcall(function()
            p9._path:ComputeAsync(p9.obj.PrimaryPart.Position + p9.obj.PrimaryPart.CFrame.UpVector * -4, _pathfindTo)
        end)

        if p9.Destroy == nil then
            return
        end

        local doesPathfindingPathExist = success and p9._path.Status == Enum.PathStatus.Success

        p9._doesPathfindingPathExist = doesPathfindingPathExist

        if doesPathfindingPathExist then
            p9._waypoints = p9._path:GetWaypoints()

            if not p9.maid.reachedConnection then
                p9.maid.reachedConnection = p9.humanoid.MoveToFinished:Connect(function(p10)
                    if p10 and p9._waypoints and p9._nextWaypointIndex < #p9._waypoints then
                        p9._nextWaypointIndex += 1

                        local waypoint = p9._waypoints[p9._nextWaypointIndex]

                        p9.onWaypoint:Fire(waypoint)

                        if p9.obj:GetAttribute(NPCConsts.JUMPING_DISABLED_ATTR_NAME) ~= true
                            and waypoint.Action == Enum.PathWaypointAction.Jump then
                            p9._lastJump = os.clock()
                            p9.humanoid.Jump = true
                        end

                        if p9.shouldMoveToNextWaypointFunc(waypoint) then
                            NPCShared.moveTo(p9.humanoid, waypoint.Position)
                        end
                    else
                        NPCShared.move(p9.humanoid, Vector3.new(0, 0, 0))
                        p9.maid.reachedConnection = nil
                    end
                end)
            end

            p9._nextWaypointIndex = 2

            local waypoint = p9._waypoints[p9._nextWaypointIndex]

            if waypoint then
                p9.onWaypoint:Fire(waypoint)

                if p9.obj:GetAttribute(NPCConsts.JUMPING_DISABLED_ATTR_NAME) ~= true
                    and waypoint.Action == Enum.PathWaypointAction.Jump then
                    p9._lastJump = os.clock()
                    p9.humanoid.Jump = true
                end

                if p9.shouldMoveToNextWaypointFunc(waypoint) then
                    NPCShared.moveTo(p9.humanoid, waypoint.Position)
                end
            else
                NPCShared.move(p9.humanoid, Vector3.new(0, 0, 0))
            end
        else
            NPCShared.move(p9.humanoid, Vector3.new(0, 0, 0))
        end
    elseif p9.maid.reachedConnection then
        p9.maid.reachedConnection = nil
    end
end

function NPCShared.lookAt(p11, p12: vector?)
    if p11.lookAtConstraint ~= nil then
        if p12 ~= nil then
            if not p11.lookAtConstraint.Enabled then
                p11.lookAtConstraint.Enabled = true
            end

            local WorldPosition = p11.lookAtConstraint.Attachment0.WorldPosition

            p11.lookAtConstraint.CFrame = CFrame.lookAt(WorldPosition, p12)
        elseif p11.lookAtConstraint.Enabled then
            p11.lookAtConstraint.Enabled = false
        end
    end
end

function NPCShared.goTo(p13, pathfindTo)
    local humanoid = p13.humanoid
    local now = os.clock()

    if not p13._lastTargetOcclusionCheck then
        p13._lastTargetOcclusionCheck = 0
    end

    if now - p13._lastTargetOcclusionCheck > 1 then
        p13._lastTargetOcclusionCheck = now
        p13._isTargetNonOccludedCached = NPCShared.isNonOccluded(humanoid.RootPart, pathfindTo, p13.occlusionCastParams)
    end

    if NPCShared.getDistTo(humanoid.RootPart, pathfindTo) >= humanoid.Parent:GetAttribute(NPCConsts.MIN_DIST_TO_TARGET_ATTR_NAME) then
        if p13._isTargetNonOccludedCached then
            NPCShared.zigZagTowards(humanoid, pathfindTo)
            p13._pathfindTo = nil
        else
            NPCShared.pathfindTo(p13, pathfindTo)

            if not p13._doesPathfindingPathExist then
                NPCShared.moveTowards(humanoid, pathfindTo)
            end
        end
    else
        NPCShared.move(humanoid, Vector3.new(0, 0, 0))
    end
end

function NPCShared.isNonOccluded(rootPart, pathfindTo, occlusionCastParams)
    local Position = rootPart.Position
    local v6 = pathfindTo - Position

    if v6.Magnitude < 0.1 then
        return false
    end

    local hit = Raycast.collidable(Position, v6.Unit, v6.Magnitude, occlusionCastParams)

    if not hit then
        return true
    end

    return (hit.Position - pathfindTo).Magnitude < 0.1
end

function NPCShared.moveTo(humanoid, position)
    humanoid:MoveTo(position)
end

function NPCShared.moveTowards(humanoid, pathfindTo)
    local v7 = pathfindTo - humanoid.RootPart.Position

    NPCShared.move(humanoid, v7.Unit)
end

function NPCShared.zigZagTowards(humanoid, pathfindTo)
    local sideStrafeMult = humanoid.Parent:GetAttribute(NPCConsts.SIDE_STRAFE_MULT_ATTR_NAME)
    local freqOffset = humanoid.Parent:GetAttribute(NPCConsts.FREQ_OFFSET_ATTR_NAME)
    local v8 = pathfindTo - humanoid.RootPart.Position
    local v9 = math.clamp(v8.Magnitude / 24, 0, 1)
    local cross = v8.Unit:Cross(Vector3.new(0, 1, 0))
    local v10 = math.cos(os.clock() * 7 + freqOffset) * v9

    NPCShared.move(humanoid, v8.Unit + cross * v10 * 0.3 * sideStrafeMult)
end

function NPCShared.move(humanoid, p14)
    humanoid:Move(p14)
end

function NPCShared.getDistTo(rootPart, pathfindTo)
    return ((pathfindTo - rootPart.Position) * Vector3.new(1, 0, 1)).Magnitude
end

return NPCShared
