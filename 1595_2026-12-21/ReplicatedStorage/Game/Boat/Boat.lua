local LocalPlayer = game:GetService("Players").LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ActionButtonService = require(ReplicatedStorage.ActionButton.ActionButtonService)
local BoatConsts = require(ReplicatedStorage.Game.Boat.BoatConsts)
local CharacterUtil = require(ReplicatedStorage.Game.CharacterUtil)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local Interval = require(ReplicatedStorage.Std.Interval)
local Maid = require(ReplicatedStorage.Std.Maid)
require(ReplicatedStorage.Std.Raycast)
local Spring = require(ReplicatedStorage.Std.Spring)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local PlayerModule
Vector3.new()

local function GetMass(parent)
    local total = 0

    for _, child in ipairs(parent:GetChildren()) do
        if child:IsA("BasePart") then
            total += child:GetMass()
        end

        total += GetMass(child)
    end

    return total
end

local cframe = CFrame.new()

local function FromAxisAngle(axisAngle)
    local x = axisAngle.x
    local y = axisAngle.y
    local z = axisAngle.z
    local v1 = (x * x + y * y + z * z) ^ 0.5

    if v1 > 1e-5 then
        local v2 = math.sin(v1 * 0.5) / v1

        return CFrame.new(0, 0, 0, v2 * x, v2 * y, v2 * z, (math.cos(v1 * 0.5)))
    end

    return cframe
end

local Boat = {}

Boat.__ClassName = "Boat"
Boat.__index = Boat

function Boat.Init()
    PlayerModule = require(LocalPlayer.PlayerScripts:WaitForChild("PlayerModule"))
end

function Boat.new(config, meta)
    local self = {}

    setmetatable(self, Boat)
    self.Config = config
    self.Meta = meta
    self.Maid = Maid.new()
    self.maid = self.Maid
    self.BornAt = tick()
    self.WaterHeight = 0
    self.Model = meta.Model
    self.Skeleton = self.Model.Skeleton
    self.PartBase = self.Skeleton:FindFirstChild("Base")
    self.Force = self.PartBase.VectorForce
    self.AlignOrientation = self.PartBase.AlignOrientation
    self:SetupSeats()

    local AreTiresPopped = false

    self.maid:GiveTask(Interval.every(0.1):Connect(function()
        local AreTiresPopped2 = self:GetAreTiresPopped()

        if AreTiresPopped2 ~= AreTiresPopped then
            self.Model:FindFirstChild("Visual"):FindFirstChild("Body"):FindFirstChild("Smoke").Enabled = AreTiresPopped2
        end

        AreTiresPopped = AreTiresPopped2
    end))

    return self
end

function Boat.Setup(self)
    self.SpringForward = Spring.new(0, 0, 1, 10)
    self.SpringAccel = Spring.new(0, 0, 1, 5)
    self.SpringHeading = Spring.new(0, 0, 1, 20)
end

function Boat.SetupSeats(self)
    assert(self.Seats == nil)
    self.Seats = {
        {
            Driver = true,
            Part = assert(self.Model.Seat)
        }
    }
end

function Boat.MountLocalCamera(self, localCamera)
    local Player = localCamera.Player

    assert(Player)

    local CameraMaxZoomDistance = Player.CameraMaxZoomDistance

    localCamera.Maid:GiveTask(function()
        Player.CameraMaxZoomDistance = CameraMaxZoomDistance
    end)
    Player.CameraMaxZoomDistance = 120
end

function Boat.MountPlayer(self, player, localCamera)
    assert(player ~= nil)
    assert(localCamera ~= nil)
    localCamera.Local = player == LocalPlayer
    localCamera.Character = assert(player.Character)
    localCamera.Humanoid = assert(localCamera.Character:FindFirstChild("Humanoid"))
    localCamera.JointNeck = localCamera.Character.Head.Neck
    localCamera.JointWaist = localCamera.Character.UpperTorso.Waist
    CharacterUtil.setHumanoidEnabled(localCamera.Humanoid, false)
    localCamera.Humanoid:ChangeState(Enum.HumanoidStateType.Seated)
    localCamera.Maid:GiveTask(function()
        CharacterUtil.setHumanoidEnabled(localCamera.Humanoid, true)
        localCamera.Humanoid:ChangeState(Enum.HumanoidStateType.Running)
    end)

    if localCamera.Driver then
        self.AlignOrientation.Enabled = true
        self.AlignOrientation.CFrame = self.Model:GetPivot()

        if localCamera.Local then
            self:MountLocalCamera(localCamera)
            self:SetupLocalDriverInputs(localCamera)
        end

        localCamera.Maid:GiveTask(function()
            self.AlignOrientation.Enabled = false

            if self.ForceFront ~= nil then
                self.ForceFront.Force = Vector3.new()
            end
        end)
        localCamera.SpringWaistRotation = Spring.new(Vector3.new(), Vector3.new(), 0.9, 20)
        localCamera.SpringNeckRotation = Spring.new(Vector3.new(), Vector3.new(), 0.9, 20)
        localCamera.Maid:GiveTask(RunService.Heartbeat:Connect(function()
            if self.Model ~= nil then
                self:HeartbeatDriver(localCamera)
            end
        end))
        localCamera.Maid:GiveTask(RunService.PreSimulation:Connect(function()
            if self.Model ~= nil then
                self:ApplyCharacterJoints(localCamera)
            end
        end))
    end
