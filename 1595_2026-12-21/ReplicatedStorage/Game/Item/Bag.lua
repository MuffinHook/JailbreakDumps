local Basic = require(script.Parent.Basic)
local t1 = {}

t1.Motion = {
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(1, 1.5, -1),
            ItemRotation = Vector3.new(),
            NeckRotation = Vector3.new(),
            WaistRotation = Vector3.new()
        }
    },
    RightWristRotation = CFrame.new(),
    LeftWristRotation = CFrame.new()
}

local Bag = {}

Bag.__ClassName = "Bag"
Bag.__index = Bag
setmetatable(Bag, Basic)

function Bag.new(p1, p2, p3)
    local self = Basic.new(p1, p2, t1, p3)

    setmetatable(self, Bag)
    self.SpringItemOffset:SetTarget(Vector3.new(1, 2, 0))
    self.SpringNeckRotation:SetTarget(Vector3.new(0.35, 0, 0))
    self.SpringWaistRotation:SetTarget(Vector3.new(-0.35, 0, 0))
    self:DefaultDisableCamLock()

    return self
end

function Bag.GetLeftArmPosition(_)
    return nil
end

function Bag.InputBegan(self, ...)
    Basic.InputBegan(self, ...)
end

function Bag.InputEnded(_)
end

return Bag
