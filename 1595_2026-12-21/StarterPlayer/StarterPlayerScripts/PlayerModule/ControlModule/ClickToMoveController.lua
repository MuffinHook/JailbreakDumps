local ok, result = pcall(function()
    return UserSettings():IsUserFeatureEnabled("UserExcludeNonCollidableForPathfinding")
end)
local v1 = ok and result
local ok2, result2 = pcall(function()
    return UserSettings():IsUserFeatureEnabled("UserClickToMoveSupportAgentCanClimb2")
end)
local v2 = ok2 and result2
local UserInputService = game:GetService("UserInputService")
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
game:GetService("Debris")
local StarterGui = game:GetService("StarterGui")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local CommonUtils = script.Parent.Parent:WaitForChild("CommonUtils")
local UserUpdateInputConnections = require(CommonUtils:WaitForChild("FlagUtil")).getUserFlag("UserUpdateInputConnections")
local showPath = true
local failureAnimationEnabled = true
local useDirectPath = false
local n1 = 1
local n2 = 8
local t1 = {
    [Enum.KeyCode.W] = true,
    [Enum.KeyCode.A] = true,
    [Enum.KeyCode.S] = true,
    [Enum.KeyCode.D] = true,
    [Enum.KeyCode.Up] = true,
    [Enum.KeyCode.Down] = true
}
local LocalPlayer = Players.LocalPlayer
local ClickToMoveDisplay = require(script.Parent:WaitForChild("ClickToMoveDisplay"))
local t2 = {}

local function FindCharacterAncestor(parent)
    if parent then
        local Humanoid = parent:FindFirstChildOfClass("Humanoid")

        if Humanoid then
            return parent, Humanoid
        end

        return FindCharacterAncestor(parent.Parent)
    end
end

t2.FindCharacterAncestor = FindCharacterAncestor

local function Raycast(p1, p2: boolean, list: table)
    list = list or {}

    local hit, position, normal, material = Workspace:FindPartOnRayWithIgnoreList(p1, list)

    if hit then
        if p2 and hit.CanCollide == false then
            local v4

            do
                local Humanoid = hit:FindFirstChildOfClass("Humanoid")

                if Humanoid then
                    v4 = Humanoid
                else
                    local _, v5 = FindCharacterAncestor(hit.Parent)

                    v4 = v5
                end
            end

            if v4 == nil then
                table.insert(list, hit)

                return Raycast(p1, p2, list)
            end
        end

        return hit, position, normal, material
    end

    return nil, nil
end

t2.Raycast = Raycast

local t3 = {}

local function findPlayerHumanoid(player)
    local v6 = player and player.Character

    if v6 then
        local v7 = t3[player]

        if v7 and v7.Parent == v6 then
            return v7
        end

        t3[player] = nil

        local Humanoid = v6:FindFirstChildOfClass("Humanoid")

        if Humanoid then
            t3[player] = Humanoid
        end

        return Humanoid
    end
end

local list, tag, connection, connection2

local function GetCharacter()
    return LocalPlayer and LocalPlayer.Character
end

