require(script.Parent.Parent.Types)

return function(Iris, widgets)
    local v1 = false
    local v2
    local t1 = {}

    local function EmptyMenuStack(p1: number?)
        for i = #t1, p1 and p1 + 1 or 1, -1 do
            local v3 = t1[i]

            v3.state.isOpened:set(false)
            v3.Instance.BackgroundColor3 = Iris._config.HeaderColor
            v3.Instance.BackgroundTransparency = 1
            table.remove(t1, i)
        end

        if #t1 == 0 then
            v1 = false
            v2 = nil
        end
    end

    local function UpdateChildContainerTransform(thisWidget)
        local isMenu = thisWidget.parentWidget.type == "Menu"
        local Instance = thisWidget.Instance
        local ChildContainer = thisWidget.ChildContainer

        ChildContainer.Size = UDim2.fromOffset(Instance.AbsoluteSize.X, 0)

        if ChildContainer.Parent == nil then
            return
        end

        local v4 = Instance.AbsolutePosition - widgets.GuiOffset
        local AbsoluteSize = Instance.AbsoluteSize
        local AbsoluteSize2 = ChildContainer.AbsoluteSize
        local PopupBorderSize = Iris._config.PopupBorderSize
        local AbsoluteSize3 = ChildContainer.Parent.AbsoluteSize
        local X = v4.X
        local zero = Vector2.zero

        if isMenu then
            if v4.X + AbsoluteSize2.X > AbsoluteSize3.X then
                zero = Vector2.xAxis
            else
                X = v4.X + AbsoluteSize.X
            end
        end

        local v5 = v4.Y + AbsoluteSize2.Y
        local yOffset

        if AbsoluteSize3.Y < v5 then
            yOffset = v4.Y - PopupBorderSize + (isMenu and AbsoluteSize.Y or 0)
            zero += Vector2.yAxis
        else
            yOffset = v4.Y + PopupBorderSize + (if isMenu then 0 else AbsoluteSize.Y)
        end

        ChildContainer.Position = UDim2.fromOffset(X, yOffset)
        ChildContainer.AnchorPoint = zero
    end

    widgets.registerEvent("InputBegan", function(input)
        if not Iris._started
            or input.UserInputType ~= Enum.UserInputType.MouseButton1
                and input.UserInputType ~= Enum.UserInputType.MouseButton2
            or v1 == false
            or v2 == nil then
            return
        end

        local v6 = false
        local mouseLocation = widgets.getMouseLocation()

        for _, value in t1 do
            local _ = { value.ChildContainer, value.Instance }

            for _, v7 in {} do
                local v8 = v7.AbsolutePosition - widgets.GuiOffset
                local v9 = v8 + v7.AbsoluteSize

                if widgets.isPosInsideRect(mouseLocation, v8, v9) then
                    v6 = true
                    break
                end
            end

            if v6 then
                break
            end
        end

        if not v6 then
            EmptyMenuStack()
        end
    end)
    Iris.WidgetConstructor("MenuBar", {
        hasState = false,
        hasChildren = true,
        Args = {},
        Events = {},
        Generate = function(_)
            local Frame = Instance.new("Frame")

            Frame.Name = "Iris_MenuBar"
            Frame.AutomaticSize = Enum.AutomaticSize.Y
            Frame.Size = UDim2.fromScale(1, 0)
            Frame.BackgroundColor3 = Iris._config.MenubarBgColor
            Frame.BackgroundTransparency = Iris._config.MenubarBgTransparency
            Frame.BorderSizePixel = 0
            Frame.ClipsDescendants = true
            widgets.UIPadding(Frame, Vector2.new(Iris._config.WindowPadding.X, 1))
            widgets.UIListLayout(Frame, Enum.FillDirection.Horizontal, UDim.new()).VerticalAlignment = Enum.VerticalAlignment.Center
            widgets.applyFrameStyle(Frame, true, true)

            return Frame
        end,
        Update = function(_)
        end,
        ChildAdded = function(thisWidget, _)
            return thisWidget.Instance
        end,
        Discard = function(thisWidget)
            thisWidget.Instance:Destroy()
        end
    })
    Iris.WidgetConstructor("Menu", {
        hasState = true,
        hasChildren = true,
        Args = {
            Text = 1
        },
        Events = {
            clicked = widgets.EVENTS.click(function(thisWidget)
                return thisWidget.Instance
            end),
            hovered = widgets.EVENTS.hover(function(thisWidget)
                return thisWidget.Instance
            end),
            opened = {
                Init = function(_)
                end,
                Get = function(thisWidget)
                    return thisWidget.lastOpenedTick == Iris._cycleTick
                end
            },
            closed = {
                Init = function(_)
                end,
                Get = function(thisWidget)
                    return thisWidget.lastClosedTick == Iris._cycleTick
                end
            }
        },
        Generate = function(thisWidget)
            thisWidget.ButtonColors = {
                Transparency = 1,
                Color = Iris._config.HeaderColor,
                HoveredColor = Iris._config.HeaderHoveredColor,
                HoveredTransparency = Iris._config.HeaderHoveredTransparency,
                ActiveColor = Iris._config.HeaderHoveredColor,
                ActiveTransparency = Iris._config.HeaderHoveredTransparency
            }

            local v10 = thisWidget.parentWidget.type
            local TextButton

            if v10 == "Menu" then
                TextButton = Instance.new("TextButton")
                TextButton.Name = "Menu"
                TextButton.AutomaticSize = Enum.AutomaticSize.Y
                TextButton.Size = UDim2.fromScale(1, 0)
                TextButton.BackgroundColor3 = Iris._config.HeaderColor
                TextButton.BackgroundTransparency = 1
                TextButton.BorderSizePixel = 0
                TextButton.Text = ""
                TextButton.AutoButtonColor = false
                widgets.UIPadding(TextButton, Iris._config.FramePadding).PaddingTop -= UDim.new(0, 1)
                widgets.UIListLayout(
                    TextButton,
                    Enum.FillDirection.Horizontal,
                    UDim.new(0, Iris._config.ItemInnerSpacing.X)
                ).VerticalAlignment = Enum.VerticalAlignment.Center

                local TextLabel = Instance.new("TextLabel")

                TextLabel.Name = "TextLabel"
                TextLabel.AutomaticSize = Enum.AutomaticSize.XY
                TextLabel.BackgroundTransparency = 1
                TextLabel.BorderSizePixel = 0
                widgets.applyTextStyle(TextLabel)
                TextLabel.Parent = TextButton

                local v11 = Iris._config.TextSize + 2 * Iris._config.FramePadding.Y
                local v12 = v11 - math.round(0.2 * v11) * 2
                local ImageLabel = Instance.new("ImageLabel")

                ImageLabel.Name = "Icon"
                ImageLabel.Size = UDim2.fromOffset(v12, v12)
                ImageLabel.BackgroundTransparency = 1
                ImageLabel.BorderSizePixel = 0
                ImageLabel.ImageColor3 = Iris._config.TextColor
                ImageLabel.ImageTransparency = Iris._config.TextTransparency
                ImageLabel.Image = widgets.ICONS.RIGHT_POINTING_TRIANGLE
                ImageLabel.LayoutOrder = 1
                ImageLabel.Parent = TextButton
            else
                TextButton = Instance.new("TextButton")
                TextButton.Name = "Menu"
                TextButton.AutomaticSize = Enum.AutomaticSize.XY
                TextButton.Size = UDim2.fromScale(0, 0)
                TextButton.BackgroundColor3 = Iris._config.HeaderColor
                TextButton.BackgroundTransparency = 1
                TextButton.BorderSizePixel = 0
                TextButton.Text = ""
                TextButton.AutoButtonColor = false
                TextButton.ClipsDescendants = true
                widgets.applyTextStyle(TextButton)
                widgets.UIPadding(TextButton, Vector2.new(Iris._config.ItemSpacing.X, Iris._config.FramePadding.Y))
            end

            widgets.applyInteractionHighlights("Background", TextButton, TextButton, thisWidget.ButtonColors)
            widgets.applyButtonClick(TextButton, function()
                local v13 = not (#t1 <= 1) or not thisWidget.state.isOpened.value

                thisWidget.state.isOpened:set(v13)
                v1 = v13
                v2 = v13 and thisWidget or nil

                if #t1 <= 1 then
                    if v13 then
                        table.insert(t1, thisWidget)
                    else
                        table.remove(t1)
                    end
                end
            end)
            widgets.applyMouseEnter(TextButton, function()
                if v1 and v2 and v2 ~= thisWidget then
                    local parentWidget = thisWidget.parentWidget

                    EmptyMenuStack((table.find(t1, parentWidget)))
                    thisWidget.state.isOpened:set(true)
                    v2 = thisWidget
                    v1 = true
                    table.insert(t1, thisWidget)
                end
            end)

            local ScrollingFrame = Instance.new("ScrollingFrame")

            ScrollingFrame.Name = "MenuContainer"
            ScrollingFrame.AutomaticSize = Enum.AutomaticSize.XY
            ScrollingFrame.Size = UDim2.fromOffset(0, 0)
            ScrollingFrame.BackgroundColor3 = Iris._config.PopupBgColor
            ScrollingFrame.BackgroundTransparency = Iris._config.PopupBgTransparency
            ScrollingFrame.BorderSizePixel = 0
            ScrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
            ScrollingFrame.ScrollBarImageTransparency = Iris._config.ScrollbarGrabTransparency
            ScrollingFrame.ScrollBarImageColor3 = Iris._config.ScrollbarGrabColor
            ScrollingFrame.ScrollBarThickness = Iris._config.ScrollbarSize
            ScrollingFrame.CanvasSize = UDim2.fromScale(0, 0)
            ScrollingFrame.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
            ScrollingFrame.TopImage = widgets.ICONS.BLANK_SQUARE
            ScrollingFrame.MidImage = widgets.ICONS.BLANK_SQUARE
            ScrollingFrame.BottomImage = widgets.ICONS.BLANK_SQUARE
            ScrollingFrame.ZIndex = 6
            ScrollingFrame.LayoutOrder = 6
            ScrollingFrame.ClipsDescendants = true
            widgets.UIStroke(
                ScrollingFrame,
                Iris._config.WindowBorderSize,
                Iris._config.BorderColor,
                Iris._config.BorderTransparency
            )
            widgets.UIPadding(ScrollingFrame, Vector2.new(2, Iris._config.WindowPadding.Y - Iris._config.ItemSpacing.Y))
            widgets.UIListLayout(ScrollingFrame, Enum.FillDirection.Vertical, UDim.new(0, 1)).VerticalAlignment = Enum.VerticalAlignment.Top
            ScrollingFrame.Parent = Iris._rootInstance and Iris._rootInstance:FindFirstChild("PopupScreenGui")
            thisWidget.ChildContainer = ScrollingFrame

            return TextButton
        end,
        Update = function(thisWidget)
            local Instance = thisWidget.Instance
            local v14 = if thisWidget.parentWidget.type == "Menu" then Instance.TextLabel else Instance

            v14.Text = thisWidget.arguments.Text or "Menu"
        end,
        ChildAdded = function(thisWidget, _)
            UpdateChildContainerTransform(thisWidget)

            return thisWidget.ChildContainer
        end,
        ChildDiscarded = function(thisWidget, _)
            UpdateChildContainerTransform(thisWidget)
        end,
        GenerateState = function(thisWidget)
            if thisWidget.state.isOpened == nil then
                thisWidget.state.isOpened = Iris._widgetState(thisWidget, "isOpened", false)
            end
        end,
        UpdateState = function(thisWidget)
            local ChildContainer = thisWidget.ChildContainer

            if thisWidget.state.isOpened.value then
                thisWidget.lastOpenedTick = Iris._cycleTick + 1
                thisWidget.ButtonColors.Transparency = Iris._config.HeaderTransparency
                ChildContainer.Visible = true
                UpdateChildContainerTransform(thisWidget)
            else
                thisWidget.lastClosedTick = Iris._cycleTick + 1
                thisWidget.ButtonColors.Transparency = 1
                ChildContainer.Visible = false
            end
        end,
        Discard = function(thisWidget)
            if v1 then
                local parentWidget = thisWidget.parentWidget
                local index = table.find(t1, parentWidget)

                if index then
                    EmptyMenuStack(index)

                    if #t1 ~= 0 then
                        v2 = parentWidget
                        v1 = true
                    end
                end
            end

            thisWidget.Instance:Destroy()
            thisWidget.ChildContainer:Destroy()
            widgets.discardState(thisWidget)
        end
    })
    Iris.WidgetConstructor("MenuItem", {
        hasState = false,
        hasChildren = false,
        Args = {
            Text = 1,
            KeyCode = 2,
            ModifierKey = 3
        },
        Events = {
            clicked = widgets.EVENTS.click(function(thisWidget)
                return thisWidget.Instance
            end),
            hovered = widgets.EVENTS.hover(function(thisWidget)
                return thisWidget.Instance
            end)
        },
        Generate = function(thisWidget)
            local TextButton = Instance.new("TextButton")

            TextButton.Name = "Iris_MenuItem"
            TextButton.AutomaticSize = Enum.AutomaticSize.Y
            TextButton.Size = UDim2.fromScale(1, 0)
            TextButton.BackgroundTransparency = 1
            TextButton.BorderSizePixel = 0
            TextButton.Text = ""
            TextButton.AutoButtonColor = false
            widgets.UIPadding(TextButton, Iris._config.FramePadding).PaddingTop -= UDim.new(0, 1)
            widgets.UIListLayout(
                TextButton,
                Enum.FillDirection.Horizontal,
                UDim.new(0, Iris._config.ItemInnerSpacing.X)
            )
            widgets.applyInteractionHighlights("Background", TextButton, TextButton, {
                Transparency = 1,
                Color = Iris._config.HeaderColor,
                HoveredColor = Iris._config.HeaderHoveredColor,
                HoveredTransparency = Iris._config.HeaderHoveredTransparency,
                ActiveColor = Iris._config.HeaderHoveredColor,
                ActiveTransparency = Iris._config.HeaderHoveredTransparency
            })
            widgets.applyButtonClick(TextButton, function()
                EmptyMenuStack()
            end)
            widgets.applyMouseEnter(TextButton, function()
                local parentWidget = thisWidget.parentWidget

                if v1 and v2 and v2 ~= parentWidget then
                    EmptyMenuStack((table.find(t1, parentWidget)))
                    v2 = parentWidget
                    v1 = true
                end
            end)

            local TextLabel = Instance.new("TextLabel")

            TextLabel.Name = "TextLabel"
            TextLabel.AutomaticSize = Enum.AutomaticSize.XY
            TextLabel.BackgroundTransparency = 1
            TextLabel.BorderSizePixel = 0
            widgets.applyTextStyle(TextLabel)
            TextLabel.Parent = TextButton

            local TextLabel2 = Instance.new("TextLabel")

            TextLabel2.Name = "Shortcut"
            TextLabel2.AutomaticSize = Enum.AutomaticSize.XY
            TextLabel2.BackgroundTransparency = 1
            TextLabel2.BorderSizePixel = 0
            TextLabel2.LayoutOrder = 1
            widgets.applyTextStyle(TextLabel2)
            TextLabel2.Text = ""
            TextLabel2.TextColor3 = Iris._config.TextDisabledColor
            TextLabel2.TextTransparency = Iris._config.TextDisabledTransparency
            TextLabel2.Parent = TextButton

            return TextButton
        end,
        Update = function(thisWidget)
            local Instance = thisWidget.Instance
            local TextLabel = Instance.TextLabel
            local Shortcut = Instance.Shortcut

            TextLabel.Text = thisWidget.arguments.Text

            if thisWidget.arguments.KeyCode then
                if thisWidget.arguments.ModifierKey then
                    Shortcut.Text = thisWidget.arguments.ModifierKey.Name .. " + " .. thisWidget.arguments.KeyCode.Name
                else
                    Shortcut.Text = thisWidget.arguments.KeyCode.Name
                end
            end
        end,
        Discard = function(thisWidget)
            thisWidget.Instance:Destroy()
        end
    })
    Iris.WidgetConstructor("MenuToggle", {
        hasState = true,
        hasChildren = false,
        Args = {
            Text = 1,
            KeyCode = 2,
            ModifierKey = 3
        },
        Events = {
            checked = {
                Init = function(_)
                end,
                Get = function(thisWidget)
                    return thisWidget.lastCheckedTick == Iris._cycleTick
                end
            },
            unchecked = {
                Init = function(_)
                end,
                Get = function(thisWidget)
                    return thisWidget.lastUncheckedTick == Iris._cycleTick
                end
            },
            hovered = widgets.EVENTS.hover(function(thisWidget)
                return thisWidget.Instance
            end)
        },
        Generate = function(thisWidget)
            local TextButton = Instance.new("TextButton")

            TextButton.Name = "Iris_MenuToggle"
            TextButton.AutomaticSize = Enum.AutomaticSize.Y
            TextButton.Size = UDim2.fromScale(1, 0)
            TextButton.BackgroundTransparency = 1
            TextButton.BorderSizePixel = 0
            TextButton.Text = ""
            TextButton.AutoButtonColor = false
            widgets.UIPadding(TextButton, Iris._config.FramePadding).PaddingTop -= UDim.new(0, 1)
            widgets.UIListLayout(
                TextButton,
                Enum.FillDirection.Horizontal,
                UDim.new(0, Iris._config.ItemInnerSpacing.X)
            ).VerticalAlignment = Enum.VerticalAlignment.Center
            widgets.applyInteractionHighlights("Background", TextButton, TextButton, {
                Transparency = 1,
                Color = Iris._config.HeaderColor,
                HoveredColor = Iris._config.HeaderHoveredColor,
                HoveredTransparency = Iris._config.HeaderHoveredTransparency,
                ActiveColor = Iris._config.HeaderHoveredColor,
                ActiveTransparency = Iris._config.HeaderHoveredTransparency
            })
            widgets.applyButtonClick(TextButton, function()
                thisWidget.state.isChecked:set(not thisWidget.state.isChecked.value)
                EmptyMenuStack()
            end)
            widgets.applyMouseEnter(TextButton, function()
                local parentWidget = thisWidget.parentWidget

                if v1 and v2 and v2 ~= parentWidget then
                    EmptyMenuStack((table.find(t1, parentWidget)))
                    v2 = parentWidget
                    v1 = true
                end
            end)

            local TextLabel = Instance.new("TextLabel")

            TextLabel.Name = "TextLabel"
            TextLabel.AutomaticSize = Enum.AutomaticSize.XY
            TextLabel.BackgroundTransparency = 1
            TextLabel.BorderSizePixel = 0
            widgets.applyTextStyle(TextLabel)
            TextLabel.Parent = TextButton

            local TextLabel2 = Instance.new("TextLabel")

            TextLabel2.Name = "Shortcut"
            TextLabel2.AutomaticSize = Enum.AutomaticSize.XY
            TextLabel2.BackgroundTransparency = 1
            TextLabel2.BorderSizePixel = 0
            TextLabel2.LayoutOrder = 1
            widgets.applyTextStyle(TextLabel2)
            TextLabel2.Text = ""
            TextLabel2.TextColor3 = Iris._config.TextDisabledColor
            TextLabel2.TextTransparency = Iris._config.TextDisabledTransparency
            TextLabel2.Parent = TextButton

            local v15 = Iris._config.TextSize + 2 * Iris._config.FramePadding.Y
            local v16 = v15 - math.round(0.2 * v15) * 2
            local ImageLabel = Instance.new("ImageLabel")

            ImageLabel.Name = "Icon"
            ImageLabel.Size = UDim2.fromOffset(v16, v16)
            ImageLabel.BackgroundTransparency = 1
            ImageLabel.BorderSizePixel = 0
            ImageLabel.ImageColor3 = Iris._config.TextColor
            ImageLabel.ImageTransparency = Iris._config.TextTransparency
            ImageLabel.Image = widgets.ICONS.CHECK_MARK
            ImageLabel.LayoutOrder = 2
            ImageLabel.Parent = TextButton

            return TextButton
        end,
        GenerateState = function(thisWidget)
            if thisWidget.state.isChecked == nil then
                thisWidget.state.isChecked = Iris._widgetState(thisWidget, "isChecked", false)
            end
        end,
        Update = function(thisWidget)
            local Instance = thisWidget.Instance
            local TextLabel = Instance.TextLabel
            local Shortcut = Instance.Shortcut

            TextLabel.Text = thisWidget.arguments.Text

            if thisWidget.arguments.KeyCode then
                if thisWidget.arguments.ModifierKey then
                    Shortcut.Text = thisWidget.arguments.ModifierKey.Name .. " + " .. thisWidget.arguments.KeyCode.Name
                else
                    Shortcut.Text = thisWidget.arguments.KeyCode.Name
                end
            end
        end,
        UpdateState = function(thisWidget)
            local Icon = thisWidget.Instance.Icon

            if thisWidget.state.isChecked.value then
                Icon.ImageTransparency = Iris._config.TextTransparency
                thisWidget.lastCheckedTick = Iris._cycleTick + 1
            else
                Icon.ImageTransparency = 1
                thisWidget.lastUncheckedTick = Iris._cycleTick + 1
            end
        end,
        Discard = function(thisWidget)
            thisWidget.Instance:Destroy()
            widgets.discardState(thisWidget)
        end
    })
end
