local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ActionButtonService = require(ReplicatedStorage.ActionButton.ActionButtonService)
local Maid = require(ReplicatedStorage.Std.Maid)
local R15IKv2 = require(ReplicatedStorage.Module.R15IKv2)
local Spring = require(ReplicatedStorage.Std.Spring)
local Players = game:GetService("Players")
local BoatConsts = require(ReplicatedStorage.Game.Boat.BoatConsts)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local Interval = require(ReplicatedStorage.Std.Interval)
require(ReplicatedStorage.Std.Raycast)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local LocalPlayer = Players.LocalPlayer

local function GetMoveVector()
    return (Vector3.new())
end

local ControlModule = LocalPlayer.PlayerScripts:WaitForChild("PlayerModule", 5).ControlModule

if ControlModule then
    ControlModule = require(ControlModule)

    function GetMoveVector()
        return ControlModule:GetMoveVector()
    end
end

local function SetHumanoidEnabled(humanoid, enabled)
    for _, enumItem in next, Enum.HumanoidStateType:GetEnumItems() do
        if enumItem ~= Enum.HumanoidStateType.Dead
            and enumItem ~= Enum.HumanoidStateType.None
            and enumItem ~= Enum.HumanoidStateType.Jumping then
            humanoid:SetStateEnabled(enumItem, enabled)
        end
    end
end

local function MakeSound(p1)
    local Sound = Instance.new("Sound")

    Sound.Volume = 0
    Sound.SoundId = "rbxassetid://" .. p1
    Sound.Looped = true
    Sound.EmitterSize = 10
    Sound.MaxDistance = 160

    return Sound
end

local JetSki = {}

JetSki.__ClassName = "JetSki"
JetSki.__index = JetSki

function JetSki.FromPacket(self)
    setmetatable(self, JetSki)
    assert(self.Id)
    assert(self.Model)
    assert(self.Seats)

    local BoundingBox = self.Model.BoundingBox
    local Engine = self.Model.Physics.Engine

    self.BodyGyro = Engine.BodyGyro
    self.VectorForce = Engine.VectorForce
    self.EnginePart = Engine
    self.BoundingBox = BoundingBox
    self.Maid = Maid.new()
    self.maid = self.Maid

    local AreTiresPopped = false

    self.maid:GiveTask(Interval.every(0.1):Connect(function()
        local AreTiresPopped2 = self:GetAreTiresPopped()

        if AreTiresPopped2 ~= AreTiresPopped then
            self.Model:FindFirstChild("Model"):FindFirstChild("Body"):FindFirstChild("Smoke").Enabled = AreTiresPopped2
        end

        AreTiresPopped = AreTiresPopped2
    end))

    return self
end

function JetSki.GetAreTiresPopped(self)
    return (self.Model:GetAttribute(BoatConsts.TIRES_POPPED_AT_ATTR_NAME) or 0) + VehicleUtils.getVehicleCombatConfig("JetSki").DisableDuration > workspace:GetServerTimeNow()
end

function JetSki.GetSeatFromPlayer(self, player)
    assert(player)

    for i = 1, #self.Seats do
        local seat = self.Seats[i]

        if seat.Occupied and seat.Player == player then
            return seat
        end
    end

    return false
end

local function UpdateArms(p5, p6)
    local IKP = p6.IKP

    if p5.Model:IsDescendantOf(workspace) then
        local Steering = p5.Model.Model.Steering

        IKP.RightArm = Steering.CFrame * Vector3.new(1.2, 0.6, 1.1)
        IKP.LeftArm = Steering.CFrame * Vector3.new(-1.2, 0.6, 1.1)
        R15IKv2.Arms(IKP)
        IKP.RightWrist.Transform = CFrame.Angles(0, 1.5707963267948966, 0) * IKP.RightWrist.C1
        IKP.LeftWrist.Transform = CFrame.Angles(0, -1.5707963267948966, 0) * IKP.LeftWrist.C1
    end
end