local function UpdateIgnoreTag(ignoredPartsTag)
    if ignoredPartsTag == tag then
        return
    end

    if connection then
        connection:Disconnect()
        connection = nil
    end

    if connection2 then
        connection2:Disconnect()
        connection2 = nil
    end

    tag = ignoredPartsTag
    list = { LocalPlayer and LocalPlayer.Character }

    if tag ~= nil then
        local Tagged = CollectionService:GetTagged(tag)

        for _, value in ipairs(Tagged) do
            table.insert(list, value)
        end

        connection = CollectionService:GetInstanceAddedSignal(tag):Connect(function(p3)
            table.insert(list, p3)
        end)
        connection2 = CollectionService:GetInstanceRemovedSignal(tag):Connect(function(value)
            for i = 1, #list do
                if list[i] == value then
                    list[i] = list[#list]
                    table.remove(list)

                    return
                end
            end
        end)
    end
end

local function getIgnoreList()
    if list then
        return list
    end

    list = {}
    assert(list, "")
    table.insert(list, LocalPlayer and LocalPlayer.Character)

    return list
end

local function minV(p4: vector, p5: vector)
    return (Vector3.new(math.min(p4.X, p5.X), math.min(p4.Y, p5.Y), (math.min(p4.Z, p5.Z))))
end

local function maxV(p6, p7)
    return (Vector3.new(math.max(p6.X, p7.X), math.max(p6.Y, p7.Y), (math.max(p6.Z, p7.Z))))
end

local function getCollidableExtentsSize(model)
    if model == nil or model.PrimaryPart == nil then
        return
    end

    assert(model, "")
    assert(model.PrimaryPart, "")

    local v8 = model.PrimaryPart.CFrame:Inverse()
    local v9 = Vector3.new((1/0), (1/0), (1/0))
    local v10 = Vector3.new((-1/0), (-1/0), (-1/0))

    for _, descendant in pairs(model:GetDescendants()) do
        if descendant:IsA("BasePart") and descendant.CanCollide then
            local v12 = v8 * descendant.CFrame
            local vector = Vector3.new(descendant.Size.X / 2, descendant.Size.Y / 2, descendant.Size.Z / 2)
            local t4 = {
                Vector3.new(vector.X, vector.Y, vector.Z),
                Vector3.new(vector.X, vector.Y, -vector.Z),
                Vector3.new(vector.X, -vector.Y, vector.Z),
                Vector3.new(vector.X, -vector.Y, -vector.Z),
                Vector3.new(-vector.X, vector.Y, vector.Z),
                Vector3.new(-vector.X, vector.Y, -vector.Z),
                Vector3.new(-vector.X, -vector.Y, vector.Z),
                (Vector3.new(-vector.X, -vector.Y, -vector.Z))
            }

            for _, value in ipairs(t4) do
                local v13 = v12 * value
                local v14 = v9

                v9 = Vector3.new(math.min(v14.X, v13.X), math.min(v14.Y, v13.Y), (math.min(v14.Z, v13.Z)))

                local v15 = v10

                v10 = Vector3.new(math.max(v15.X, v13.X), math.max(v15.Y, v13.Y), (math.max(v15.Z, v13.Z)))
            end
        end
    end

    local v11 = v10 - v9

    return if not (v11.X < 0 or v11.Y < 0 or v11.Z < 0) then v11 else nil
end

local function Pather(p8, targetSurfaceNormal, p9: boolean?)
    local t5 = {}
    local v16, directPath

    if p9 ~= nil then
        v16 = p9
        directPath = p9
    else
        v16 = useDirectPath
        directPath = true
    end

    t5.Cancelled = false
    t5.Started = false
    t5.Finished = Instance.new("BindableEvent")
    t5.PathFailed = Instance.new("BindableEvent")
    t5.PathComputing = false
    t5.PathComputed = false
    t5.OriginalTargetPoint = p8
    t5.TargetPoint = p8
    t5.TargetSurfaceNormal = targetSurfaceNormal
    t5.DiedConn = nil
    t5.SeatedConn = nil
    t5.BlockedConn = nil
    t5.TeleportedConn = nil
    t5.CurrentPoint = 0
    t5.HumanoidOffsetFromPath = Vector3.new(0, 0, 0)
    t5.CurrentWaypointPosition = nil
    t5.CurrentWaypointPlaneNormal = Vector3.new(0, 0, 0)
    t5.CurrentWaypointPlaneDistance = 0
    t5.CurrentWaypointNeedsJump = false
    t5.CurrentHumanoidPosition = Vector3.new(0, 0, 0)
    t5.CurrentHumanoidVelocity = 0
    t5.NextActionMoveDirection = Vector3.new(0, 0, 0)
    t5.NextActionJump = false
    t5.Timeout = 0

    local v17 = LocalPlayer and LocalPlayer.Character
    local humanoid

    if v17 then
        local v18 = t3[LocalPlayer]

        if v18 and v18.Parent == v17 then
            humanoid = v18
        else
            t3[LocalPlayer] = nil

            local Humanoid = v17:FindFirstChildOfClass("Humanoid")

            if Humanoid then
                t3[LocalPlayer] = Humanoid
            end

            humanoid = Humanoid
        end
    else
        humanoid = nil
    end

    t5.Humanoid = humanoid
    t5.OriginPoint = nil
    t5.AgentCanFollowPath = false
    t5.DirectPath = false
    t5.DirectPathRiseFirst = false
    t5.stopTraverseFunc = nil
    t5.setPointFunc = nil
    t5.pointList = nil

    local Humanoid = t5.Humanoid and t5.Humanoid.RootPart

    if Humanoid then
        t5.OriginPoint = Humanoid.CFrame.Position

        local n3 = 2
        local n4 = 5
        local agentCanJump = true
        local SeatPart = t5.Humanoid.SeatPart

        if SeatPart and SeatPart:IsA("VehicleSeat") then
            local Model = SeatPart:FindFirstAncestorOfClass("Model")

            if Model then
                local PrimaryPart = Model.PrimaryPart

                Model.PrimaryPart = SeatPart

                if directPath then
                    local ExtentsSize = Model:GetExtentsSize()

                    n3 = n1 * 0.5 * math.sqrt(ExtentsSize.X * ExtentsSize.X + ExtentsSize.Z * ExtentsSize.Z)
                    n4 = n1 * ExtentsSize.Y
                    agentCanJump = false
                    t5.AgentCanFollowPath = true
                    t5.DirectPath = directPath
                end

                Model.PrimaryPart = PrimaryPart
            end
        else
            local v19

            if v1 then
                local model = LocalPlayer and LocalPlayer.Character

                if model ~= nil then
                    v19 = getCollidableExtentsSize(model)
                end
            end

            if v19 == nil then
                v19 = (LocalPlayer and LocalPlayer.Character):GetExtentsSize()
            end

            assert(v19, "")
            n3 = n1 * 0.5 * math.sqrt(v19.X * v19.X + v19.Z * v19.Z)
            n4 = n1 * v19.Y
            agentCanJump = if not (t5.Humanoid.JumpPower > 0) then false else true
            t5.AgentCanFollowPath = true
            t5.DirectPath = v16
            t5.DirectPathRiseFirst = t5.Humanoid.Sit
        end

        if v2 then
            t5.pathResult = PathfindingService:CreatePath({
                AgentCanClimb = true,
                AgentRadius = n3,
                AgentHeight = n4,
                AgentCanJump = agentCanJump
            })
        else
            t5.pathResult = PathfindingService:CreatePath({
                AgentRadius = n3,
                AgentHeight = n4,
                AgentCanJump = agentCanJump
            })
        end
    end

    function t5.Cleanup(_)
        if t5.stopTraverseFunc then
            t5.stopTraverseFunc()
            t5.stopTraverseFunc = nil
        end

        if t5.BlockedConn then
            t5.BlockedConn:Disconnect()
            t5.BlockedConn = nil
        end

        if t5.DiedConn then
            t5.DiedConn:Disconnect()
            t5.DiedConn = nil
        end

        if t5.SeatedConn then
            t5.SeatedConn:Disconnect()
            t5.SeatedConn = nil
        end

        if t5.TeleportedConn then
            t5.TeleportedConn:Disconnect()
            t5.TeleportedConn = nil
        end

        t5.Started = false
    end

    function t5.Cancel(_)
        t5.Cancelled = true
        t5:Cleanup()
    end

    function t5.IsActive(_)
        return t5.AgentCanFollowPath and t5.Started and not t5.Cancelled
    end

    function t5.OnPathInterrupted(_)
        t5.Cancelled = true
        t5:OnPointReached(false)
    end

    function t5.ComputePath(_)
        if t5.OriginPoint then
            if t5.PathComputed or t5.PathComputing then
                return
            end

            t5.PathComputing = true

            if t5.AgentCanFollowPath then
                if t5.DirectPath then
                    local pathWaypoint = PathWaypoint.new(t5.OriginPoint, Enum.PathWaypointAction.Walk)
                    local TargetPoint = t5.TargetPoint
                    local v20 = t5.DirectPathRiseFirst and Enum.PathWaypointAction.Jump or Enum.PathWaypointAction.Walk

                    t5.pointList = { pathWaypoint, PathWaypoint.new(TargetPoint, v20) }
                    t5.PathComputed = true
                else
                    t5.pathResult:ComputeAsync(t5.OriginPoint, t5.TargetPoint)
                    t5.pointList = t5.pathResult:GetWaypoints()
                    t5.BlockedConn = t5.pathResult.Blocked:Connect(function(p15)
                        t5:OnPathBlocked(p15)
                    end)
                    t5.PathComputed = t5.pathResult.Status == Enum.PathStatus.Success
                end
            end

            t5.PathComputing = false
        end
    end

    function t5.IsValidPath(_)
        t5:ComputePath()

        return t5.PathComputed and t5.AgentCanFollowPath
    end

    t5.Recomputing = false

    function t5.OnPathBlocked(_, p18)
        if not (t5.CurrentPoint <= p18) or t5.Recomputing then
            return
        end

        t5.Recomputing = true

        if t5.stopTraverseFunc then
            t5.stopTraverseFunc()
            t5.stopTraverseFunc = nil
        end

        t5.OriginPoint = t5.Humanoid.RootPart.CFrame.p
        t5.pathResult:ComputeAsync(t5.OriginPoint, t5.TargetPoint)
        t5.pointList = t5.pathResult:GetWaypoints()

        if #t5.pointList > 0 then
            t5.HumanoidOffsetFromPath = t5.pointList[1].Position - t5.OriginPoint
        end

        t5.PathComputed = t5.pathResult.Status == Enum.PathStatus.Success

        if showPath then
            t5.stopTraverseFunc, t5.setPointFunc = ClickToMoveDisplay.CreatePathDisplay(t5.pointList)
        end

        if t5.PathComputed then
            t5.CurrentPoint = 1
            t5:OnPointReached(true)
        else
            t5.PathFailed:Fire()
            t5:Cleanup()
        end

        t5.Recomputing = false
    end

    function t5.OnRenderStepped(_: table, p20: number)
        if t5.Started and not t5.Cancelled then
            t5.Timeout += p20

            if n2 < t5.Timeout then
                t5:OnPointReached(false)
            else
                t5.CurrentHumanoidPosition = t5.Humanoid.RootPart.Position + t5.HumanoidOffsetFromPath
                t5.CurrentHumanoidVelocity = t5.Humanoid.RootPart.Velocity

                while t5.Started do
                    if not t5:IsCurrentWaypointReached() then
                        break
                    end

                    t5:OnPointReached(true)
                end

                if t5.Started then
                    t5.NextActionMoveDirection = t5.CurrentWaypointPosition - t5.CurrentHumanoidPosition

                    if t5.NextActionMoveDirection.Magnitude > 1e-6 then
                        t5.NextActionMoveDirection = t5.NextActionMoveDirection.Unit
                    else
                        t5.NextActionMoveDirection = Vector3.new(0, 0, 0)
                    end

                    if t5.CurrentWaypointNeedsJump then
                        t5.NextActionJump = true
                        t5.CurrentWaypointNeedsJump = false
                    else
                        t5.NextActionJump = false
                    end
                end
            end
        end
    end

    function t5.IsCurrentWaypointReached(_)
        local v21 = t5.CurrentWaypointPlaneNormal == Vector3.new(0, 0, 0) or t5.CurrentWaypointPlaneNormal:Dot(t5.CurrentHumanoidPosition) - t5.CurrentWaypointPlaneDistance < math.max(
            1,
            0.0625 * -t5.CurrentWaypointPlaneNormal:Dot(t5.CurrentHumanoidVelocity)
        )

        if v21 then
            t5.CurrentWaypointPosition = nil
            t5.CurrentWaypointPlaneNormal = Vector3.new(0, 0, 0)
            t5.CurrentWaypointPlaneDistance = 0
        end

        return v21
    end

    function t5.OnPointReached(_, p23)
        if p23 and not t5.Cancelled then
            if t5.setPointFunc then
                t5.setPointFunc(t5.CurrentPoint)
            end

            local currentPoint = t5.CurrentPoint + 1

            if #t5.pointList < currentPoint then
                if t5.stopTraverseFunc then
                    t5.stopTraverseFunc()
                end

                t5.Finished:Fire()
                t5:Cleanup()

                return
            end

            local v22 = t5.pointList[t5.CurrentPoint]
            local v23 = t5.pointList[currentPoint]
            local State = t5.Humanoid:GetState()

            if State == Enum.HumanoidStateType.FallingDown
                or State == Enum.HumanoidStateType.Freefall
                or State == Enum.HumanoidStateType.Jumping then
                local v24 = v23.Action == Enum.PathWaypointAction.Jump

                if not v24 and t5.CurrentPoint > 1 then
                    local v25 = t5.pointList[t5.CurrentPoint - 1]
                    local v26 = v22.Position - v25.Position
                    local v27 = v23.Position - v22.Position
                    local direction = Vector2.new(v26.x, v26.z).Unit
                    local direction2 = Vector2.new(v27.x, v27.z).Unit

                    v24 = if not (direction:Dot(direction2) < 0.996) then false else true
                end

                if v24 then
                    t5.Humanoid.FreeFalling:Wait()
                    wait(0.1)
                end
            end

            t5:MoveToNextWayPoint(v22, v23, currentPoint)
        else
            t5.PathFailed:Fire()
            t5:Cleanup()
        end
    end

    function t5.MoveToNextWayPoint(_: table, p25, p26, currentPoint: number)
        t5.CurrentWaypointPlaneNormal = p25.Position - p26.Position

        if not v2 or p26.Label ~= "Climb" then
            t5.CurrentWaypointPlaneNormal = Vector3.new(
                t5.CurrentWaypointPlaneNormal.X,
                0,
                t5.CurrentWaypointPlaneNormal.Z
            )
        end

        if t5.CurrentWaypointPlaneNormal.Magnitude > 1e-6 then
            t5.CurrentWaypointPlaneNormal = t5.CurrentWaypointPlaneNormal.Unit
            t5.CurrentWaypointPlaneDistance = t5.CurrentWaypointPlaneNormal:Dot(p26.Position)
        else
            t5.CurrentWaypointPlaneNormal = Vector3.new(0, 0, 0)
            t5.CurrentWaypointPlaneDistance = 0
        end

        t5.CurrentWaypointNeedsJump = p26.Action == Enum.PathWaypointAction.Jump
        t5.CurrentWaypointPosition = p26.Position
        t5.CurrentPoint = currentPoint
        t5.Timeout = 0
    end

    function t5.Start(_, p28)
        if not t5.AgentCanFollowPath then
            t5.PathFailed:Fire()

            return
        end

        if t5.Started then
            return
        end

        t5.Started = true
        ClickToMoveDisplay.CancelFailureAnimation()

        if showPath and (p28 == nil or p28) then
            t5.stopTraverseFunc, t5.setPointFunc = ClickToMoveDisplay.CreatePathDisplay(t5.pointList, t5.OriginalTargetPoint)
        end

        if #t5.pointList > 0 then
            t5.HumanoidOffsetFromPath = Vector3.new(0, t5.pointList[1].Position.Y - t5.OriginPoint.Y, 0)
            t5.CurrentHumanoidPosition = t5.Humanoid.RootPart.Position + t5.HumanoidOffsetFromPath
            t5.CurrentHumanoidVelocity = t5.Humanoid.RootPart.Velocity
            t5.SeatedConn = t5.Humanoid.Seated:Connect(function(_, _)
                t5:OnPathInterrupted()
            end)
            t5.DiedConn = t5.Humanoid.Died:Connect(function()
                t5:OnPathInterrupted()
            end)
            t5.TeleportedConn = t5.Humanoid.RootPart:GetPropertyChangedSignal("CFrame"):Connect(function()
                t5:OnPathInterrupted()
            end)
            t5.CurrentPoint = 1
            t5:OnPointReached(true)
        else
            t5.PathFailed:Fire()

            if t5.stopTraverseFunc then
                t5.stopTraverseFunc()
            end
        end
    end

    local origin = t5.TargetPoint + t5.TargetSurfaceNormal * 1.5
    local ray = Ray.new(origin, Vector3.new(0, -50, 0))

    if not list then
        list = {}
        assert(list, "")
        table.insert(list, LocalPlayer and LocalPlayer.Character)
    end

    local hit, position = Workspace:FindPartOnRayWithIgnoreList(ray, list)

    if hit then
        t5.TargetPoint = position
    end

    t5:ComputePath()

    return t5
end

local function CheckAlive()
    local v28 = LocalPlayer and LocalPlayer.Character
    local v29

    if v28 then
        local v30 = t3[LocalPlayer]

        if v30 and v30.Parent == v28 then
            v29 = v30
        else
            t3[LocalPlayer] = nil

            local Humanoid = v28:FindFirstChildOfClass("Humanoid")

            if Humanoid then
                t3[LocalPlayer] = Humanoid
            end

            v29 = Humanoid
        end
    else
        v29 = nil
    end

    return v29 ~= nil and v29.Health > 0
end

local function GetEquippedTool(parent)
    if parent ~= nil then
        for _, child in pairs(parent:GetChildren()) do
            if child:IsA("Tool") then
                return child
            end
        end
    end
end

local v3, connection3, connection4

local function CleanupPath()
    if v3 then
        v3:Cancel()
        v3 = nil
    end

    if connection3 then
        connection3:Disconnect()
        connection3 = nil
    end

    if connection4 then
        connection4:Disconnect()
        connection4 = nil
    end
end

local function HandleMoveTo(p31, p32, p33, parent, p34)
    if v3 then
        if v3 then
            v3:Cancel()
            v3 = nil
        end

        if connection3 then
            connection3:Disconnect()
            connection3 = nil
        end

        if connection4 then
            connection4:Disconnect()
            connection4 = nil
        end
    end

    v3 = p31
    p31:Start(p34)
    connection3 = p31.Finished.Event:Connect(function()
        if v3 then
            v3:Cancel()
            v3 = nil
        end

        if connection3 then
            connection3:Disconnect()
            connection3 = nil
        end

        if connection4 then
            connection4:Disconnect()
            connection4 = nil
        end

        if p33 then
            local EquippedTool = GetEquippedTool(parent)

            if EquippedTool then
                EquippedTool:Activate()
            end
        end
    end)
    connection4 = p31.PathFailed.Event:Connect(function()
        if v3 then
            v3:Cancel()
            v3 = nil
        end

        if connection3 then
            connection3:Disconnect()
            connection3 = nil
        end

        if connection4 then
            connection4:Disconnect()
            connection4 = nil
        end

        if p34 == nil or p34 then
            if failureAnimationEnabled and not (v3 and v3:IsActive()) then
                ClickToMoveDisplay.PlayFailureAnimation()
            end

            ClickToMoveDisplay.DisplayFailureWaypoint(p32)
        end
    end)
end

local function ShowPathFailedFeedback(p35)
    if v3 and v3:IsActive() then
        v3:Cancel()
    end

    if failureAnimationEnabled then
        ClickToMoveDisplay.PlayFailureAnimation()
    end

    ClickToMoveDisplay.DisplayFailureWaypoint(p35)
end

function OnTap(p36: table, p37: vector?, p38: boolean?)
    local CurrentCamera = Workspace.CurrentCamera
    local Character = LocalPlayer.Character
    local v31 = LocalPlayer and LocalPlayer.Character
    local v32

    if v31 then
        local v33 = t3[LocalPlayer]

        if v33 and v33.Parent == v31 then
            v32 = v33
        else
            t3[LocalPlayer] = nil

            local Humanoid = v31:FindFirstChildOfClass("Humanoid")

            if Humanoid then
                t3[LocalPlayer] = Humanoid
            end

            v32 = Humanoid
        end
    else
        v32 = nil
    end

    if v32 == nil or not (v32.Health > 0) then
        return
    end

    if #p36 ~= 1 and not p37 then
        if #p36 >= 2 and CurrentCamera then
            local EquippedTool = GetEquippedTool(Character)

            if EquippedTool then
                EquippedTool:Activate()
            end
        end
    elseif CurrentCamera then
        local ray = CurrentCamera:ScreenPointToRay(p36[1].X, p36[1].Y)
        local ray2 = Ray.new(ray.Origin, ray.Direction * 1000)
        local v34 = LocalPlayer and LocalPlayer.Character

        if v34 then
            local v37 = t3[LocalPlayer]

            if not v37 or v37.Parent ~= v34 then
                t3[LocalPlayer] = nil

                local Humanoid = v34:FindFirstChildOfClass("Humanoid")

                if Humanoid then
                    t3[LocalPlayer] = Humanoid
                end
            end
        end

        local Raycast = t2.Raycast

        if not list then
            list = {}
            assert(list, "")
            table.insert(list, LocalPlayer and LocalPlayer.Character)
        end

        local v35, v38, targetSurfaceNormal

        v38, v35, targetSurfaceNormal = Raycast(ray2, true, list)

        local v36, v39 = t2.FindCharacterAncestor(v38)

        if p38 and v39 and StarterGui:GetCore("AvatarContextMenuEnabled") and Players:GetPlayerFromCharacter(v39.Parent) then
            if v3 then
                v3:Cancel()
                v3 = nil
            end

            if connection3 then
                connection3:Disconnect()
                connection3 = nil
            end

            if connection4 then
                connection4:Disconnect()
                connection4 = nil
            end
        else
            if p37 then
                v35 = p37
                v36 = nil
            end

            if v35 and Character then
                if v3 then
                    v3:Cancel()
                    v3 = nil
                end

                if connection3 then
                    connection3:Disconnect()
                    connection3 = nil
                end

                if connection4 then
                    connection4:Disconnect()
                    connection4 = nil
                end

                local v40 = Pather(v35, targetSurfaceNormal)

                if v40:IsValidPath() then
                    HandleMoveTo(v40, v35, v36, Character)
                else
                    v40:Cleanup()

                    if v3 and v3:IsActive() then
                        v3:Cancel()
                    end

                    if failureAnimationEnabled then
                        ClickToMoveDisplay.PlayFailureAnimation()
                    end

                    ClickToMoveDisplay.DisplayFailureWaypoint(v35)
                end
            end
        end
    end
end

local function DisconnectEvent(connection)
    if connection then
        connection:Disconnect()
    end
end

local Keyboard = require(script.Parent:WaitForChild("Keyboard"))
local self = setmetatable({}, Keyboard)

self.__index = self

function self.new(p39)
    local v41 = setmetatable(Keyboard.new(p39), self)

    v41.fingerTouches = {}
    v41.numUnsunkTouches = 0
    v41.mouse1Down = tick()
    v41.mouse1DownPos = Vector2.new()
    v41.mouse2DownTime = tick()
    v41.mouse2DownPos = Vector2.new()
    v41.mouse2UpTime = tick()
    v41.keyboardMoveVector = Vector3.new(0, 0, 0)
    v41.tapConn = nil
    v41.inputBeganConn = nil
    v41.inputChangedConn = nil
    v41.inputEndedConn = nil
    v41.humanoidDiedConn = nil
    v41.characterChildAddedConn = nil
    v41.onCharacterAddedConn = nil
    v41.characterChildRemovedConn = nil
    v41.renderSteppedConn = nil
    v41.menuOpenedConnection = nil
    v41.running = false
    v41.wasdEnabled = false

    return v41
end

function self:DisconnectEvents()
    local tapConn = self.tapConn

    if tapConn then
        tapConn:Disconnect()
    end

    local inputBeganConn = self.inputBeganConn

    if inputBeganConn then
        inputBeganConn:Disconnect()
    end

    local inputChangedConn = self.inputChangedConn

    if inputChangedConn then
        inputChangedConn:Disconnect()
    end

    local inputEndedConn = self.inputEndedConn

    if inputEndedConn then
        inputEndedConn:Disconnect()
    end

    local humanoidDiedConn = self.humanoidDiedConn

    if humanoidDiedConn then
        humanoidDiedConn:Disconnect()
    end

    local characterChildAddedConn = self.characterChildAddedConn

    if characterChildAddedConn then
        characterChildAddedConn:Disconnect()
    end

    local onCharacterAddedConn = self.onCharacterAddedConn

    if onCharacterAddedConn then
        onCharacterAddedConn:Disconnect()
    end

    local renderSteppedConn = self.renderSteppedConn

    if renderSteppedConn then
        renderSteppedConn:Disconnect()
    end

    local characterChildRemovedConn = self.characterChildRemovedConn

    if characterChildRemovedConn then
        characterChildRemovedConn:Disconnect()
    end

    local menuOpenedConnection = self.menuOpenedConnection

    if menuOpenedConnection then
        menuOpenedConnection:Disconnect()
    end
end

function self:OnTouchBegan(input, gameProcessed)
    if self.fingerTouches[input] == nil and not gameProcessed then
        self.numUnsunkTouches += 1
    end

    self.fingerTouches[input] = gameProcessed
end

function self:OnTouchChanged(input, gameProcessed)
    if self.fingerTouches[input] == nil then
        self.fingerTouches[input] = gameProcessed

        if not gameProcessed then
            self.numUnsunkTouches += 1
        end
    end
end

function self:OnTouchEnded(input, _)
    if self.fingerTouches[input] ~= nil and self.fingerTouches[input] == false then
        self.numUnsunkTouches -= 1
    end

    self.fingerTouches[input] = nil
end

function self:OnCharacterAdded(character)
    self:DisconnectEvents()
    self.inputBeganConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if input.UserInputType == Enum.UserInputType.Touch then
            self:OnTouchBegan(input, gameProcessed)
        end

        if self.wasdEnabled
            and gameProcessed == false
            and input.UserInputType == Enum.UserInputType.Keyboard
            and t1[input.KeyCode] then
            if v3 then
                v3:Cancel()
                v3 = nil
            end

            if connection3 then
                connection3:Disconnect()
                connection3 = nil
            end

            if connection4 then
                connection4:Disconnect()
                connection4 = nil
            end

            ClickToMoveDisplay.CancelFailureAnimation()
        end

        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            self.mouse1DownTime = tick()
            self.mouse1DownPos = input.Position
        end

        if input.UserInputType == Enum.UserInputType.MouseButton2 then
            self.mouse2DownTime = tick()
            self.mouse2DownPos = input.Position
        end
    end)
    self.inputChangedConn = UserInputService.InputChanged:Connect(function(input, gameProcessed)
        if input.UserInputType == Enum.UserInputType.Touch then
            self:OnTouchChanged(input, gameProcessed)
        end
    end)
    self.inputEndedConn = UserInputService.InputEnded:Connect(function(input, gameProcessed)
        if input.UserInputType == Enum.UserInputType.Touch then
            self:OnTouchEnded(input, gameProcessed)
        end

        if input.UserInputType == Enum.UserInputType.MouseButton2 then
            self.mouse2UpTime = tick()

            local Position = input.Position
            local v42 = v3 or self.keyboardMoveVector.Magnitude <= 0

            if self.mouse2UpTime - self.mouse2DownTime < 0.25 and (Position - self.mouse2DownPos).magnitude < 5 and v42 then
                local t6 = { Position }

                OnTap(t6)
            end
        end
    end)
    self.tapConn = UserInputService.TouchTap:Connect(function(p46, p47)
        if not p47 then
            OnTap(p46, nil, true)
        end
    end)
    self.menuOpenedConnection = GuiService.MenuOpened:Connect(function()
        if v3 then
            v3:Cancel()
            v3 = nil
        end

        if connection3 then
            connection3:Disconnect()
            connection3 = nil
        end

        if connection4 then
            connection4:Disconnect()
            connection4 = nil
        end
    end)

    local function OnCharacterChildAdded(child)
        if UserInputService.TouchEnabled and child:IsA("Tool") then
            child.ManualActivationOnly = true
        end

        if child:IsA("Humanoid") then
            local humanoidDiedConn = self.humanoidDiedConn

            if humanoidDiedConn then
                humanoidDiedConn:Disconnect()
            end

            self.humanoidDiedConn = child.Died:Connect(function()
            end)
        end
    end

    self.characterChildAddedConn = character.ChildAdded:Connect(function(child)
        OnCharacterChildAdded(child)
    end)
    self.characterChildRemovedConn = character.ChildRemoved:Connect(function(child)
        if UserInputService.TouchEnabled and child:IsA("Tool") then
            child.ManualActivationOnly = false
        end
    end)

    for _, child in pairs(character:GetChildren()) do
        OnCharacterChildAdded(child)
    end
