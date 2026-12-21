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

local MansionInvite = {}

MansionInvite.__ClassName = "MansionInvite"
MansionInvite.__index = MansionInvite
setmetatable(MansionInvite, Basic)

function MansionInvite.new(p1, p2, p3)
    local self = Basic.new(p1, p2, t1, p3)

    setmetatable(self, MansionInvite)
    self:DefaultDisableCamLock()

    return self
end

function MansionInvite.GetLeftArmPosition(_)
    return nil
end

function MansionInvite.InputBegan(self, ...)
    Basic.InputBegan(self, ...)
end

function MansionInvite.InputEnded(_)
end

return MansionInvite
