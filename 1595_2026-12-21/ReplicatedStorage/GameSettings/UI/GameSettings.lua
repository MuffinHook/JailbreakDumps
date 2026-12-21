local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local Checkbox = require(ReplicatedStorage.EzUi.Checkbox)
local Slider = require(ReplicatedStorage.EzUi.Slider)
local Maid = require(ReplicatedStorage.Std.Maid)
local GameSettingsService = require(script.Parent.Parent.GameSettingsService)
local gameSettingType = require(script.Parent.Parent.gameSettingType)
local ActionButtonKeybindService = require(script.Parent.Parent.ActionButtonKeybindService)
local KeybindMenu = require(script.Parent.KeybindMenu)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local GameSettings = Roact.PureComponent:extend("GameSettings")

function GameSettings.init(self)
    self.maid = Maid.new()
    self.layoutMaid = Maid.new()
    self.listLayoutRef = Roact.createRef()
    self.scrollingFrameRef = Roact.createRef()
    self.maid:GiveTask(self.layoutMaid)
    self:setState({
        updateCounter = 0,
        view = "settings"
    })
    self.maid:GiveTask(GameSettingsService.onUpdate:Connect(function()
        self:_forceUpdate()
    end))
    self.maid:GiveTask(ActionButtonKeybindService.onViewRequest:Connect(function(p2)
        if not p2 then
            ActionButtonKeybindService.cancelListen()
        end

        self:setState({
            view = if p2 then "keybinds" else "settings"
        })
    end))
    self.maid:GiveTask(InputUtils.onInputTypeChanged:Connect(function()
        if InputUtils.isTouch() and self.state.view == "keybinds" then
            ActionButtonKeybindService.cancelListen()
            self:setState({
                view = "settings"
            })
        end
    end))
end

function GameSettings._forceUpdate(self)
    self:setState({
        updateCounter = self.state.updateCounter + 1
    })
end

function GameSettings._syncCanvasSize(self)
    local value = self.listLayoutRef:getValue()
    local value2 = self.scrollingFrameRef:getValue()

    if value and value2 then
        value2.CanvasSize = UDim2.new(0, 0, 0, value.AbsoluteContentSize.Y + 12)
    end
end

function GameSettings._connectCanvasSync(self)
    local value = self.listLayoutRef:getValue()

    if value ~= self._boundListLayout then
        self.layoutMaid:DoCleaning()
        self._boundListLayout = value

        if value then
            self.layoutMaid:GiveTask(value:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                self:_syncCanvasSize()
            end))
        end
    end

    self:_syncCanvasSize()
end

function GameSettings.didMount(self)
    self:_connectCanvasSync()
end

function GameSettings.didUpdate(self, prevProps)
    self:_connectCanvasSync()

    if prevProps.active ~= false and self.props.active == false then
        ActionButtonKeybindService.cancelListen()

        if self.state.view == "keybinds" then
            self:setState({
                view = "settings"
            })
        end
    end
end