local function UpdateForces(self, target, p8)
    local AreTiresPopped = self:GetAreTiresPopped()
    local VectorForce = self.VectorForce
    local BodyGyro = self.BodyGyro
    local EnginePart = self.EnginePart
    local BoundingBox = self.BoundingBox
    local _CFrame = EnginePart.CFrame
    local BuoyancySensor = self.BuoyancySensor

    if not BuoyancySensor then
        BuoyancySensor = Instance.new("BuoyancySensor")
        BuoyancySensor.Parent = BoundingBox
        self.BuoyancySensor = BuoyancySensor
        self.maid.sensor = BuoyancySensor
    end

    local TouchingSurface = BuoyancySensor.TouchingSurface
    local speed = EnginePart.Velocity.Magnitude

    if self.Model:IsDescendantOf(workspace) then
        local Skeleton = self.Model.Skeleton

        Skeleton.JetEmitter.Particle.Enabled = TouchingSurface and speed > 20
        Skeleton.MistEmitter.Particle.Enabled = TouchingSurface and speed > 50
        Skeleton.WakeEmitter.Particle.Enabled = TouchingSurface and speed > 100
    end

    local n1 = 0

    if target > 0 then
        n1 = -6000 * target
    elseif target < 0 then
        n1 = -1000 * target
    end

    if TouchingSurface == false then
        n1 *= 0.3
    end

    if AreTiresPopped then
        n1 *= 0.05
    end

    VectorForce.Force = Vector3.new(0, 0, n1)
    BodyGyro.CFrame = CFrame.new(Vector3.new(), _CFrame.LookVector) * CFrame.Angles(0, 0, p8 * 3.141592653589793 * 0.2) + _CFrame.p

    local localRotVelocity = _CFrame:VectorToObjectSpace(EnginePart.RotVelocity)
    local vector = Vector3.new(
        localRotVelocity.X * (if TouchingSurface then 1 else 0.8),
        localRotVelocity.Y * 0.9 + p8 * 0.3,
        localRotVelocity.Z
    )

    EnginePart.RotVelocity = _CFrame:VectorToWorldSpace(vector)

    return vector
end

