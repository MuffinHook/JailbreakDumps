local Basic = require(script.Parent.Basic)
local t1 = {}

t1.Motion = {
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(0, -0.4, -1.5),
            ItemRotation = Vector3.new(-0.1, 0, 0),
            NeckRotation = Vector3.new(),
            WaistRotation = Vector3.new()
        }
    },
    RightWristRotation = CFrame.new(),
    LeftWristRotation = CFrame.new()
}

local Crate = {}

Crate.__ClassName = "Crate"
Crate.__index = Crate
setmetatable(Crate, Basic)

function Crate.new(p1, p2, p3)
    local self = Basic.new(p1, p2, t1, p3)

    setmetatable(self, Crate)
    self.SpringNeckRotation:SetTarget(Vector3.new(-0.2, 0, 0))
    self.SpringWaistRotation:SetTarget(Vector3.new(0.2, 0, 0))
    self:DefaultDisableCamLock()

    return self
end

function Crate.InputBegan(self, ...)
    Basic.InputBegan(self, ...)
end

function Crate.InputEnded(_)
end

return Crate
