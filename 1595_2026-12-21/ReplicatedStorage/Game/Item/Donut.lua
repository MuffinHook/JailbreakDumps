local Basic = require(script.Parent.Basic)
local t1 = {}

t1.Motion = {
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(0, 0.8, -1.5),
            ItemRotation = Vector3.new(),
            NeckRotation = Vector3.new(),
            WaistRotation = Vector3.new()
        }
    },
    Eat = {
        Springs = {
            ItemOffset = Vector3.new(0, 1.2, -1.3),
            ItemRotation = Vector3.new(0.9424778, 0, 0),
            NeckRotation = Vector3.new(),
            WaistRotation = Vector3.new()
        }
    },
    RightWristRotation = CFrame.new(),
    LeftWristRotation = CFrame.new()
}

local Event
local Donut = {}

Donut.__ClassName = "Donut"
Donut.__index = Donut
setmetatable(Donut, Basic)

function Donut.Init(self)
    Event = self.Event
end

function Donut.new(p2, p3, p4)
    local self = Basic.new(p2, p3, t1, p4)

    setmetatable(self, Donut)
    self:DefaultDisableCamLock()

    return self
end

function Donut.InputBegan(self, input, p6)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonR2 then
        self.SpringItemRotation:SetTarget(self.Config.Motion.Eat.Springs.ItemRotation)
        delay(0.3, function()
            self.SpringItemRotation:SetTarget(self.Config.Motion.Hip.Springs.ItemRotation)

            if self.Local then
                local now = tick()
                local LastConsumed = self.LastConsumed or 0

                self.LastConsumed = now

                if now - LastConsumed < 5 then
                    return false
                end

                -- decoded: "xd6q2b61"
                Event:FireServer("x" .. "" .. ("cib2q6dvk"):sub(3, 7):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("w6m6"):sub(2, 2):reverse():reverse():reverse():reverse():reverse() .. "" .. "1")
            end
        end)

        if self.Local then
            self:BroadcastInputBegan(input)
        end
    end

    Basic.InputBegan(self, input, p6)
end

function Donut.InputEnded(_)
end

return Donut