local function MountLocalPlayer(self, player, p10)
    assert(player)
    assert(p10)

    local Character = player.Character

    assert(Character)

    local Humanoid = Character:FindFirstChild("Humanoid")

    assert(Humanoid)
    SetHumanoidEnabled(Humanoid, false)
    Humanoid:ChangeState(Enum.HumanoidStateType.PlatformStanding)

    local spring = Spring.new(0, 0, 0.9, 30)
    local spring2 = Spring.new(0, 0, 0.6, 10)
    local Neck = Character.Head.Neck
    local Waist = Character.UpperTorso.Waist
    local C1 = Neck.C1
    local C1_2 = Waist.C1
    local cframe = CFrame.new(C1.Position)
    local cframe2 = CFrame.new(C1_2.Position)
    local v1 = cframe:Inverse() * C1
    local v2 = cframe2:Inverse() * C1_2
    local Maid = p10.Maid

    local function Stepped()
        if p10.JointWaistTransform then
            Waist.Transform = p10.JointWaistTransform * Waist.Transform
            Neck.Transform = p10.JointNeckTransform * Neck.Transform
        end

        UpdateArms(self, p10)
    end

    Maid:GiveTask(RunService.Stepped:Connect(Stepped))

    local t1 = { 0, 0, 0, 0 }
    local t2 = {
        [Enum.KeyCode.A] = 2,
        [Enum.KeyCode.D] = 4,
        [Enum.KeyCode.ButtonR2] = 1,
        [Enum.KeyCode.ButtonL2] = 3
    }

    local function Heartbeat()
        local target = t1[1] - t1[3]
        local v3 = t1[2] - t1[4]

        if InputUtils.isTouch() then
            local v7 = math.clamp(GetMoveVector().X, -1, 1)

            v3 = -v7 * math.abs(v7)
        end

        local v4 = spring:SetTarget(UpdateForces(self, target, v3).Y * 0.3)
        local v5 = spring2:SetTarget(target)
        local cframe = CFrame.Angles(-v5 * 0.15 + math.abs(v4) * 0.2, -v4 * 0.5, 0)
        local v6 = CFrame.Angles(-0.6283185307179586 + v5 * 0.3 - math.abs(v4) * 0.3, 0, 0) * CFrame.Angles(0, -v4 * 0.1, 0)

        p10.JointWaistTransform = cframe:Inverse() * v2
        p10.JointNeckTransform = v6:Inverse() * v1

        local SteeringMotor = p10.SteeringMotor

        SteeringMotor.C1 = SteeringMotor.C0:inverse() * CFrame.new(0, 0.4, -0.39999999999999997) * CFrame.Angles(0, v4 * 0.5, 0) * CFrame.new(0, 0, 0.6) * SteeringMotor.C0

        if p10.Driver then
            local IdleSound = self.IdleSound
            local LowSound = self.LowSound
            local speed = self.EnginePart.Velocity.Magnitude

            IdleSound.Volume = math.exp(-speed / 50) * 0.5
            LowSound.Volume = (1 - math.exp(-speed / 50)) * 0.5
            LowSound.PlaybackSpeed = 1 - math.exp(-speed / 50)
        end
    end

    Maid:GiveTask(RunService.Heartbeat:Connect(Heartbeat))

    local function InputBegan(input, gameProcessed)
        if gameProcessed then
            return true
        end

        if input.UserInputType == Enum.UserInputType.Keyboard and t2[input.KeyCode] then
            t1[t2[input.KeyCode]] = 1
        end
    end

    Maid:GiveTask(UserInputService.InputBegan:Connect(InputBegan))

    local function InputEnded(input, gameProcessed)
        if gameProcessed then
            return true
        end

        if input.UserInputType == Enum.UserInputType.Keyboard and t2[input.KeyCode] then
            t1[t2[input.KeyCode]] = 0
        end
    end

    Maid:GiveTask(UserInputService.InputEnded:Connect(InputEnded))

    local function InputChanged(input)
        if input.UserInputType == Enum.UserInputType.Gamepad1 then
            local KeyCode = input.KeyCode

            if KeyCode == Enum.KeyCode.Thumbstick1 then
                local Position = input.Position
                local X = Position.X

                t1[2] = X < -0.24 and (-X) ^ 2 or 0
                t1[4] = X > 0.24 and X ^ 2 or 0
            elseif KeyCode == Enum.KeyCode.ButtonR2 or KeyCode == Enum.KeyCode.ButtonL2 then
                local Z = input.Position.Z

                t1[t2[KeyCode]] = Z > 0.05 and Z ^ 0.5 or 0
            end
        end
    end

    Maid:GiveTask(UserInputService.InputChanged:Connect(InputChanged))
    p10.Maid:GiveTask(ActionButtonService.add({
        name = "forward",
        primary = true,
        priority = 1000,
        saturateTo = 0,
        image = "rbxassetid://7858765663",
        keyCodes = { Enum.KeyCode.W },
        onPressed = function()
            t1[1] = 1
        end,
        onReleased = function()
            t1[1] = 0
        end
    }))
    p10.Maid:GiveTask(ActionButtonService.add({
        name = "backward",
        primary = true,
        priority = 700,
        saturateTo = 0,
        image = "rbxassetid://7858764373",
        keyCodes = { Enum.KeyCode.S },
        onPressed = function()
            t1[3] = 1
        end,
        onReleased = function()
            t1[3] = 0
        end
    }))
end

local function MountThirdPlayer(p11, p12, p13)
    assert(p12)
    assert(p13)

    local EnginePart = p11.EnginePart
    local Maid = p13.Maid

    local function Stepped()
        UpdateArms(p11, p13)

        local localRotVelocity = EnginePart.CFrame:VectorToObjectSpace(EnginePart.RotVelocity)
        local SteeringMotor = p13.SteeringMotor

        SteeringMotor.C1 = SteeringMotor.C0:inverse() * CFrame.new(0, 0.4, -0.39999999999999997) * CFrame.Angles(0, localRotVelocity.Y * 0.3 * 0.5, 0) * CFrame.new(0, 0, 0.6) * SteeringMotor.C0

        if p13.Driver then
            local IdleSound = p11.IdleSound
            local LowSound = p11.LowSound
            local speed = p11.EnginePart.Velocity.Magnitude

            IdleSound.Volume = math.exp(-speed / 50) * 0.5
            LowSound.Volume = (1 - math.exp(-speed / 50)) * 0.5
            LowSound.PlaybackSpeed = 1 - math.exp(-speed / 50)
        end
    end

    Maid:GiveTask(RunService.Stepped:Connect(Stepped))
end

