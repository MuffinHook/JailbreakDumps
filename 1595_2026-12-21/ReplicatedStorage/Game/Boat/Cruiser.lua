local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local R15IKv2 = require(ReplicatedStorage.Module.R15IKv2)
local Audio = require(ReplicatedStorage.Std.Audio)
local Boat = require(script.Parent.Boat)
local t1 = {}

t1.Cruiser = {
    SpeedForward = 11,
    MaximumTurnAngle = 0.1,
    FrictionFwd = 0.04,
    TurnCurveCoeff = 1
}
t1.SpeedYacht = {
    SpeedForward = 11,
    MaximumTurnAngle = 0.06,
    FrictionFwd = 0,
    TurnCurveCoeff = 1
}

local Cruiser = {}

Cruiser.__ClassName = "Cruiser"
Cruiser.__index = Cruiser
setmetatable(Cruiser, Boat)

function Cruiser.new(p1)
    local v1 = assert(t1[p1.Model.Name])
    local self = Boat.new(v1, p1)

    setmetatable(self, Cruiser)
    self:Setup()
    self.MotorSteeringWheel = self.Model:FindFirstChild("MotorSteeringWheel")

    if self.Model:FindFirstChild("Physics"):FindFirstChild("Motor") then
        self.MotorEngine = self.Model:FindFirstChild("MotorEngine")
        self.MotorBlade = self.Model:FindFirstChild("MotorBlade")
    end

    self.ParticleMist = self.Model.Visual.MistEmitter.Particle
    self.ParticleWake = self.Model.Visual.WakeEmitter.Particle
    self.BladeSpin = 0
    self.IdleSound = Audio.ObjectLocal(self.PartBase, 657590761, {
        Volume = 0,
        Looped = true,
        DoNotPlay = true
    })
    self.LowSound = Audio.ObjectLocal(self.PartBase, 657591400, {
        Volume = 0,
        Looped = true,
        DoNotPlay = true
    })

    return self
end

function Cruiser.Setup(self)
    Boat.Setup(self)
end

function Cruiser.SetupSeats(self)
    Boat.SetupSeats(self)
    table.insert(self.Seats, {
        Part = assert(self.Model.Passenger)
    })
end

function Cruiser.UpdateThirdInput(self)
    self.Heading = math.clamp(self.PartBase.RotVelocity.Y * 2, -1, 1)

    local Velocity = self.PartBase.Velocity

    self.Forward = math.clamp(-self.PartBase.CFrame:VectorToObjectSpace(Velocity).Z / 80, -1, 1)
    self.SpringForwardp = self.SpringForward:SetTarget(self.Forward)
    self.SpringHeadingp = self.SpringHeading:SetTarget(self.Heading)
end

function Cruiser.HeartbeatDriver(self, p6)
    Boat.HeartbeatDriver(self, p6)

    if self.MotorSteeringWheel then
        self.MotorSteeringWheel.C1 = self.MotorSteeringWheel.C0:Inverse() * CFrame.Angles(
            0,
            0,
            self.SpringHeadingp * 3.141592653589793 * 0.3
        ) * self.MotorSteeringWheel.C0
    end

    if self.MotorEngine then
        self.MotorEngine.C1 = self.MotorEngine.C0:Inverse() * CFrame.Angles(
            (1 - math.abs(self.SpringForwardp)) * 3.141592653589793 * 0.1,
            0,
            0
        ) * CFrame.Angles(0, -self.SpringHeadingp * 3.141592653589793 * 0.1, 0) * self.MotorEngine.C0
    end

    if self.MotorBlade then
        self.BladeSpin += self.SpringForwardp
        self.MotorBlade.C1 = self.MotorBlade.C0:Inverse() * CFrame.Angles(self.BladeSpin * 0.75, 0, 0) * self.MotorBlade.C0
    end

    p6.SpringNeckRotation:SetTarget((Vector3.new(
        0.23561944901923448 * math.abs(self.Forward) + 0.15707963267948966 - 0.07853981633974483,
        self.Heading * 3.141592653589793 * 0.2,
        0
    )))
    p6.SpringWaistRotation:SetTarget((Vector3.new(
        -0.23561944901923448 * math.abs(self.Forward) - 0.15707963267948966,
        0,
        self.SpringHeadingp * 3.141592653589793 * 0.05
    )))

    local speed = self.PartBase.Velocity.Magnitude

    self.IdleSound.Volume = math.exp(-speed / 50) * 0.5
    self.LowSound.Volume = (1 - math.exp(-speed / 50)) * 0.5
    self.LowSound.PlaybackSpeed = 1 - math.exp(-speed / 50)

    local enabled = self.SpringForwardp > 0 and speed > 20
    local v2 = self.SpringForwardp > 0 and speed > 30

    if self.ParticleWake.Enabled ~= enabled then
        self.ParticleWake.Enabled = enabled
    end

    if self.ParticleMist.Enabled ~= v2 then
        self.ParticleMist.Enabled = v2
    end
end

function Cruiser.SteppedDriver(self, player)
    local IKP = player.IKP
    local Part0 = self.MotorSteeringWheel.Part0

    IKP.RightArm = Part0.CFrame * Vector3.new(0.6, 0, 0.5)
    IKP.LeftArm = Part0.CFrame * Vector3.new(-0.6, 0, 0.5)
    R15IKv2.Arms(IKP)
end

function Cruiser.MountPlayer(self, p9, player)
    Boat.MountPlayer(self, p9, player)

    if player.Driver then
        player.IKP = R15IKv2.BuildPacketArms(player.Character)
        player.Maid:GiveTask(RunService.Stepped:Connect(function()
            if self.Model ~= nil then
                self:SteppedDriver(player)
            end
        end))
        self.IdleSound:Play()
        self.LowSound:Play()
        player.Maid:GiveTask(function()
            self.IdleSound:Stop()
        end)
        player.Maid:GiveTask(function()
            self.LowSound:Stop()
        end)
        player.Maid:GiveTask(function()
            self.ParticleWake.Enabled = false
            self.ParticleMist.Enabled = false
        end)
        player.SpringNeckRotation.Freq = 10
        player.SpringWaistRotation:SetTarget(Vector3.new(-0.31415927, 0, 0))
        player.SpringWaistRotation.Freq = 10
    end

    if player.Local then
        local track = player.Humanoid:LoadAnimation(ReplicatedStorage.Resource.SitAnimation)

        track:Play()
        player.Maid:GiveTask(function()
            track:Stop()
            track:Destroy()
        end)
    end
end

return Cruiser
