local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local Maid = require(ReplicatedStorage.Std.Maid)
local ControllerImage = require(ReplicatedStorage.ControllerImage)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local String = require(ReplicatedStorage.Std.String)
local ActionButtonKeybindService = require(script.Parent.Parent.ActionButtonKeybindService)
local ActionButtonKeybindValidate = require(script.Parent.Parent.ActionButtonKeybindValidate)
local ActionButtonKeybindDefaults = require(script.Parent.Parent.ActionButtonKeybindDefaults)
local KeybindMenu = Roact.PureComponent:extend("KeybindMenu")

function KeybindMenu.init(self)
    self.maid = Maid.new()
    self.listenMaid = Maid.new()
    self.listLayoutRef = Roact.createRef()
    self.scrollingFrameRef = Roact.createRef()
    self:setState({
        updateCounter = 0,
        listeningName = nil
    })
    self.maid:GiveTask(ActionButtonKeybindService.onChanged:Connect(function()
        self:_forceUpdate()
    end))
    self.maid:GiveTask(ActionButtonKeybindService.onCancelListen:Connect(function()
        self:_cancelListen()
    end))
    self.maid:GiveTask(InputUtils.onInputTypeChanged:Connect(function()
        self:_cancelListen()
        self:_forceUpdate()
    end))
end

function KeybindMenu._forceUpdate(self)
    self:setState({
        updateCounter = self.state.updateCounter + 1
    })
end

function KeybindMenu._cancelListen(self)
    self.listenMaid:DoCleaning()
    ActionButtonKeybindService.setCapturingInput(false)

    if self.state.listeningName ~= nil then
        self:setState({
            listeningName = Roact.None,
            updateCounter = self.state.updateCounter + 1
        })
    end
end

function KeybindMenu._finishListenSuccess(self)
    self.listenMaid:DoCleaning()
    ActionButtonKeybindService.setCapturingInput(false)
    self:setState({
        listeningName = Roact.None,
        updateCounter = self.state.updateCounter + 1
    })
end

function KeybindMenu._syncCanvasSize(self)
    local value = self.listLayoutRef:getValue()
    local value2 = self.scrollingFrameRef:getValue()

    if value and value2 then
        value2.CanvasSize = UDim2.new(0, 0, 0, value.AbsoluteContentSize.Y + 12)
    end
end

function KeybindMenu.didMount(self)
    local value = self.listLayoutRef:getValue()

    if value then
        self.maid:GiveTask(value:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            self:_syncCanvasSize()
        end))
    end

    self:_syncCanvasSize()
end

function KeybindMenu.didUpdate(self)
    self:_syncCanvasSize()
end

function KeybindMenu._wantGamepad(self)
    return InputUtils.isGamepad()
end

function KeybindMenu._startListen(self, listeningName)
    self:_cancelListen()
    self:setState({
        listeningName = listeningName
    })
    ActionButtonKeybindService.setCapturingInput(true)

    local v1 = self:_wantGamepad()
    local v2 = v1 and Enum.UserInputType.Gamepad1 or Enum.UserInputType.Keyboard

    local function handleCapture(_, userInputState, inputObject)
        if userInputState ~= Enum.UserInputState.Begin then
            return Enum.ContextActionResult.Sink
        end

        local KeyCode = inputObject.KeyCode

        if v1 then
            if KeyCode == Enum.KeyCode.ButtonSelect then
                self:_cancelListen()

                return Enum.ContextActionResult.Sink
            end

            if not ActionButtonKeybindValidate.isAllowedKeyCodeName(KeyCode.Name)
                or not ActionButtonKeybindValidate.isGamepadKeyCodeName(KeyCode.Name) then
                return Enum.ContextActionResult.Sink
            end

            ActionButtonKeybindService.setKeybind(listeningName, KeyCode)
            self:_finishListenSuccess()
        elseif KeyCode ~= Enum.KeyCode.Escape then
            if KeyCode == Enum.KeyCode.Backspace then
                self:_cancelListen()

                return Enum.ContextActionResult.Sink
            end

            if not ActionButtonKeybindValidate.isAllowedKeyCodeName(KeyCode.Name)
                or ActionButtonKeybindValidate.isGamepadKeyCodeName(KeyCode.Name) then
                return Enum.ContextActionResult.Sink
            end

            ActionButtonKeybindService.setKeybind(listeningName, KeyCode)
            self:_finishListenSuccess()
        else
            self:_cancelListen()

            return Enum.ContextActionResult.Sink
        end

        return Enum.ContextActionResult.Sink
    end

    ContextActionService:BindActionAtPriority("JBKeybindCapture", handleCapture, false, 10000, v2)
    self.listenMaid:GiveTask(function()
        pcall(function()
            ContextActionService:UnbindAction("JBKeybindCapture")
        end)
        ActionButtonKeybindService.setCapturingInput(false)
    end)
