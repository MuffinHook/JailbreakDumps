local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
local Joint = require(ReplicatedStorage.Std.Joint)
local Spring = require(ReplicatedStorage.Std.Spring)
local Gun = require(script.Parent.Gun)
local Revolver = {}

Revolver.__ClassName = "Revolver"
Revolver.__index = Revolver
setmetatable(Revolver, Gun)

function Revolver.new(p1, p2, p3)
    local self = Gun.new(p1, p2, p3)

    setmetatable(self, Revolver)
    self:Setup(p3)

    return self
end

function Revolver.SetupModel(self)
    Gun.SetupModel(self)

    local Model = self.Model
    local BoundingBox = self.BoundingBox
    local Cylinder = Model.Motion.Cylinder
    local motorCylinder = Joint.Motor(Cylinder, BoundingBox)

    Cylinder.Anchored = false

    local spring = Spring.new(Vector3.new(), Vector3.new(), 0.6, 20)
    local spring2 = Spring.new(0, 0, 0.6, 10)

    self.MotorCylinder = motorCylinder
    self.SpringCylinder = spring
    self.SpringCylinderSpin = spring2
    self.MotorCylinderC0 = motorCylinder.C0
    self.CylinderTotalSpin = 0

    local Ammo = Model.Motion.Ammo

    Joint.Weld(Ammo, Cylinder)
    Ammo.Anchored = false
    self.PartAmmo = Ammo
end

function Revolver.UpdateItemSprings(self)
    Gun.UpdateItemSprings(self)
    self.CylinderPosition = self.SpringCylinder:Update()

    local cylinderSpin = self.SpringCylinderSpin:Update()

    self.CylinderTotalSpin = (self.CylinderTotalSpin + cylinderSpin) % 6.283185307179586
end

function Revolver.UpdateItemJoints(self)
    Gun.UpdateItemJoints(self)
    self.MotorCylinder.C1 = CFrame.new(self.CylinderPosition) * self.MotorCylinderC0:Inverse() * CFrame.Angles(0, 0, self.CylinderTotalSpin) * self.MotorCylinderC0
end

function Revolver.ShootSound(self, p8)
    if not p8 then
        Audio.ObjectLocal(self.Tip, self.Config.Sound.shoot, {
            Pitch = 1,
            Volume = 0.6
        })
        delay(0.1, function()
            Audio.ObjectLocal(self.Tip, self.Config.Sound.bullet_case, {
                Volume = 0.4,
                Pitch = 1 + math.random() * 0.1 - 0.05
            })
        end)
        self.SpringCylinderSpin:Accelerate(2)
    end
end

function Revolver.ReloadDropAmmoVisual(_)
end

function Revolver.ReloadRefillAmmoVisual(_)
end

function Revolver.ReloadDropAmmoSound(self)
    self.PartAmmo.Transparency = 1
    Audio.ObjectLocal(self.Tip, self.Config.Sound.reload_open)
    self.SpringCylinder:SetTarget(Vector3.new(-0.2, -0.1, 0))
end

function Revolver.ReloadRefillAmmoSound(self)
    self.PartAmmo.Transparency = 0
    self.SpringCylinderSpin:Accelerate(60)

    for _ = 1, 4 do
        Audio.ObjectLocal(self.Tip, self.Config.Sound.bullet_insert)
        wait(0.2)
    end

    Audio.ObjectLocal(self.Tip, self.Config.Sound.reload_close)
    wait(0.2)
    Audio.ObjectLocal(self.Tip, self.Config.Sound.cylinder_spin)
    self.SpringCylinder:SetTarget(Vector3.new(0, 0, 0))
end

return Revolver
