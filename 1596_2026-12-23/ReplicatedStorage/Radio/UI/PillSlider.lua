local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Roact = require(ReplicatedStorage.Roact)
local Maid = require(ReplicatedStorage.Std.Maid)
local RadioTheme = require(ReplicatedStorage.Radio.UI.RadioTheme)
local createElement = Roact.createElement

local function isPress(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

local contextActionPriority = Enum.ContextActionPriority.High.Value + 10

local function gamepadDirection()
    local X = 0

    if UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.DPadLeft) then
        X -= 1
    end

    if UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.DPadRight) then
        X += 1
    end

    if X == 0 then
        for _, v1 in UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1) do
            if v1.KeyCode == Enum.KeyCode.Thumbstick1 and math.abs(v1.Position.X) > 0.3 then
                X = v1.Position.X
            end
        end
    end

    return X
end

local PillSlider = Roact.PureComponent:extend("PillSlider")

PillSlider.defaultProps = {
    width = 154,
    height = 46,
    strokeThickness = 5,
    fillInset = 7
}

function PillSlider.init(self)
    self.maid = Maid.new()
    self.dragMaid = Maid.new()
    self.maid:GiveTask(self.dragMaid)
    self.trackRef = Roact.createRef()
    self.buttonRef = Roact.createRef()
    self.adjustMaid = Maid.new()
    self.maid:GiveTask(self.adjustMaid)
    self.adjustAction = "RadioSliderAdjust_" .. HttpService:GenerateGUID(false)
    self:setState({
        adjusting = false
    })
end

function PillSlider._currentValue(self)
    local value = self.props.value

    if type(value) == "number" then
        return value
    end

    return value:getValue()
end

function PillSlider._stopAdjusting(self)
    self.adjustMaid:DoCleaning()
end

function PillSlider._startAdjusting(self)
    local value = self.buttonRef:getValue()

    if not value or not RunService:IsRunning() then
        return
    end

    self.adjustMaid:DoCleaning()

    local NextSelectionLeft = value.NextSelectionLeft
    local NextSelectionRight = value.NextSelectionRight

    value.NextSelectionLeft = value
    value.NextSelectionRight = value
    self.adjustMaid:GiveTask(function()
        if value.Parent then
            value.NextSelectionLeft = NextSelectionLeft
            value.NextSelectionRight = NextSelectionRight
        end
    end)
    self.adjustMaid:GiveTask(RunService.Heartbeat:Connect(function(dt)
        local v2 = gamepadDirection()

        if v2 ~= 0 and self.props.onChanged then
            self.props.onChanged((math.clamp(self:_currentValue() + v2 * 0.6 * dt, 0, 1)))
        end
    end))
    ContextActionService:BindActionAtPriority(self.adjustAction, function(_, userInputState)
        if userInputState == Enum.UserInputState.Begin then
            self:_stopAdjusting()
        end

        return Enum.ContextActionResult.Sink
    end, false, contextActionPriority, Enum.KeyCode.ButtonB)
    self.adjustMaid:GiveTask(function()
        ContextActionService:UnbindAction(self.adjustAction)
    end)
    self.adjustMaid:GiveTask(GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
        if GuiService.SelectedObject ~= value then
            self:_stopAdjusting()
        end
    end))
    self:setState({
        adjusting = true
    })
    self.adjustMaid:GiveTask(function()
        if not self.unmounting then
            self:setState({
                adjusting = false
            })
        end
    end)
end

function PillSlider._setFromX(self, p7)
    local value = self.trackRef:getValue()

    if not value or value.AbsoluteSize.X <= 0 then
        return
    end

    local v3 = math.clamp((p7 - value.AbsolutePosition.X) / value.AbsoluteSize.X, 0, 1)

    if self.props.onChanged then
        self.props.onChanged(v3)
    end
end

function PillSlider._startDrag(self, input)
    self.dragMaid:DoCleaning()
    self:_setFromX(input.Position.X)
    self.dragMaid:GiveTask(UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            self:_setFromX(input.Position.X)
        end
    end))
    self.dragMaid:GiveTask(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            self.dragMaid:DoCleaning()
        end
    end))
    self.dragging = true
    self.dragMaid:GiveTask(function()
        self.dragging = false
    end)
end

function PillSlider.willUnmount(self)
    self.unmounting = true
    self.maid:DoCleaning()
end

function PillSlider.render(self)
    local props = self.props
    local fillInset = props.fillInset
    local value = props.value
    local size = if type(value) == "number" then UDim2.fromScale(value, 1) else value:map(function(p11)
        return UDim2.fromScale(math.clamp(p11, 0, 1), 1)
    end)

    return createElement("TextButton", {
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
        BackgroundColor3 = if self.state.adjusting then RadioTheme.WHITE else RadioTheme.BLUE,
        Position = props.position,
        Size = UDim2.fromOffset(props.width, props.height),
        LayoutOrder = props.layoutOrder,
        Selectable = true,
        [Roact.Ref] = self.buttonRef,
        [Roact.Event.Activated] = function(p12)
            if GuiService.SelectedObject ~= p12 then
                return
            end

            if self.state.adjusting then
                self:_stopAdjusting()
            else
                self:_startAdjusting()
            end
        end,
        [Roact.Event.InputBegan] = function(_, input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                self:_startDrag(input)
            end
        end,
        [Roact.Event.InputChanged] = function(_, input)
            if self.dragging
                and (input.UserInputType == Enum.UserInputType.MouseMovement
                    or input.UserInputType == Enum.UserInputType.Touch) then
                self:_setFromX(input.Position.X)
            end
        end,
        [Roact.Event.InputEnded] = function(_, input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                self.dragMaid:DoCleaning()
            end
        end
    }, {
        Corner = createElement("UICorner", {
            CornerRadius = RadioTheme.PANEL_CORNER
        }),
        Inner = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundColor3 = RadioTheme.BLACK,
            Position = UDim2.fromOffset(props.strokeThickness, props.strokeThickness),
            Size = UDim2.new(1, -props.strokeThickness * 2, 1, -props.strokeThickness * 2)
        }, {
            Corner = createElement("UICorner", {
                CornerRadius = UDim.new(0, 3)
            })
        }),
        Track = createElement("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(fillInset, fillInset),
            Size = UDim2.new(1, -fillInset * 2, 1, -fillInset * 2),
            ZIndex = 2,
            [Roact.Ref] = self.trackRef
        }, {
            Fill = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundColor3 = RadioTheme.BLUE_FILL,
                Size = size
            }, {
                Corner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 2)
                })
            })
        }),
        Icon = props.icon and createElement("Frame", {
            BackgroundTransparency = 1,
            ZIndex = 3,
            Position = UDim2.fromOffset(fillInset, fillInset),
            Size = UDim2.new(1, -fillInset * 2, 1, -fillInset * 2)
        }, {
            Icon = props.icon
        })
    })
end

return PillSlider