end

function KeybindMenu._renderHeader(self, layoutOrder, aspectRatio)
    local color = self.props.color or Color3.new(1, 1, 1)

    return createElement("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        LayoutOrder = layoutOrder
    }, {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = aspectRatio
        }),
        Back = createElement("TextButton", {
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 0.4,
            Size = UDim2.new(0.22, 0, 0.85, 0),
            Position = UDim2.new(0, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0, 0.5),
            Text = "BACK",
            Font = Enum.Font.LuckiestGuy,
            TextScaled = true,
            TextColor3 = Color3.new(1, 1, 1),
            AutoButtonColor = true,
            [Roact.Event.Activated] = function()
                self:_cancelListen()
                ActionButtonKeybindService.requestCloseView()

                if self.props.onBack then
                    self.props.onBack()
                end
            end
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0.2, 0)
            }),
            UIPadding = createElement("UIPadding", {
                PaddingTop = UDim.new(0.2, 0)
            })
        }),
        Title = createElement("TextLabel", {
            BackgroundTransparency = 1,
            Text = "KEYBINDS",
            TextScaled = true,
            Size = UDim2.new(0.5, 0, 0.7, 0),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Font = Enum.Font.LuckiestGuy,
            TextColor3 = color
        }),
        Reset = createElement("TextButton", {
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 0.4,
            Size = UDim2.new(0.22, 0, 0.85, 0),
            Position = UDim2.new(1, 0, 0.5, 0),
            AnchorPoint = Vector2.new(1, 0.5),
            Text = "RESET",
            Font = Enum.Font.LuckiestGuy,
            TextScaled = true,
            TextColor3 = Color3.new(1, 1, 1),
            AutoButtonColor = true,
            [Roact.Event.Activated] = function()
                self:_cancelListen()
                ActionButtonKeybindService.clearAll()
            end
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0.2, 0)
            }),
            UIPadding = createElement("UIPadding", {
                PaddingTop = UDim.new(0.2, 0)
            })
        })
    })
end