end

function self:Start()
    self:Enable(true)
end

function self:Stop()
    self:Enable(false)
end

function self.CleanupPath(_)
    if v3 then
        v3:Cancel()
        v3 = nil
    end

    if connection3 then
        connection3:Disconnect()
        connection3 = nil
    end

    if connection4 then
        connection4:Disconnect()
        connection4 = nil
    end
end

function self:Enable(enabled: boolean, p52: boolean, touchJumpController)
    if enabled then
        if not self.running then
            if LocalPlayer.Character then
                self:OnCharacterAdded(LocalPlayer.Character)
            end

            self.onCharacterAddedConn = LocalPlayer.CharacterAdded:Connect(function(character)
                self:OnCharacterAdded(character)
            end)
            self.running = true
        end

        self.touchJumpController = touchJumpController

        if self.touchJumpController then
            self.touchJumpController:Enable(self.jumpEnabled)
        end
    else
        if self.running then
            self:DisconnectEvents()

            if v3 then
                v3:Cancel()
                v3 = nil
            end

            if connection3 then
                connection3:Disconnect()
                connection3 = nil
            end

            if connection4 then
                connection4:Disconnect()
                connection4 = nil
            end

            if UserInputService.TouchEnabled then
                local Character = LocalPlayer.Character

                if Character then
                    for _, child in pairs(Character:GetChildren()) do
                        if child:IsA("Tool") then
                            child.ManualActivationOnly = false
                        end
                    end
                end
            end

            self.running = false
        end

        if self.touchJumpController and not self.jumpEnabled then
            self.touchJumpController:Enable(true)
        end

        self.touchJumpController = nil
    end

    if UserUpdateInputConnections then
        Keyboard.Enable(self, enabled)
    elseif UserInputService.KeyboardEnabled and enabled ~= self.enabled then
        self.forwardValue = 0
        self.backwardValue = 0
        self.leftValue = 0
        self.rightValue = 0
        self.moveVector = Vector3.new(0, 0, 0)

        if enabled then
            self:BindContextActions()
            self:ConnectFocusEventListeners()
        else
            self:UnbindContextActions()
            self:DisconnectFocusEventListeners()
        end
    end

    self.wasdEnabled = enabled and p52 or false
    self.enabled = enabled
