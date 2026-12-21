local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RayCast = require(ReplicatedStorage.Module.RayCast)
local StableForceUtils = require(ReplicatedStorage.Vehicle.StableForceUtils)
local new = Vector3.new
local vector = new()
local Dot = new().Dot
local clamp = math.clamp
local abs = math.abs
local Angles = CFrame.Angles
local Wheel = {}

Wheel.__index = Wheel

function Wheel.new(partNode, p1)
    assert(partNode, "missing PartNode")

    local self = setmetatable({}, Wheel)

    if not p1 then
        local Attachment = Instance.new("Attachment")

        Attachment.Parent = partNode
        self.Attachment = Attachment

        local VectorForce = Instance.new("VectorForce")

        VectorForce.RelativeTo = Enum.ActuatorRelativeTo.Attachment0
        VectorForce.Attachment0 = Attachment
        VectorForce.Force = Vector3.new()
        VectorForce.Parent = partNode
        self.VectorForce = VectorForce

        local Torque = Instance.new("Torque")

        Torque.RelativeTo = Enum.ActuatorRelativeTo.World
        Torque.Attachment0 = Attachment
        Torque.Torque = Vector3.new()
        Torque.Parent = partNode
        self.Torque = Torque
    end

    self.PartNode = partNode
    self.dx = 0
    self.d2x = 0
    self.RotationVisual = 0
    self.VisualHeightFloat = 0
    self.EffectiveMass = 0
    self.IgnoreModel = nil
    self.HeightSuspension = 0
    self.RadiusVisual = 0
    self.Springk = 1.5
    self.SpringB = 3.5
    self.BHFric0 = 7
    self.BFFric0 = 0.02
    self.BFFric1 = 0.005
    self._version = 1
    self._applyForces = not p1

    return self
end

function Wheel:SetSuspensionHeight(heightSuspension)
    assert(heightSuspension)
    self.HeightSuspension = heightSuspension
end

function Wheel:SetVisualRadius(radiusVisual)
    assert(radiusVisual)
    self.RadiusVisual = radiusVisual
end

function Wheel:SetSpringConstants(springk, springB)
    self.Springk = springk
    self.SpringB = springB
end

function Wheel:SetHorizontalFriction(bhFric0)
    self.BHFric0 = bhFric0
end

function Wheel:SetForwardFriction(bfFric0)
    self.BFFric0 = bfFric0
end

function Wheel:SetForwardFriction2(bfFric1)
    self.BFFric1 = bfFric1
end

function Wheel:SetVersion(version)
    self._version = version
end

function Wheel:SetApplyForces(applyForces)
    self._applyForces = applyForces
end

function Wheel:SetGravity(gravity)
    self.Gravity = gravity
end

function Wheel:SetExternalGroundAccel(extGroundAccel)
    self._extGroundAccel = extGroundAccel
end

function Wheel:Update(p13, p14)
    local PartNode = self.PartNode
    local VectorForce = self.VectorForce
    local Torque = self.Torque
    local HeightSuspension = self.HeightSuspension
    local CFrame = PartNode.CFrame
    local EffectiveMass = self.EffectiveMass
    local Springk = self.Springk
    local SpringB = self.SpringB
    local dx = self.dx
    local d2x = self.d2x
    local BHFric0 = self.BHFric0
    local BFFric0 = self.BFFric0

    if p14 then
        CFrame *= Angles(0, p14, 0)
    end

    local p = CFrame.p
    local v1 = -CFrame.UpVector

    if self._version <= 1 then
        p -= v1 * HeightSuspension * 0.5
    end

    local _, position, normal = RayCast.RayIgnoreNonCollide(p, v1, HeightSuspension, self.IgnoreModel)
    local v2 = Dot(position - p, v1)
    local v3 = HeightSuspension - v2
    local v4 = math.max(p13, 0.016666666666666666)
    local v5 = 0.016666666666666666 / v4
    local v6 = SpringB / 60
    local v7 = (v3 - dx) / v4
    local v8 = (v3 - 2 * dx + d2x) * v5 * v5
    local v9

    if v3 > 0 then
        local extraHoldTime = StableForceUtils.getExtraHoldTime(p13)

        v7 += (Dot(PartNode.Velocity, v1) - v7) * math.min(extraHoldTime * 60, 1)

        local v13 = (self.Gravity or workspace.Gravity) * CFrame.UpVector.Y

        v9 = -StableForceUtils.solveSpringDamper(
            Springk * v3 + SpringB * 0.5 * v8,
            Springk,
            v6,
            v7,
            1 / workspace.Gravity,
            v13,
            extraHoldTime
        )
    else
        v9 = -Springk * v3 - v6 * v7 - SpringB * 0.5 * v8
    end

    local localVelocity = CFrame:vectorToObjectSpace(PartNode.Velocity)
    local x = localVelocity.x
    local z = localVelocity.z
    local n1 = 0
    local n2 = 0

    if v3 > 0.01 then
        local BFFric1 = self.BFFric1
        local clampedX = clamp(x, -1000, 1000)

        z = clamp(z, -1000, 1000)
        n1 = -clampedX / 60 * BHFric0 * StableForceUtils.getDamperScale(
            BHFric0 / 60,
            1 / workspace.Gravity,
            StableForceUtils.getExtraHoldTime(p13)
        )
        n2 = -z / 60 * BFFric0 - z * abs(z) * BFFric1 / 60
    end

    local v10 = math.clamp(v9, -2, 2)
    local vector, cross

    if self._applyForces then
        local localVector = PartNode.CFrame:VectorToObjectSpace(normal)
        local v14 = new(0, -v10, 0):Dot(localVector) * localVector + new(n1, 0, 0) + new(0, 0, n2)

        if self._extGroundAccel and v3 > 0.01 then
            v14 += self._extGroundAccel
        end

        vector = EffectiveMass * workspace.Gravity * v14
        cross = PartNode.CFrame:VectorToWorldSpace(vector):Cross(self.Attachment.WorldPosition - PartNode.Position)
    end

    if VectorForce then
        VectorForce.Force = vector or Vector3.new()
    end

    if Torque then
        Torque.Torque = cross or Vector3.new()
    end

    local v11 = z * p13 / self.RadiusVisual
    local rotationVisual = self.RotationVisual + v11

    self.RotationVisual = rotationVisual

    local v12, v15

    if self._version <= 1 then
        v12 = (self.RadiusVisual * 2 + HeightSuspension) * 0.5 - v2
        v15 = 0.2
    else
        v12 = self.RadiusVisual - v2
        v15 = -self.RadiusVisual
    end

    if v15 < v12 then
        v12 = v15
    end

    local VisualHeightFloat: vector = self.VisualHeightFloat

    if VisualHeightFloat < v12 then
        VisualHeightFloat = v12
    else
        VisualHeightFloat += (v12 - VisualHeightFloat) * 0.4
    end

    self.VisualHeightFloat = VisualHeightFloat
    self.d2x = dx
    self.dx = v3

    return VisualHeightFloat, rotationVisual, z * p13
end

function Wheel:Clear()
    if self.VectorForce then
        self.VectorForce.Force = vector
    end

    if self.Torque then
        self.Torque.Torque = vector
    end
end

function Wheel:Destroy()
    if self.VectorForce then
        self.VectorForce:Destroy()
        self.VectorForce = nil
    end

    if self.Torque then
        self.Torque:Destroy()
        self.Torque = nil
    end

    if self.Attachment then
        self.Attachment:Destroy()
        self.Attachment = nil
    end
end

return Wheel
