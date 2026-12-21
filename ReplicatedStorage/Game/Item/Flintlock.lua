local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
local Joint = require(ReplicatedStorage.Std.Joint)
local Spring = require(ReplicatedStorage.Std.Spring)
local RayCast = require(ReplicatedStorage.Module.RayCast)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local Gun = require(script.Parent.Gun)
local cframe = CFrame.new()

local function FromAxisAngle(leverPosition: vector)
    local X = leverPosition.X
    local Y = leverPosition.Y
    local Z = leverPosition.Z
    local v1 = (X * X + Y * Y + Z * Z) ^ 0.5

    if v1 > 1e-5 then
        local v2 = math.sin(v1 * 0.5) / v1

        return CFrame.new(0, 0, 0, v2 * X, v2 * Y, v2 * Z, (math.cos(v1 * 0.5)))
    end

    return cframe
end

local Flintlock = {}

Flintlock.__ClassName = "Flintlock"
Flintlock.__index = Flintlock
setmetatable(Flintlock, Gun)

function Flintlock.new(p1, p2, p3)
    local self = Gun.new(p1, p2, p3)

    setmetatable(self, Flintlock)
    self:Setup(p3)

    return self
end

function Flintlock.SetupModel(self)
    Gun.SetupModel(self)

    local Model = self.Model
    local BoundingBox = self.BoundingBox
    local Lever = Model.Motion.Lever
    local motorLever = Joint.Motor(Lever, BoundingBox)

    Lever.Anchored = false

    local spring = Spring.new(Vector3.new(0, 0, 0), Vector3.new(), 0.8, 20)
    local spring2 = Spring.new(0, 0, 0.9, 20)

    self.MotorLever = motorLever
    self.SpringLever = spring
    self.SpringKnockback = spring2
end

function Flintlock.UpdateItemSprings(self)
    Gun.UpdateItemSprings(self)
    self.LeverPosition = self.SpringLever:Update()
    self.KnockbackPosition = self.SpringKnockback:Update()
end

local lastTime = os.clock()

function Flintlock.UpdateItemJoints(self)
    Gun.UpdateItemJoints(self)
    self.MotorLever.C1 = FromAxisAngle(self.LeverPosition)

    if self.KnockbackPosition > 0.1 and not VehicleUtils.GetLocalVehiclePacket() and not self.Humanoid.Sit then
        self.RootPart.CFrame *= CFrame.new(0, 0, self.KnockbackPosition * 60 * (os.clock() - lastTime))
    end

    lastTime = os.clock()
end

function Flintlock.SetupArmWelds(self)
    Joint.Weld(self.Model.Skeleton.RightArm, self.BoundingBox)
    self.Model.Skeleton.RightArm.Anchored = false
end

function Flintlock.UpdateArmIK(self)
    local IK = self.IK

    IK.RightArm = self.Model.Skeleton.RightArm.Position
    IK.RightAngle = self.Config.Motion.RightElbowAngle
end

function Flintlock.ShootSound(self, p10)
    if not p10 then
        Audio.ObjectLocal(self.Tip, self.Config.Sound.flintlock_shoot, {
            Pitch = 0.7,
            Volume = 0.7
        })
        self.SpringLever:Accelerate(Vector3.new(30, 0, 0))

        if RayCast.RayIgnoreNonCollide(self.RootPart.Position, -self.RootPart.CFrame.LookVector, 5, self.Character) == nil then
            self.SpringKnockback:Accelerate(50)
        end
    end
end

function Flintlock.ReloadDropAmmoSound(self)
    Audio.ObjectLocal(self.Tip, self.Config.Sound.flintlock_reload_open, {
        RollOffMaxDistance = 129
    })
end

function Flintlock.ReloadRefillAmmoSound(self)
    Audio.ObjectLocal(self.Tip, self.Config.Sound.flintlock_reload_close, {
        RollOffMaxDistance = 129
    })
end

return Flintlock