end

function self:OnRenderStepped(p54)
    self.isJumping = false

    if v3 then
        v3:OnRenderStepped(p54)

        if v3 then
            self.moveVector = v3.NextActionMoveDirection
            self.moveVectorIsCameraRelative = false

            if v3.NextActionJump then
                self.isJumping = true
            end
        else
            self.moveVector = self.keyboardMoveVector
            self.moveVectorIsCameraRelative = true
        end
    else
        self.moveVector = self.keyboardMoveVector
        self.moveVectorIsCameraRelative = true
    end

    if self.jumpRequested then
        self.isJumping = true
    end
end

function self:UpdateMovement(userInputState)
    if userInputState == Enum.UserInputState.Cancel then
        self.keyboardMoveVector = Vector3.new(0, 0, 0)
    elseif self.wasdEnabled then
        self.keyboardMoveVector = Vector3.new(
            self.leftValue + self.rightValue,
            0,
            self.forwardValue + self.backwardValue
        )
    end
end

function self.UpdateJump(_)
end

function self.SetShowPath(_, showPath2)
    showPath = showPath2
end

function self.GetShowPath(_)
    return showPath
end

function self.SetWaypointTexture(_, waypointTexture)
    ClickToMoveDisplay.SetWaypointTexture(waypointTexture)