function KeybindMenu._renderRow(self, button, layoutOrder, aspectRatio)
    local name = button.name
    local v3 = self:_wantGamepad()

    if v3 then
        if not ActionButtonKeybindDefaults.isGamepadAllowed(name) then
            return nil
        end
    elseif not ActionButtonKeybindDefaults.isKeyboardAllowed(name) then
        return nil
    end

    local v4, v8 = ActionButtonKeybindService.getEffectiveKeyCodeForInput(name, v3)
    local v5 = self.state.listeningName == name
    local backgroundTransparency = if v8 or v5 then 0.25 else 0.55
    local v6 = if v8 or v5 then 0 else 0.35
    local v7 = v8 and not v5
    local xScale = if v7 then 0.371 else 0.429
    local bindChildren = {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0.2, 0)
        })
    }

    if v5 then
        bindChildren.Label = createElement("TextLabel", {
            BackgroundTransparency = 1,
            Text = "...",
            TextScaled = true,
            TextTransparency = 0,
            Size = UDim2.new(0.9, 0, 0.7, 0),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Font = Enum.Font.LuckiestGuy,
            TextColor3 = Color3.new(1, 1, 1)
        })
    elseif v3 and v4 then
        bindChildren.Icon = ControllerImage:GetRoactImageLabel(v4, "Dark", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.new(0.7, 0, 0.7, 0),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            ImageTransparency = v6
        })
    else
        bindChildren.Label = createElement("TextLabel", {
            BackgroundTransparency = 1,
            TextScaled = true,
            Size = UDim2.new(0.9, 0, 0.7, 0),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Text = InputUtils.formatKeyCodeLabel(v4) or "—",
            Font = Enum.Font.LuckiestGuy,
            TextColor3 = Color3.new(1, 1, 1),
            TextTransparency = v6
        })
    end

    local children = {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = aspectRatio
        }),
        ListLayout = createElement("UIListLayout", {
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0.005, 0)
        }),
        Title = createElement("TextLabel", {
            BackgroundTransparency = 1,
            LineHeight = 0.7,
            TextScaled = true,
            LayoutOrder = 1,
            Size = UDim2.new(0.565, 0, 0.8, 0),
            Text = button.title or String.humanizeName(name),
            Font = Enum.Font.LuckiestGuy,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Color3.new(1, 1, 1),
            TextTransparency = v6
        }),
        Bind = createElement("TextButton", {
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = backgroundTransparency,
            Size = UDim2.new(xScale, 0, 0.9, 0),
            Text = "",
            AutoButtonColor = true,
            LayoutOrder = 2,
            [Roact.Event.Activated] = function()
                if v5 then
                    self:_cancelListen()
                else
                    self:_startListen(name)
                end
            end
        }, bindChildren)
    }

    if v7 then
        children.Clear = createElement("TextButton", {
            BackgroundColor3 = Color3.fromRGB(180, 40, 40),
            BackgroundTransparency = 0.15,
            Size = UDim2.new(0.05, 0, 0.9, 0),
            Text = "X",
            Font = Enum.Font.LuckiestGuy,
            TextScaled = true,
            TextColor3 = Color3.new(1, 1, 1),
            AutoButtonColor = true,
            LayoutOrder = 3,
            [Roact.Event.Activated] = function()
                self:_cancelListen()
                ActionButtonKeybindService.clearKeybindForInput(name, v3)
            end
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0.2, 0)
            }),
            UIPadding = createElement("UIPadding", {
                PaddingTop = UDim.new(0.15, 0),
                PaddingBottom = UDim.new(-0.12, 0)
            })
        })
    end

    return createElement("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        LayoutOrder = layoutOrder
    }, children)
end

function KeybindMenu.render(self)
    local t1 = {}
    local layoutOrder = 0 + 1

    t1.Header = self:_renderHeader(layoutOrder, 20)

    for _, button in ipairs(ActionButtonKeybindDefaults.buttons) do
        layoutOrder += 1

        local v9 = self:_renderRow(button, layoutOrder, 30)

        if v9 then
            t1["Keybind_" .. button.name] = v9
        end
    end

    return createElement(
        "ScrollingFrame",
        {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = self.props.size or UDim2.new(1, 0, 1, 0),
            Position = self.props.position,
            AnchorPoint = self.props.anchorPoint,
            Selectable = false,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            ScrollBarThickness = 6,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            [Roact.Ref] = self.scrollingFrameRef
        },
        Dictionary.merge({
            Padding = createElement("UIPadding", {
                PaddingLeft = UDim.new(0, 4),
                PaddingRight = UDim.new(0, 4),
                PaddingTop = UDim.new(0, 4),
                PaddingBottom = UDim.new(0, 4)
            }),
            ListLayout = createElement("UIListLayout", {
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment = Enum.VerticalAlignment.Top,
                SortOrder = Enum.SortOrder.LayoutOrder,
                FillDirection = Enum.FillDirection.Vertical,
                Padding = UDim.new(0.02, 0),
                [Roact.Ref] = self.listLayoutRef
            })
        }, t1)
    )
end

function KeybindMenu.willUnmount(self)
    self:_cancelListen()
    self.maid:DoCleaning()
    self.listenMaid:DoCleaning()
end

return KeybindMenu