end

function Boat.UnmountSeat(_, seat)
    assert(seat ~= nil)
    assert(seat.Occupied == true)
    seat.Local = nil
end

function Boat.UpdateCharacterJoints(self, camera)
    camera.JointWaistTransform = FromAxisAngle((camera.SpringWaistRotation:Update()))
    camera.JointNeckTransform = FromAxisAngle((camera.SpringNeckRotation:Update()))
end

function Boat.ApplyCharacterJoints(_, camera)
    if camera.JointWaistTransform then
        camera.JointWaist.Transform = camera.JointWaistTransform * camera.JointWaist.Transform
        camera.JointNeck.Transform = camera.JointNeckTransform * camera.JointNeck.Transform
    end
end

local t1 = {
    [Enum.KeyCode.A] = 2,
    [Enum.KeyCode.D] = 4,
    [Enum.KeyCode.ButtonR2] = 1,
    [Enum.KeyCode.ButtonL2] = 3
}

function Boat.UpdateInput(self)
    local forward = self.WASD[1] - self.WASD[3]
    local heading = self.WASD[2] - self.WASD[4]

    if InputUtils.isTouch() then
        local v3 = math.clamp(PlayerModule:GetControls():GetMoveVector().X, -1, 1)

        heading = -v3 * math.abs(v3)
    end

    self.Forward = forward
    self.Heading = heading
    self.SpringForwardp = self.SpringForward:SetTarget(forward)
    self.SpringHeadingp = self.SpringHeading:SetTarget(heading)
    self.SpringAccelp = self.SpringAccel:SetTarget(self.Forward)
end

function Boat.UpdateThirdInput(self)
    error("TODO: Implement")
end

function Boat.CalculateSway(self)
    local elapsed = tick() - self.BornAt
    local v4 = -125925.51356 + self.BornAt
    local v5 = -51235.65816 + self.BornAt
    local v6 = math.cos(elapsed * 1.1 + v4) * 0.1 * (0.5 * (1 - self.SpringForwardp) + 0.5) + math.noise(elapsed, v4) * 0.05
    local v7 = math.abs(self.SpringForwardp)

    self.SwayX = v6 * (1 - v7)
    self.SwayY = (math.sin(elapsed * 0.8 + v5) * 0.4 + math.noise(elapsed, v5) * 0.1) * (1 - v7)
end

function Boat.GetAreTiresPopped(self)
    local tiresPoppedAt = self.Model:GetAttribute(BoatConsts.TIRES_POPPED_AT_ATTR_NAME) or 0
    local Name = self.Model.Name

    return tiresPoppedAt + VehicleUtils.getVehicleCombatConfig(Name).DisableDuration > workspace:GetServerTimeNow()
end

