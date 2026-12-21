local VRService = game:GetService("VRService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local PathfindingService = game:GetService("PathfindingService")
local ContextActionService = game:GetService("ContextActionService")
local StarterGui = game:GetService("StarterGui")
local v1
local LocalPlayer = Players.LocalPlayer

local function IsFinite(p1: number)
    return p1 == p1 and p1 ~= (1/0) and p1 ~= (-1/0)
end

local function IsFiniteVector3(p2)
    local x = p2.x
    local v2 = x == x and x ~= (1/0) and x ~= (-1/0)

    if v2 then
        local y = p2.y

        v2 = y == y and y ~= (1/0) and y ~= (-1/0)

        if v2 then
            local z = p2.z

            v2 = z == z and z ~= (1/0) and z ~= (-1/0)
        end
    end

    return v2
end

local BindableEvent = Instance.new("BindableEvent")

BindableEvent.Name = "MovementUpdate"
BindableEvent.Parent = script
coroutine.wrap(function()
    local PathDisplay = script.Parent:WaitForChild("PathDisplay")

    if PathDisplay then
        v1 = require(PathDisplay)
    end
end)()

local BaseCharacterController = require(script.Parent:WaitForChild("BaseCharacterController"))
local self = setmetatable({}, BaseCharacterController)

self.__index = self

function self.new(controlActionPriority)
    local v3 = setmetatable(BaseCharacterController.new(), self)

    v3.CONTROL_ACTION_PRIORITY = controlActionPriority
    v3.navigationRequestedConn = nil
    v3.heartbeatConn = nil
    v3.currentDestination = nil
    v3.currentPath = nil
    v3.currentPoints = nil
    v3.currentPointIdx = 0
    v3.expectedTimeToNextPoint = 0
    v3.timeReachedLastPoint = tick()
    v3.moving = false
    v3.isJumpBound = false
    v3.moveLatch = false
    v3.userCFrameEnabledConn = nil

    return v3
end

function self.SetLaserPointerMode(self, laserPointerMode)
    pcall(function()
        StarterGui:SetCore("VRLaserPointerMode", laserPointerMode)
    end)
end

function self.GetLocalHumanoid(self)
    local Character = LocalPlayer.Character

    if not Character then
        return
    end

    for _, child in pairs(Character:GetChildren()) do
        if child:IsA("Humanoid") then
            return child
        end
    end

    return nil
end

function self.HasBothHandControllers(self)
    return VRService:GetUserCFrameEnabled(Enum.UserCFrame.RightHand)
        and VRService:GetUserCFrameEnabled(Enum.UserCFrame.LeftHand)
end

function self.HasAnyHandControllers(self)
    return VRService:GetUserCFrameEnabled(Enum.UserCFrame.RightHand)
        or VRService:GetUserCFrameEnabled(Enum.UserCFrame.LeftHand)
end

function self.IsMobileVR(self)
    return UserInputService.TouchEnabled
end

function self.HasGamepad(self)
    return UserInputService.GamepadEnabled
end

function self:ShouldUseNavigationLaser()
    if self:IsMobileVR() then
        return true
    end

    if self:HasBothHandControllers() then
        return false
    end

    if not self:HasAnyHandControllers() then
        return not self:HasGamepad()
    end

    return true
end

function self:StartFollowingPath(p11)
    currentPath = p11
    currentPoints = currentPath:GetPointCoordinates()
    currentPointIdx = 1
    moving = true
    timeReachedLastPoint = tick()

    local LocalHumanoid = self:GetLocalHumanoid()

    if LocalHumanoid and LocalHumanoid.Torso and #currentPoints >= 1 then
        expectedTimeToNextPoint = (currentPoints[1] - LocalHumanoid.Torso.Position).magnitude / LocalHumanoid.WalkSpeed
    end

    BindableEvent:Fire("targetPoint", self.currentDestination)
end

function self:GoToPoint(currentDestination)
    currentPath = true
    currentPoints = { currentDestination }
    currentPointIdx = 1
    moving = true

    local LocalHumanoid = self:GetLocalHumanoid()
    local v4 = (LocalHumanoid.Torso.Position - currentDestination).magnitude / LocalHumanoid.WalkSpeed

    timeReachedLastPoint = tick()
    expectedTimeToNextPoint = v4
    BindableEvent:Fire("targetPoint", currentDestination)
end

function self:StopFollowingPath()
    currentPath = nil
    currentPoints = nil
    currentPointIdx = 0
    moving = false
    self.moveVector = Vector3.new(0, 0, 0)
end

function self.TryComputePath(self: table, position: vector, currentDestination: vector)
    local n1 = 0
    local SmoothPath

    while not SmoothPath and n1 < 5 do
        SmoothPath = PathfindingService:ComputeSmoothPathAsync(position, currentDestination, 200)
        n1 += 1

        if SmoothPath.Status == Enum.PathStatus.ClosestNoPath or SmoothPath.Status == Enum.PathStatus.ClosestOutOfRange then
            return nil
        end

        if SmoothPath and SmoothPath.Status == Enum.PathStatus.FailStartNotEmpty then
            position += (currentDestination - position).Unit
            SmoothPath = nil
        end

        if SmoothPath and SmoothPath.Status == Enum.PathStatus.FailFinishNotEmpty then
            currentDestination += Vector3.new(0, 1, 0)
            SmoothPath = nil
        end
    end

    return SmoothPath
end

function self:OnNavigationRequest(p16: CFrame, _: CFrame)
    local Position = p16.Position
    local currentDestination = self.currentDestination
    local x = Position.x
    local v5 = x == x and x ~= (1/0) and x ~= (-1/0)

    if v5 then
        local y = Position.y

        v5 = y == y and y ~= (1/0) and y ~= (-1/0)

        if v5 then
            local z = Position.z

            v5 = z == z and z ~= (1/0) and z ~= (-1/0)
        end
    end

    if not v5 then
        return
    end

    self.currentDestination = Position

    local LocalHumanoid = self:GetLocalHumanoid()

    if not LocalHumanoid or not LocalHumanoid.Torso then
        return
    end

    local TorsoPosition = LocalHumanoid.Torso.Position

    if (self.currentDestination - TorsoPosition).magnitude < 12 then
        self:GoToPoint(self.currentDestination)
    elseif currentDestination and not ((self.currentDestination - currentDestination).magnitude > 4) then
        if moving then
            self.currentPoints[#currentPoints] = self.currentDestination
        else
            self:GoToPoint(self.currentDestination)
        end
    else
        local v6 = self:TryComputePath(TorsoPosition, self.currentDestination)

        if v6 then
            self:StartFollowingPath(v6)

            if v1 then
                v1.setCurrentPoints(self.currentPoints)
                v1.renderPath()
            end
        else
            self:StopFollowingPath()

            if v1 then
                v1.clearRenderedPath()
            end
        end
    end
end

function self:OnJumpAction(_, userInputState, _)
    if userInputState == Enum.UserInputState.Begin then
        self.isJumping = true
    end

    return Enum.ContextActionResult.Sink
end

function self:BindJumpAction(jumpAction)
    if jumpAction then
        if not self.isJumpBound then
            self.isJumpBound = true
            ContextActionService:BindActionAtPriority("VRJumpAction", function()
                return self:OnJumpAction()
            end, false, self.CONTROL_ACTION_PRIORITY, Enum.KeyCode.ButtonA)
        end
    elseif self.isJumpBound then
        self.isJumpBound = false
        ContextActionService:UnbindAction("VRJumpAction")
    end
end

function self:ControlCharacterGamepad(_, userInputState, input)
    if input.KeyCode ~= Enum.KeyCode.Thumbstick1 then
        return
    end

    if userInputState == Enum.UserInputState.Cancel then
        self.moveVector = Vector3.new(0, 0, 0)

        return
    end

    if userInputState ~= Enum.UserInputState.End then
        self:StopFollowingPath()

        if v1 then
            v1.clearRenderedPath()
        end

        if self:ShouldUseNavigationLaser() then
            self:BindJumpAction(true)
            self:SetLaserPointerMode("Hidden")
        end

        if input.Position.magnitude > 0.22 then
            self.moveVector = Vector3.new(input.Position.X, 0, -input.Position.Y)

            if self.moveVector.magnitude > 0 then
                self.moveVector = self.moveVector.unit * math.min(1, input.Position.magnitude)
            end

            self.moveLatch = true
        end
    else
        self.moveVector = Vector3.new(0, 0, 0)

        if self:ShouldUseNavigationLaser() then
            self:BindJumpAction(false)
            self:SetLaserPointerMode("Navigation")
        end

        if self.moveLatch then
            self.moveLatch = false
            BindableEvent:Fire("offtrack")
        end
    end

    return Enum.ContextActionResult.Sink
end

function self:OnHeartbeat(dt)
    local moveVector = self.moveVector
    local LocalHumanoid = self:GetLocalHumanoid()

    if not LocalHumanoid or not LocalHumanoid.Torso then
        return
    end

    if self.moving and self.currentPoints then
        local TorsoPosition = LocalHumanoid.Torso.Position
        local v8 = (currentPoints[1] - TorsoPosition) * Vector3.new(1, 0, 1)
        local magnitude = v8.magnitude
        local goal = v8 / magnitude

        if magnitude < 1 then
            local n2 = 0
            local currentPoint = currentPoints[1]

            for key, currentPoint2 in pairs(currentPoints) do
                if key ~= 1 then
                    local distance = (currentPoint2 - currentPoint).magnitude

                    currentPoint = currentPoint2
                    n2 += distance / LocalHumanoid.WalkSpeed
                end
            end

            table.remove(currentPoints, 1)
            currentPointIdx += 1

            if #currentPoints == 0 then
                self:StopFollowingPath()

                if v1 then
                    v1.clearRenderedPath()
                end

                return
            end

            if v1 then
                v1.setCurrentPoints(currentPoints)
                v1.renderPath()
            end

            expectedTimeToNextPoint = (currentPoints[1] - TorsoPosition).magnitude / LocalHumanoid.WalkSpeed
            timeReachedLastPoint = tick()
        else
            local ignoreList = { game.Players.LocalPlayer.Character, workspace.CurrentCamera }
            local hit, position = workspace:FindPartOnRayWithIgnoreList(
                Ray.new(TorsoPosition - Vector3.new(0, 1, 0), goal * 3),
                ignoreList
            )

            if hit then
                local _, position2 = workspace:FindPartOnRayWithIgnoreList(
                    Ray.new(position + goal * 0.5 + Vector3.new(0, 100, 0), Vector3.new(0, -100, 0)),
                    ignoreList
                )
                local v9 = position2.Y - TorsoPosition.Y

                if v9 < 6 and v9 > -2 then
                    LocalHumanoid.Jump = true
                end
            end

            if tick() - timeReachedLastPoint > expectedTimeToNextPoint + 2 then
                self:StopFollowingPath()

                if v1 then
                    v1.clearRenderedPath()
                end

                BindableEvent:Fire("offtrack")
            end

            moveVector = self.moveVector:Lerp(goal, dt * 10)
        end
    end

    local x = moveVector.x
    local v7 = x == x and x ~= (1/0) and x ~= (-1/0)

    if v7 then
        local y = moveVector.y

        v7 = y == y and y ~= (1/0) and y ~= (-1/0)

        if v7 then
            local z = moveVector.z

            v7 = z == z and z ~= (1/0) and z ~= (-1/0)
        end
    end

    if v7 then
        self.moveVector = moveVector
    end
end

function self:OnUserCFrameEnabled()
    if self:ShouldUseNavigationLaser() then
        self:BindJumpAction(false)
        self:SetLaserPointerMode("Navigation")
    else
        self:BindJumpAction(true)
        self:SetLaserPointerMode("Hidden")
    end
end

function self:Enable(p27)
    self.moveVector = Vector3.new(0, 0, 0)
    self.isJumping = false

    if p27 then
        self.navigationRequestedConn = VRService.NavigationRequested:Connect(function(p28, p29)
            self:OnNavigationRequest(p28, p29)
        end)
        self.heartbeatConn = RunService.Heartbeat:Connect(function(dt)
            self:OnHeartbeat(dt)
        end)
        ContextActionService:BindAction("MoveThumbstick", function(actionName, inputState, inputObject)
            return self:ControlCharacterGamepad(actionName, inputState, inputObject)
        end, false, self.CONTROL_ACTION_PRIORITY, Enum.KeyCode.Thumbstick1)
        ContextActionService:BindActivate(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonR2)
        self.userCFrameEnabledConn = VRService.UserCFrameEnabled:Connect(function()
            self:OnUserCFrameEnabled()
        end)
        self:OnUserCFrameEnabled()
        VRService:SetTouchpadMode(Enum.VRTouchpad.Left, Enum.VRTouchpadMode.VirtualThumbstick)
        VRService:SetTouchpadMode(Enum.VRTouchpad.Right, Enum.VRTouchpadMode.ABXY)
        self.enabled = true
    else
        self:StopFollowingPath()
        ContextActionService:UnbindAction("MoveThumbstick")
        ContextActionService:UnbindActivate(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonR2)
        self:BindJumpAction(false)
        self:SetLaserPointerMode("Disabled")

        if self.navigationRequestedConn then
            self.navigationRequestedConn:Disconnect()
            self.navigationRequestedConn = nil
        end

        if self.heartbeatConn then
            self.heartbeatConn:Disconnect()
            self.heartbeatConn = nil
        end

        if self.userCFrameEnabledConn then
            self.userCFrameEnabledConn:Disconnect()
            self.userCFrameEnabledConn = nil
        end

        self.enabled = false
    end
end

return self