function GameSettings._renderSetting(self, value, layoutOrder, aspectRatio)
    if value.type == gameSettingType.Checkbox then
        return createElement("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            LayoutOrder = layoutOrder
        }, {
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = aspectRatio
            }),
            ListLayout = createElement("UIListLayout", {
                HorizontalAlignment = Enum.HorizontalAlignment.Left,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                FillDirection = Enum.FillDirection.Horizontal,
                Padding = UDim.new(0.02, 0)
            }),
            Value = createElement(Checkbox, {
                layoutOrder = 1,
                size = UDim2.new(1, 0, 1, 0),
                value = value._value,
                onChecked = function(value2)
                    value._value = value2
                    self:_forceUpdate()
                    value.onChanged:Fire(value2)
                end,
                checkColor = self.props.color
            }),
            Title = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 0.7,
                TextScaled = true,
                LayoutOrder = 2,
                Size = UDim2.new(0.85, 0, 0.8, 0),
                Position = UDim2.new(0, 0, 0, 0),
                Text = value.title or value.name,
                Font = Enum.Font.LuckiestGuy,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = Color3.new(1, 1, 1)
            })
        })
    end

    if value.type == gameSettingType.Slider then
        return createElement("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            LayoutOrder = layoutOrder
        }, {
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = aspectRatio
            }),
            ListLayout = createElement("UIListLayout", {
                HorizontalAlignment = Enum.HorizontalAlignment.Left,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                FillDirection = Enum.FillDirection.Horizontal,
                Padding = UDim.new(0.02, 0)
            }),
            Value = createElement(Slider, {
                layoutOrder = 1,
                backgroundColor = Color3.new(0, 0, 0),
                handleColor = Color3.new(1, 1, 1),
                size = UDim2.new(0.48, 0, 1, 0),
                min = value.min,
                max = value.max,
                step = value.step,
                value = value._value,
                updateValue = function(p9)
                    value._updateValue(p9)
                    value.onChanged:Fire(p9)
                end,
                text = value._value:map(value.textMap)
            }),
            Title = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 0.7,
                TextScaled = true,
                LayoutOrder = 2,
                Size = UDim2.new(0.5, 0, 0.8, 0),
                Position = UDim2.new(0, 0, 0, 0),
                Text = value.title or value.name,
                Font = Enum.Font.LuckiestGuy,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = Color3.new(1, 1, 1)
            })
        })
    end

    if value.type == gameSettingType.Button then
        return createElement("TextButton", {
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 0.4,
            Size = UDim2.new(1, 0, 1, 0),
            LayoutOrder = layoutOrder,
            Text = "",
            AutoButtonColor = true,
            [Roact.Event.Activated] = function()
                if value.onClick then
                    value.onClick()
                end
            end
        }, {
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = aspectRatio
            }),
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0.2, 0)
            }),
            Title = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 0.7,
                TextScaled = true,
                Size = UDim2.new(0.94, 0, 0.7, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Text = value.title or value.name,
                Font = Enum.Font.LuckiestGuy,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextColor3 = Color3.new(1, 1, 1)
            })
        })
    end
end

function GameSettings._renderCategoryHeader(self, value, layoutOrder, aspectRatio)
    local color = self.props.color or Color3.new(1, 1, 1)

    return createElement("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        LayoutOrder = layoutOrder
    }, {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = aspectRatio
        }),
        Title = createElement("TextLabel", {
            BackgroundTransparency = 1,
            LineHeight = 0.7,
            TextScaled = true,
            Size = UDim2.new(1, 0, 0.65, 0),
            Position = UDim2.new(0, 0, 0.05, 0),
            Text = string.upper(value.title),
            Font = Enum.Font.LuckiestGuy,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = color
        }),
        Underline = createElement("Frame", {
            BackgroundTransparency = 0.4,
            BorderSizePixel = 0,
            BackgroundColor3 = color,
            Size = UDim2.new(1, 0, 0, 2),
            Position = UDim2.new(0, 0, 1, 0),
            AnchorPoint = Vector2.new(0, 1)
        })
    })
end

function GameSettings.render(self)
    if self.state.view == "keybinds" then
        return createElement(KeybindMenu, {
            size = self.props.size,
            position = self.props.position,
            anchorPoint = self.props.anchorPoint,
            color = self.props.color,
            onBack = function()
                self:setState({
                    view = "settings"
                })
            end
        })
    end

    local t1 = {}

    for _, value in ipairs(GameSettingsService.getAll()) do
        if value.visible ~= false then
            local category = value.category
            local t3 = t1[category]

            if not t3 then
                t3 = {}
                t1[category] = t3
            end

            table.insert(t3, value)
        end
    end

    local keys = {}

    for key in pairs(t1) do
        table.insert(keys, key)
    end

    table.sort(keys, function(a, b)
        return a.order < b.order
    end)

    local t2 = {}
    local n1 = 0

    for _, value in ipairs(keys) do
        n1 += 1
        t2["Category_" .. value.id] = self:_renderCategoryHeader(value, n1, 24)

        local v1 = t1[value]

        table.sort(v1, function(a, b)
            return a.order < b.order
        end)

        for _, value in ipairs(v1) do
            n1 += 1
            t2[value.name] = self:_renderSetting(value, n1, 30)
        end
    end

    return createElement(
        "ScrollingFrame",
        {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = self.props.size,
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
        }, t2)
    )
end

function GameSettings.willUnmount(self)
    ActionButtonKeybindService.cancelListen()
    self.maid:DoCleaning()
end

return GameSettings