end

function self.GetWaypointTexture(_)
    return ClickToMoveDisplay.GetWaypointTexture()
end

function self.SetWaypointRadius(_, waypointRadius)
    ClickToMoveDisplay.SetWaypointRadius(waypointRadius)
end

function self.GetWaypointRadius(_)
    return ClickToMoveDisplay.GetWaypointRadius()
end

function self.SetEndWaypointTexture(_, endWaypointTexture)
    ClickToMoveDisplay.SetEndWaypointTexture(endWaypointTexture)
end

function self.GetEndWaypointTexture(_)
    return ClickToMoveDisplay.GetEndWaypointTexture()
end

function self.SetWaypointsAlwaysOnTop(_, waypointsAlwaysOnTop)
    ClickToMoveDisplay.SetWaypointsAlwaysOnTop(waypointsAlwaysOnTop)
end

function self.GetWaypointsAlwaysOnTop(_)
    return ClickToMoveDisplay.GetWaypointsAlwaysOnTop()
end

function self.SetFailureAnimationEnabled(_, failureAnimationEnabled2)
    failureAnimationEnabled = failureAnimationEnabled2
end

function self.GetFailureAnimationEnabled(_)
    return failureAnimationEnabled
end

function self.SetIgnoredPartsTag(_, ignoredPartsTag)
    UpdateIgnoreTag(ignoredPartsTag)