function Boat.UpdatePhysics(self)
    local AreTiresPopped = self:GetAreTiresPopped()
    local BuoyancySensor = self.BuoyancySensor

    if not BuoyancySensor then
        BuoyancySensor = Instance.new("BuoyancySensor")
        BuoyancySensor.Parent = self.PartBase
        self.BuoyancySensor = BuoyancySensor
        self.maid.sensor = BuoyancySensor
    end

    local TouchingSurface = BuoyancySensor.TouchingSurface

    self.AlignOrientation.Enabled = TouchingSurface

    local _CFrame = self.PartBase.CFrame
    local localVelocity = _CFrame:VectorToObjectSpace(self.PartBase.Velocity)
    local v8 = if self.SpringAccelp > 0 then self.Config.SpeedForward else self.Config.SpeedForward * 0.5
    local vector = Vector3.new(0, 0, -self.SpringAccelp * v8)

    if AreTiresPopped then
        vector *= 0.05
    end

    if not TouchingSurface then
        vector *= 0.25
    end

    local FrictionFwd = self.Config.FrictionFwd or 0.05
    local v9 = -Vector3.new(
        localVelocity.X * 3,
        0,
        localVelocity.Z * FrictionFwd + localVelocity.Z * math.abs(localVelocity.Z) * 0.001
    ) * self.PartBase.AssemblyMass

    self.Force.Force = vector * self.PartBase.AssemblyMass * 10 + v9

    local v10 = math.clamp(-_CFrame:VectorToObjectSpace(self.PartBase.RotVelocity).Y / 0.5, -1, 1)
    local v11 = math.clamp(-localVelocity.z / 80, -1, 1) * 0.8 + self.SpringAccelp * 0.2
    local v12 = v10 + self.SwayY
    local v13 = v11 + self.SwayX
    local v14 = self.SpringHeadingp * 3.141592653589793 * self.Config.MaximumTurnAngle
    local TurnCurveCoeff = self.Config.TurnCurveCoeff or 1
    local v15 = -localVelocity.Z
    local v16 = math.clamp((math.abs(v15) - 100) / 800, 0, 1)
    local v17 = math.clamp(1 - TurnCurveCoeff * math.sqrt(v16), 0.05, 1) * v14 * 0.25

    self.AlignOrientation.CFrame = CFrame.new(
        Vector3.new(0, 0, 0),
        Vector3.new(_CFrame.LookVector.X, 0, _CFrame.LookVector.Z).Unit
    ) * CFrame.Angles(0, 0, v12 * 3.141592653589793 * 0.03) * CFrame.Angles(v13 * 3.141592653589793 * 0.02, 0, 0) * CFrame.Angles(0, v17, 0) + _CFrame.p
end

function Boat.HeartbeatDriver(self, camera)
    assert(camera ~= nil)

    if self.Model ~= nil then
        if camera.Local then
            self:UpdateInput()
            self:CalculateSway()
            self:UpdatePhysics()
        else
            self:UpdateThirdInput()
        end

        self:UpdateCharacterJoints(camera)
    end
end

function Boat.SetupLocalDriverInputs(self, camera)
    self.WASD = { 0, 0, 0, 0 }

    local function InputBegan(input, gameProcessed)
        if gameProcessed then
            return true
        end

        if input.UserInputType == Enum.UserInputType.Keyboard and t1[input.KeyCode] then
            self.WASD[t1[input.KeyCode]] = 1
        end
    end

    camera.Maid:GiveTask(UserInputService.InputBegan:Connect(InputBegan))

    local function InputEnded(input, gameProcessed)
        if gameProcessed then
            return true
        end

        if input.UserInputType == Enum.UserInputType.Keyboard and t1[input.KeyCode] then
            self.WASD[t1[input.KeyCode]] = 0
        end
    end

    camera.Maid:GiveTask(UserInputService.InputEnded:Connect(InputEnded))

    local function InputChanged(input)
        if input.UserInputType == Enum.UserInputType.Gamepad1 then
            local KeyCode = input.KeyCode

            if KeyCode == Enum.KeyCode.Thumbstick1 then
                local Position = input.Position
                local X = Position.X

                self.WASD[2] = X < -0.24 and (-X) ^ 2 or 0
                self.WASD[4] = X > 0.24 and X ^ 2 or 0
            elseif KeyCode == Enum.KeyCode.ButtonR2 or KeyCode == Enum.KeyCode.ButtonL2 then
                local Z = input.Position.Z

                self.WASD[t1[KeyCode]] = Z > 0.05 and Z ^ 0.5 or 0
            end
        end
    end

    camera.Maid:GiveTask(UserInputService.InputChanged:Connect(InputChanged))
    camera.Maid:GiveTask(ActionButtonService.add({
        name = "forward",
        primary = true,
        priority = 1000,
        saturateTo = 0,
        image = "rbxassetid://7858765663",
        keyCodes = { Enum.KeyCode.W },
        onPressed = function()
            self.WASD[1] = 1
        end,
        onReleased = function()
            self.WASD[1] = 0
        end
    }))
    camera.Maid:GiveTask(ActionButtonService.add({
        name = "backward",
        primary = true,
        priority = 700,
        saturateTo = 0,
        image = "rbxassetid://7858764373",
        keyCodes = { Enum.KeyCode.S },
        onPressed = function()
            self.WASD[3] = 1
        end,
        onReleased = function()
            self.WASD[3] = 0
        end
    }))
    self:UpdateInput()
end

function Boat.Destroy(self)
    self.Maid:Destroy()
end

return Boat
