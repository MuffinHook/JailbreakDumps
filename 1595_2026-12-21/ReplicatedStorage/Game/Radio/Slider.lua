local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Spring = require(ReplicatedStorage.Std.Spring)
local Signal = require(ReplicatedStorage.Std.Signal)
local Slider = {}

Slider.__index = Slider

function Slider.new(gui)
    assert(gui)

    local self = {}

    setmetatable(self, Slider)
    self.Gui = gui
    self.Maid = Maid.new()
    self.Value = 0
    self.SpringSlider = Spring.new(self.Value, 0, 0.8, 50)
    self.OnValueChanged = Signal.new()
    self:Setup()
    self:UpdatePosition(self.Value)

    return self
end

function Slider.Setup(self)
    local ContainerKnob = self.Gui.ContainerKnob

    local function StartDragger(input)
        self.Maid.DragHeartbeat = RunService.Heartbeat:Connect(function()
            local Value = self.Value

            self.Value = self:GetMouseValue()

            if Value ~= self.Value then
                self.OnValueChanged:Fire(self.Value)

                if self.Maid.PositionHeartbeat == nil then
                    self:StartUpdateThread()
                end
            end
        end)

        if not input then
            self.Maid.DragEnd = UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch then
                    self.Maid.DragHeartbeat = nil
                    self.Maid.DragEnd = nil
                end
            end)
        else
            self.Maid.DragEnd = input:GetPropertyChangedSignal("UserInputState"):Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    self.Maid.DragHeartbeat = nil
                    self.Maid.DragEnd = nil
                end
            end)
        end
    end

    self.Maid:GiveTask(ContainerKnob.Knob.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then
            return
        end

        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            self.Value = self:GetMouseValue()
            self.OnValueChanged:Fire(self.Value)

            if self.Maid.PositionHeartbeat == nil then
                self:StartUpdateThread()
            end

            StartDragger(input)
        end
    end))
end

function Slider.GetMouseValue(self)
    local ContainerKnob = self.Gui.ContainerKnob
    local v1 = math.floor(((UserInputService:GetMouseLocation() - ContainerKnob.AbsolutePosition - GuiService:GetGuiInset()) / ContainerKnob.AbsoluteSize).X * 24 + 0.5) / 24

    return (math.clamp(v1, 0, 1))
end

function Slider.SetValue(self, value)
    self.Value = value
    self.SpringSlider.p = value
    self.SpringSlider:SetTarget(value)
    self:UpdatePosition(value)
    self.OnValueChanged:Fire(value)
end

function Slider.StartUpdateThread(self)
    assert(self.Maid.PositionHeartbeat == nil)
    self.Maid.PositionHeartbeat = RunService.Heartbeat:Connect(function()
        local xScale, v2 = self.SpringSlider:SetTarget(self.Value)

        self:UpdatePosition(xScale)

        if math.abs(self.Value - xScale) < 0.001 and math.abs(v2) < 0.001 then
            self.Maid.PositionHeartbeat = nil
        end
    end)
end

function Slider.UpdatePosition(self, xScale)
    self.Gui.ContainerKnob.Knob.Position = UDim2.new(xScale, 0, 0.5, 0)
end

function Slider.Destroy(self)
    self.Gui = nil
    self.Maid:Destroy()
    self.Maid = nil
end

return Slider
