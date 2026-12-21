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

local Key = {}

Key.__ClassName = "Key"
Key.__index = Key
setmetatable(Key, Basic)

function Key.new(p1, p2, p3)
    local self = Basic.new(p1, p2, t1, p3)

    setmetatable(self, Key)
    self:DefaultDisableCamLock()

    return self
end

function Key.GetLeftArmPosition(_)
    return nil
end

function Key.InputBegan(self, ...)
    Basic.InputBegan(self, ...)
end

function Key.InputEnded(_)
end

return Key