end

function self.GetIgnoredPartsTag(_)
    return tag
end

function self.SetUseDirectPath(_, useDirectPath2)
    useDirectPath = useDirectPath2
end

function self.GetUseDirectPath(_)
    return useDirectPath
end

function self.SetAgentSizeIncreaseFactor(_: table, agentSizeIncreaseFactor: number)
    n1 = agentSizeIncreaseFactor / 100 + 1
end

function self.GetAgentSizeIncreaseFactor(_)
    return (n1 - 1) * 100
end

function self.SetUnreachableWaypointTimeout(_, unreachableWaypointTimeout)
    n2 = unreachableWaypointTimeout
end

function self.GetUnreachableWaypointTimeout(_)
    return n2
end

function self:SetUserJumpEnabled(jumpEnabled)
    self.jumpEnabled = jumpEnabled

    if self.touchJumpController then
        self.touchJumpController:Enable(jumpEnabled)
    end
end

function self:GetUserJumpEnabled()
    return self.jumpEnabled
end

function self.MoveTo(_, p80, p81, p82)
    local Character = LocalPlayer.Character

    if Character == nil then
        return false
    end

    local v43 = Pather(p80, Vector3.new(0, 1, 0), p82)

    if v43 and v43:IsValidPath() then
        HandleMoveTo(v43, p80, nil, Character, p81)

        return true
    end

    return false
end

return self
