local ContextActionService = game:GetService("ContextActionService")
local GamepadService = game:GetService("GamepadService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local EzUi = script:FindFirstAncestor("EzUi")
local Roact = require(EzUi.Parent.Roact)
local createElement = Roact.createElement
local Maid = require(EzUi.Parent.Std.Maid)
local RunService = game:GetService("RunService")
local Slider = Roact.PureComponent:extend("Slider")

Slider.defaultProps = {
    min = 0,
    max = 1,
    step = 0,
    backgroundColor = Color3.new(1, 0, 0),
    handleColor = Color3.new(1, 1, 1)
}

function Slider.init(self)
    self.sliderRef = Roact.createRef()
    self.handleRef = Roact.createRef()
    self.maid = Maid.new()
    self:setState({
        sliderAbsoluteSize = Vector2.new(1, 1)
    })
end

function Slider.render(self)
    local v1 = self.state.sliderAbsoluteSize.Y / self.state.sliderAbsoluteSize.X

    return createElement("Frame", {
        BackgroundColor3 = self.props.backgroundColor,
        BorderSizePixel = 0,
        Position = self.props.position,
        Size = self.props.size,
        LayoutOrder = self.props.layoutOrder,
        [Roact.Ref] = self.sliderRef,
        [Roact.Change.AbsoluteSize] = function(gui)
            self:setState({
                sliderAbsoluteSize = gui.AbsoluteSize
            })
        end
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(1, 0)
        }),
        Handle = createElement("TextButton", {
            BackgroundTransparency = 0,
            BackgroundColor3 = self.props.handleColor,
            BorderSizePixel = 0,
            Size = UDim2.new(0, 3 * self.state.sliderAbsoluteSize.Y * 0.8, 0, self.state.sliderAbsoluteSize.Y * 0.8),
            Position = self.props.value:map(function(p4)
                local v2 = self.props.max - self.props.min
                local v3 = (p4 - self.props.min) / v2
                local v4 = 1.3000000000000003 * v1

                return UDim2.new(v3 * (1 - 2 * v4) + v4, 0, 0.5, 0)
            end),
            Font = Enum.Font.SourceSansBold,
            Text = self.props.text,
            TextScaled = true,
            TextColor3 = Color3.new(0.1, 0.1, 0.1),
            AnchorPoint = Vector2.new(0.5, 0.5),
            [Roact.Event.InputBegan] = function(_, mouseMovementInput)
                if (mouseMovementInput.UserInputType == Enum.UserInputType.MouseButton1
                    or mouseMovementInput.UserInputType == Enum.UserInputType.Touch) and mouseMovementInput.UserInputState == Enum.UserInputState.Begin then
                    self.maid.waitForEnd = mouseMovementInput:GetPropertyChangedSignal("UserInputState"):Connect(function()
                        if mouseMovementInput.UserInputState == Enum.UserInputState.End then
                            self.maid.waitForEnd = nil
                            self.maid.dragHeartbeat = nil
                        end
                    end)

                    local value = self.sliderRef:getValue()

                    self.maid.dragHeartbeat = RunService.Heartbeat:Connect(function()
                        if self._mouseMovementInput then
                            local AbsoluteSize = value.AbsoluteSize
                            local v5 = 1.3000000000000003 * v1
                            local v6 = (self._mouseMovementInput.Position.X - value.AbsolutePosition.X - AbsoluteSize.X * v5) / (AbsoluteSize.X * (1 - 2 * v5))

                            self:_setValue(v6)
                        end
                    end)
                end

                if mouseMovementInput.UserInputType == Enum.UserInputType.MouseMovement
                    or mouseMovementInput.UserInputType == Enum.UserInputType.Touch then
                    self._mouseMovementInput = mouseMovementInput
                end

                if mouseMovementInput.UserInputType == Enum.UserInputType.Gamepad1
                    and mouseMovementInput.KeyCode == Enum.KeyCode.ButtonA then
                    local SelectedObject = GuiService.SelectedObject

                    self.isGamepadDragging = true
                    GuiService.SelectedObject = nil
                    self.maid.waitForEnd = mouseMovementInput:GetPropertyChangedSignal("UserInputState"):Connect(function()
                        if mouseMovementInput.UserInputState == Enum.UserInputState.End then
                            self.maid.waitForEnd = nil
                            GuiService.SelectedObject = SelectedObject
                            self.isGamepadDragging = false
                        end
                    end)
                end
            end,
            [Roact.Event.SelectionGained] = function()
                if GamepadService.GamepadCursorEnabled then
                    return
                end

                if not self.isGamepadDragging then
                    self:_hookSelection(true)
                    ContextActionService:BindActionAtPriority("sinkThumb1", function()
                        return Enum.ContextActionResult.Sink
                    end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.Thumbstick1)
                    ContextActionService:BindActionAtPriority("sinkThumb2", function()
                        return Enum.ContextActionResult.Sink
                    end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.Thumbstick2)
                end
            end,
            [Roact.Event.SelectionLost] = function()
                if GamepadService.GamepadCursorEnabled then
                    return
                end

                if not self.isGamepadDragging then
                    ContextActionService:UnbindAction("sinkThumb1")
                    ContextActionService:UnbindAction("sinkThumb2")
                    self:_hookSelection(false)
                end
            end,
            [Roact.Ref] = self.handleRef
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(1, 0)
            })
        })
    })
end

function Slider._setValue(self, p7)
    p7 = math.clamp(p7, 0, 1)

    local step = self.props.step
    local v7 = self.props.max - self.props.min

    if step > 0 then
        local v9 = v7 / step

        p7 = math.floor(p7 * v9 + 0.5) / v9
    end

    local v8 = p7 * v7 + self.props.min

    if self.props.value:getValue() ~= v8 then
        self.props.updateValue(v8)
    end
end

function Slider._hookSelection(self, p9)
    if p9 then
        local input

        self.maid.selectionDragListen = UserInputService.InputChanged:Connect(function(input2)
            if GamepadService.GamepadCursorEnabled then
                return
            end

            if input2.UserInputType == Enum.UserInputType.Gamepad1 and input2.KeyCode == Enum.KeyCode.Thumbstick2 then
                input = input2
            end
        end)
        self.maid.dragHeartbeat = RunService.Heartbeat:Connect(function(dt)
            if input then
                local X = input.Position.X

                if math.abs(X) > 0.1 then
                    local v10 = self.props.max - self.props.min
                    local v11 = (self.props.value:getValue() - self.props.min) / v10 + X * dt

                    self:_setValue(v11)
                end
            end
        end)
    else
        self.maid.selectionDragListen = nil
        self.maid.dragHeartbeat = nil
    end
end

function Slider.willUnmount(self)
    self.maid:DoCleaning()
end

return Slider
