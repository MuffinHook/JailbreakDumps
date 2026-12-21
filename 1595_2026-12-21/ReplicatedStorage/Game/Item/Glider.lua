local Basic = require(script.Parent.Basic)
local t1 = {}

t1.Motion = {
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(1, 1, -1.5),
            ItemRotation = Vector3.new(),
            NeckRotation = Vector3.new(),
            WaistRotation = Vector3.new()
        }
    },
    RightWristRotation = CFrame.Angles(0, 1.5707963267948966, 0),
    LeftWristRotation = CFrame.new()
}

local Event
local Glider = {}

Glider.__ClassName = "Glider"
Glider.__index = Glider
setmetatable(Glider, Basic)

function Glider.Init(self)
    Event = self.Event
end

function Glider.new(p2, p3, p4)
    local self = Basic.new(p2, p3, t1, p4)

    setmetatable(self, Glider)

    return self
end

function Glider.GetLeftArmPosition(_)
    return nil
end

function Glider.ShootBegin(self, _)
    -- decoded: "xdhl9knp"
    Event:FireServer("x" .. "" .. ("y13wnk9lhdl"):sub(5, 10):reverse() .. "" .. "p")
end

function Glider.InputBegan(self, input, p9)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonR2 then
        self:ShootBegin(input)
    end

    Basic.InputBegan(self, input, p9)
end

function Glider.InputEnded(_)
end

return Glider
