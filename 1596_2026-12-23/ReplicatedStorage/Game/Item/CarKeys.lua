local Basic = require(script.Parent.Basic)
local t1 = {}

t1.Motion = {
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(1, 0.6, -1.5),
            ItemRotation = Vector3.new(),
            NeckRotation = Vector3.new(),
            WaistRotation = Vector3.new()
        }
    },
    RightWristRotation = CFrame.new(),
    LeftWristRotation = CFrame.new()
}

local CarKeys = {}

CarKeys.__ClassName = "CarKeys"
CarKeys.__index = CarKeys
setmetatable(CarKeys, Basic)

function CarKeys.new(p1, p2, p3)
    local self = Basic.new(p1, p2, t1, p3)

    setmetatable(self, CarKeys)
    self:DefaultDisableCamLock()

    return self
end

function CarKeys.GetLeftArmPosition(_)
    return nil
end

function CarKeys.InputBegan(self, ...)
    Basic.InputBegan(self, ...)
end

function CarKeys.InputEnded(_)
end

return CarKeys