function JetSki.MountPlayer(self, player, p15)
    assert(player)
    assert(p15)

    if p15.Driver then
        local Character = player.Character

        assert(Character)
        p15.IKP = R15IKv2.BuildPacketArms(Character)

        local Sound = Instance.new("Sound")

        Sound.Volume = 0
        Sound.SoundId = "rbxassetid://" .. 657590761
        Sound.Looped = true
        Sound.EmitterSize = 10
        Sound.MaxDistance = 160

        local Sound2 = Instance.new("Sound")

        Sound2.Volume = 0
        Sound2.SoundId = "rbxassetid://" .. 657591400
        Sound2.Looped = true
        Sound2.EmitterSize = 10
        Sound2.MaxDistance = 160
        Sound.Parent = self.EnginePart
        Sound2.Parent = self.EnginePart
        self.IdleSound = Sound
        self.LowSound = Sound2
        self.IdleSound:Play()
        self.LowSound:Play()
    end

    if player == LocalPlayer then
        MountLocalPlayer(self, player, p15)
    else
        assert(player)
        assert(p15)

        local EnginePart = self.EnginePart
        local Maid = p15.Maid

        local function Stepped()
            UpdateArms(self, p15)

            local localRotVelocity = EnginePart.CFrame:VectorToObjectSpace(EnginePart.RotVelocity)
            local SteeringMotor = p15.SteeringMotor

            SteeringMotor.C1 = SteeringMotor.C0:inverse() * CFrame.new(0, 0.4, -0.39999999999999997) * CFrame.Angles(0, localRotVelocity.Y * 0.3 * 0.5, 0) * CFrame.new(0, 0, 0.6) * SteeringMotor.C0

            if p15.Driver then
                local IdleSound = self.IdleSound
                local LowSound = self.LowSound
                local speed = self.EnginePart.Velocity.Magnitude

                IdleSound.Volume = math.exp(-speed / 50) * 0.5
                LowSound.Volume = (1 - math.exp(-speed / 50)) * 0.5
                LowSound.PlaybackSpeed = 1 - math.exp(-speed / 50)
            end
        end

        Maid:GiveTask(RunService.Stepped:Connect(Stepped))
    end
end

local function UnmountLocalPlayer(self, player, seat)
    assert(player)
    assert(seat)

    local Character = player.Character

    if Character and Character:IsDescendantOf(workspace) then
        local Humanoid = Character:FindFirstChild("Humanoid")

        if Humanoid then
            SetHumanoidEnabled(Humanoid, true)
            Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end

    seat.JointWaistTransform = nil
    seat.JointNeckTransform = nil

    local VectorForce = self.VectorForce
    local BodyGyro = self.BodyGyro
    local _CFrame = self.EnginePart.CFrame

    VectorForce.Force = Vector3.new(0, 0, 0)
    BodyGyro.CFrame = CFrame.new(Vector3.new(), _CFrame.LookVector) + _CFrame.p

    local SteeringMotor = seat.SteeringMotor

    SteeringMotor.C1 = SteeringMotor.C0:inverse() * CFrame.new(0, 0.4, -0.39999999999999997) * CFrame.new(0, 0, 0.6) * SteeringMotor.C0

    if self.Model:IsDescendantOf(workspace) then
        local Skeleton = self.Model.Skeleton

        Skeleton.JetEmitter.Particle.Enabled = false
        Skeleton.MistEmitter.Particle.Enabled = false
        Skeleton.WakeEmitter.Particle.Enabled = false
    end
end

function JetSki.UnmountPlayer(self, player, Seat)
    assert(player)

    if Seat == nil then
        Seat = self:GetSeatFromPlayer(player)
    end

    assert(Seat)
    assert(Seat.Occupied == true)

    if Seat.Driver then
        if self.IdleSound then
            self.IdleSound:Destroy()
            self.IdleSound = nil
        end

        if self.LowSound then
            self.LowSound:Destroy()
            self.LowSound = nil
        end
    end

    if player == LocalPlayer then
        UnmountLocalPlayer(self, player, Seat)
    end
end

function JetSki.UnmountSeat(self, seat)
    assert(seat)
    assert(seat.Occupied == true)

    return self:UnmountPlayer(seat.Player, seat)
end

function JetSki.Destroy(self)
    for i = 1, #self.Seats do
        local seat = self.Seats[i]

        if seat.Occupied then
            self:UnmountSeat(seat)
        end
    end

    self.Maid:Destroy()
end

return JetSki
