local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Spring = require(ReplicatedStorage.Std.Spring)
local R15IKv2 = require(ReplicatedStorage.Module.R15IKv2)
local Audio = require(ReplicatedStorage.Std.Audio)
local Boat = require(script.Parent.Boat)
local t1 = {
    SpeedForward = 1.5,
    MaximumTurnAngle = 0.03,
    FrictionFwd = 0.04,
    TurnCurveCoeff = 1
}
local Sloop = {}

Sloop.__ClassName = "Sloop"
Sloop.__index = Sloop
setmetatable(Sloop, Boat)

function Sloop.new(p1)
    local self = Boat.new(t1, p1)

    setmetatable(self, Sloop)
    self:Setup()
    self.PartSailBack = self.Model.Physics.SailBack.Sail
    self.PartSailBackSize = self.PartSailBack.Size
    self.MastMotor = self.Model:FindFirstChild("MastMotor")
    self.MotorSail = self.Model:FindFirstChild("MotorSail")
    self.MotorSteeringWheel = self.Model:FindFirstChild("MotorSteeringWheel")
    self.SoundCreak = Audio.ObjectLocal(self.PartBase, 9058593096, {
        Volume = 0.5,
        EmitterSize = 20,
        Looped = true,
        DoNotPlay = true
    })
    self.SoundWater = Audio.ObjectLocal(self.PartBase, 9058608516, {
        Looped = true,
        EmitterSize = 20,
        DoNotPlay = true
    })
    self.ParticleMist = self.Model.Visual.MistEmitter.Particle
    self.ParticleWake = self.Model.Visual.WakeEmitter.Particle

    return self
end

function Sloop.Setup(self)
    Boat.Setup(self)
    self.SpringSlowHeading = Spring.new(0, 0, 0.25, 4)
    self.LastHeadingSign = 0
end

function Sloop.UpdateInput(self)
    Boat.UpdateInput(self)
    self.SpringSlowHeadingp = self.SpringSlowHeading:SetTarget(self.Heading)
end

function Sloop.UpdateThirdInput(self)
    self.Heading = math.clamp(self.PartBase.RotVelocity.Y * 2, -1, 1)

    local Velocity = self.PartBase.Velocity

    self.Forward = math.clamp(-self.PartBase.CFrame:VectorToObjectSpace(Velocity).Z / 60, -1, 1)
    self.SpringHeadingp = self.SpringHeading:SetTarget(self.Heading)
    self.SpringForwardp = self.SpringForward:SetTarget(self.Forward)
    self.SpringSlowHeadingp = self.SpringSlowHeading:SetTarget(self.Heading)
end

function Sloop.MountPlayer(self, p6, player)
    Boat.MountPlayer(self, p6, player)

    if player.Driver then
        player.IKP = R15IKv2.BuildPacketArms(player.Character)

        if player.Local then
            local track = player.Humanoid:LoadAnimation(ReplicatedStorage.Resource.IdleAnimation)

            track:Play()
            player.Maid:GiveTask(function()
                track:Stop()
                track:Destroy()
            end)
        end

        player.Maid:GiveTask(RunService.Stepped:Connect(function()
            if self.Model ~= nil then
                self:SteppedDriver(player)
            end
        end))
        self.SoundCreak:Play()
        self.SoundWater:Play()
        player.Maid:GiveTask(function()
            self.SoundCreak:Stop()
        end)
        player.Maid:GiveTask(function()
            self.SoundWater:Stop()
        end)
        player.Maid:GiveTask(function()
            self.ParticleWake.Enabled = false
            self.ParticleMist.Enabled = false
        end)
    end
end

function Sloop.SteppedDriver(self, player)
    local IKP = player.IKP
    local Part0 = self.MotorSteeringWheel.Part0
    local SpringHeadingp = self.SpringHeadingp

    IKP.RightArm = Part0.CFrame * Vector3.new(0.15, 0, -1.5)
    IKP.LeftArm = Part0.CFrame * Vector3.new(0.15, -0.1, 1.5)
    IKP.RightWrist.Transform = CFrame.Angles(0, -1.5707963267948966 * (1 - SpringHeadingp), 0)
    IKP.LeftWrist.Transform = CFrame.Angles(0, -1.5707963267948966 * (1 - SpringHeadingp), 0)
    R15IKv2.Arms(IKP)
end

function Sloop.HeartbeatDriver(self, p9)
    Boat.HeartbeatDriver(self, p9)

    local SpringSlowHeadingp, SpringHeadingp, v2

    if p9.Local then
        SpringSlowHeadingp = self.SpringSlowHeadingp + self.SwayY
        SpringHeadingp = self.SpringHeadingp
        v2 = math.abs(self.SpringForwardp)

        local z = math.abs(self.SpringHeadingp) * 0.5 + 0.5

        self.MotorSail.C1 = CFrame.new(0, 0, -z * 0.5)
        self.PartSailBack.Size = self.PartSailBackSize + Vector3.new(0, 0, z)
    else
        SpringSlowHeadingp = self.SpringSlowHeadingp
        SpringHeadingp = self.SpringHeadingp
        v2 = math.abs(self.SpringForwardp)
    end

    self.MastMotor.C1 = CFrame.Angles(0, -SpringSlowHeadingp * 3.141592653589793 * 0.05, 0)
    self.MotorSteeringWheel.C1 = self.MotorSteeringWheel.C0:Inverse() * CFrame.Angles(
        SpringHeadingp * 3.141592653589793 * 0.3,
        0,
        0
    ) * self.MotorSteeringWheel.C0
    self.SoundCreak.Volume = 1 * (0.75 + 0.25 * v2)
    self.SoundWater.Volume = 1 * (0.25 + 0.75 * v2)

    if math.abs(self.Heading) > 0.5 then
        local lastHeadingSign = math.sign(self.Heading)

        if self.LastHeadingSign ~= lastHeadingSign then
            self.LastHeadingSign = lastHeadingSign
            Audio.ObjectLocal(self.PartSailBack, 4828088801, {
                Volume = 0.8
            })
        end
    end

    local speed = self.PartBase.Velocity.Magnitude
    local enabled = self.SpringForwardp > 0 and speed > 20
    local v1 = self.SpringForwardp > 0 and speed > 30

    if self.ParticleWake.Enabled ~= enabled then
        self.ParticleWake.Enabled = enabled
    end

    if self.ParticleMist.Enabled ~= v1 then
        self.ParticleMist.Enabled = v1
    end
end

return Sloop
