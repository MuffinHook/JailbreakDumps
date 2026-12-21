local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Parent = script.Parent
local HapticEffect = require(ReplicatedStorage.App.HapticEffect)
local Basic = require(Parent.Basic)
local t1 = {}

t1.Motion = {
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(0, 0, -1),
            ItemRotation = Vector3.new(),
            NeckRotation = Vector3.new(),
            WaistRotation = Vector3.new()
        }
    },
    RightWristRotation = CFrame.new(),
    LeftWristRotation = CFrame.new()
}

local Cuffed = {}

Cuffed.__ClassName = "Cuffed"
Cuffed.__index = Cuffed
setmetatable(Cuffed, Basic)

function Cuffed.new(p1, p2, p3)
    local self = Basic.new(p1, p2, t1, p3)

    setmetatable(self, Cuffed)
    self.SpringItemOffset.Damp = 0.5
    self.SpringItemOffset.Freq = 7
    self.SpringWaistRotation.Damp = 0.5
    self.SpringWaistRotation.Freq = 7
    self.SpringNeckRotation.Damp = 0.5
    self.SpringNeckRotation.Freq = 7
    self.SpringItemOffset:SetTarget(Vector3.new(0, 0, 0.2))
    self.SpringWaistRotation:SetTarget(Vector3.new(-0.5, 0, 0))
    self.SpringNeckRotation:SetTarget(Vector3.new(-0.5, 0, 0))
    self:DefaultDisableCamLock()

    if self.Local then
        HapticEffect.basic(1, 0.2)
    end

    return self
end

function Cuffed.InputBegan(self, ...)
    Basic.InputBegan(self, ...)
end

function Cuffed.InputEnded(_)
end

return Cuffed
