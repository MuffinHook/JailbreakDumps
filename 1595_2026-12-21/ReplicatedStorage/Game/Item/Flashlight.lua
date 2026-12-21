local Basic = require(script.Parent.Basic)
local t1 = {}

t1.Motion = {
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(0.7, -0.5, 0),
            ItemRotation = Vector3.new(),
            NeckRotation = Vector3.new(),
            WaistRotation = Vector3.new()
        }
    },
    RightWristRotation = CFrame.new(),
    LeftWristRotation = CFrame.new()
}

local Flashlight = {}

Flashlight.__ClassName = "Flashlight"
Flashlight.__index = Flashlight
setmetatable(Flashlight, Basic)

function Flashlight.new(p1, p2, p3)
    local self = Basic.new(p1, p2, t1, p3)

    setmetatable(self, Flashlight)
    self.Enabled = false
    self.SpringItemOffset:SetTarget(Vector3.new(1, 0.6, -1.5))

    return self
end

function Flashlight.GetLeftArmPosition(_)
    return nil
end

function Flashlight.Toggle(self)
    self.Enabled = not self.Enabled

    local Model = self.Model

    Model.Model.Light.Material = self.Enabled and Enum.Material.Neon or Enum.Material.Plastic

    for _, descendant in Model.Model:GetDescendants() do
        if descendant:IsA("SpotLight") then
            descendant.Enabled = self.Enabled
        end
    end
end

function Flashlight.InputBegan(self, input, p7)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonR2 then
        self:Toggle()

        if self.Local then
            self:BroadcastInputBegan(input)
        end
    end

    Basic.InputBegan(self, input, p7)
end

function Flashlight.InputEnded(_)
end

return Flashlight
