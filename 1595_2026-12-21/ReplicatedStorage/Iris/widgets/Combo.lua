require(script.Parent.Parent.Types)

return function(Iris, widgets)
    Iris.WidgetConstructor("Selectable", {
        hasState = true,
        hasChildren = false,
        Args = {
            Text = 1,
            Index = 2,
            NoClick = 3
        },
        Events = {
            selected = {
                Init = function(_)
                end,
                Get = function(thisWidget)
                    return thisWidget.lastSelectedTick == Iris._cycleTick
                end
            },
            unselected = {
                Init = function(_)
                end,
                Get = function(thisWidget)
                    return thisWidget.lastUnselectedTick == Iris._cycleTick
                end
            },
            active = {
                Init = function(_)
                end,
                Get = function(thisWidget)
                    return thisWidget.state.index.value == thisWidget.arguments.Index
                end
            },
            clicked = widgets.EVENTS.click(function(thisWidget)
                return thisWidget.Instance.SelectableButton
            end),
            rightClicked = widgets.EVENTS.rightClick(function(thisWidget)
                return thisWidget.Instance.SelectableButton
            end),
            doubleClicked = widgets.EVENTS.doubleClick(function(thisWidget)
                return thisWidget.Instance.SelectableButton
            end),
            ctrlClicked = widgets.EVENTS.ctrlClick(function(thisWidget)
                return thisWidget.Instance.SelectableButton
            end),
            hovered = widgets.EVENTS.hover(function(thisWidget)
                return thisWidget.Instance.SelectableButton
            end)
        },
        Generate = function(thisWidget)
            local Frame = Instance.new("Frame")

            Frame.Name = "Iris_Selectable"
            Frame.Size = UDim2.new(
                Iris._config.ItemWidth,
                UDim.new(0, Iris._config.TextSize + 2 * Iris._config.FramePadding.Y - Iris._config.ItemSpacing.Y)
            )
            Frame.BackgroundTransparency = 1
            Frame.BorderSizePixel = 0

            local TextButton = Instance.new("TextButton")

            TextButton.Name = "SelectableButton"
            TextButton.Size = UDim2.new(1, 0, 0, Iris._config.TextSize + 2 * Iris._config.FramePadding.Y)
            TextButton.Position = UDim2.fromOffset(0, -bit32.rshift(Iris._config.ItemSpacing.Y, 1))
            TextButton.BackgroundColor3 = Iris._config.HeaderColor
            TextButton.ClipsDescendants = true
            widgets.applyFrameStyle(TextButton)
            widgets.applyTextStyle(TextButton)
            widgets.UISizeConstraint(TextButton, Vector2.xAxis)
            thisWidget.ButtonColors = {
                Transparency = 1,
                Color = Iris._config.HeaderColor,
                HoveredColor = Iris._config.HeaderHoveredColor,
                HoveredTransparency = Iris._config.HeaderHoveredTransparency,
                ActiveColor = Iris._config.HeaderActiveColor,
                ActiveTransparency = Iris._config.HeaderActiveTransparency
            }
            widgets.applyInteractionHighlights("Background", TextButton, TextButton, thisWidget.ButtonColors)
            widgets.applyButtonClick(TextButton, function()
                if thisWidget.arguments.NoClick ~= true then
                    if type(thisWidget.state.index.value) == "boolean" then
                        thisWidget.state.index:set(not thisWidget.state.index.value)
                    else
                        thisWidget.state.index:set(thisWidget.arguments.Index)
                    end
                end
            end)
            TextButton.Parent = Frame

            return Frame
        end,
        GenerateState = function(thisWidget)
            if thisWidget.state.index == nil then
                if thisWidget.arguments.Index ~= nil then
                    error("A shared state index is required for Iris.Selectables() with an Index argument.", 5)
                end

                thisWidget.state.index = Iris._widgetState(thisWidget, "index", false)
            end
        end,
        Update = function(thisWidget)
            thisWidget.Instance.SelectableButton.Text = thisWidget.arguments.Text or "Selectable"
        end,
        UpdateState = function(thisWidget)
            local SelectableButton = thisWidget.Instance.SelectableButton

            if thisWidget.state.index.value == thisWidget.arguments.Index or thisWidget.state.index.value == true then
                thisWidget.ButtonColors.Transparency = Iris._config.HeaderTransparency
                SelectableButton.BackgroundTransparency = Iris._config.HeaderTransparency
                thisWidget.lastSelectedTick = Iris._cycleTick + 1
            else
                thisWidget.ButtonColors.Transparency = 1
                SelectableButton.BackgroundTransparency = 1
                thisWidget.lastUnselectedTick = Iris._cycleTick + 1
            end
        end,
        Discard = function(thisWidget)
            thisWidget.Instance:Destroy()
            widgets.discardState(thisWidget)
        end
    })

    local v1 = false
    local n1 = -1
    local thisWidget
    local n2 = 0

    local function UpdateChildContainerTransform(thisWidget)
        local PreviewContainer = thisWidget.Instance.PreviewContainer
        local ChildContainer = thisWidget.ChildContainer
        local v2 = PreviewContainer.AbsolutePosition - widgets.GuiOffset
        local AbsoluteSize = PreviewContainer.AbsoluteSize
        local PopupBorderSize = Iris._config.PopupBorderSize
        local AbsoluteSize2 = ChildContainer.Parent.AbsoluteSize
        local Y = thisWidget.UIListLayout.AbsoluteContentSize.Y

        n2 = Y

        local v3 = Y + 2 * Iris._config.WindowPadding.Y
        local X = v2.X
        local yOffset = v2.Y + AbsoluteSize.Y + PopupBorderSize
        local zero = Vector2.zero
        local v4 = AbsoluteSize2.Y - yOffset

        if v4 < v3 and AbsoluteSize2.Y / 2 < yOffset then
            yOffset = v2.Y - PopupBorderSize
            zero = Vector2.yAxis
            v4 = yOffset
        end

        ChildContainer.AnchorPoint = zero
        ChildContainer.Position = UDim2.fromOffset(X, yOffset)

        local v5 = math.min(v3, v4)

        ChildContainer.Size = UDim2.fromOffset(PreviewContainer.AbsoluteSize.X, v5)
    end

    table.insert(Iris._postCycleCallbacks, function()
        if v1 and thisWidget and thisWidget.UIListLayout.AbsoluteContentSize.Y ~= n2 then
            UpdateChildContainerTransform(thisWidget)
        end
    end)

    local function UpdateComboState(input)
        if not Iris._started or input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.MouseButton2
            and input.UserInputType ~= Enum.UserInputType.Touch
            and input.UserInputType ~= Enum.UserInputType.MouseWheel or v1 == false or not thisWidget or n1 == Iris._cycleTick then
            return
        end

        local mouseLocation = widgets.getMouseLocation()
        local PreviewContainer = thisWidget.Instance.PreviewContainer
        local ChildContainer = thisWidget.ChildContainer
        local v6 = PreviewContainer.AbsolutePosition - widgets.GuiOffset
        local v7 = PreviewContainer.AbsolutePosition - widgets.GuiOffset + PreviewContainer.AbsoluteSize

        if widgets.isPosInsideRect(mouseLocation, v6, v7) then
            return
        end

        local v8 = ChildContainer.AbsolutePosition - widgets.GuiOffset
        local v9 = ChildContainer.AbsolutePosition - widgets.GuiOffset + ChildContainer.AbsoluteSize

        if not widgets.isPosInsideRect(mouseLocation, v8, v9) then
            thisWidget.state.isOpened:set(false)
        end
    end

    widgets.registerEvent("InputBegan", UpdateComboState)
    widgets.registerEvent("InputChanged", UpdateComboState)
    Iris.WidgetConstructor("Combo", {
        hasState = true,
        hasChildren = true,
        Args = {
            Text = 1,
            NoButton = 2,
            NoPreview = 3
        },
        Events = {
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
            },
            changed = {
                Init = function(_)
                end,
                Get = function(thisWidget)
                    return thisWidget.lastChangedTick == Iris._cycleTick
                end
            },
            clicked = widgets.EVENTS.click(function(thisWidget)
                return thisWidget.Instance.PreviewContainer
            end),
            hovered = widgets.EVENTS.hover(function(thisWidget)
                return thisWidget.Instance
            end)
        },
        Generate = function(thisWidget2)
            local v10 = Iris._config.TextSize + 2 * Iris._config.FramePadding.Y
            local Frame = Instance.new("Frame")

            Frame.Name = "Iris_Combo"
            Frame.AutomaticSize = Enum.AutomaticSize.Y
            Frame.Size = UDim2.new(Iris._config.ItemWidth, UDim.new())
            Frame.BackgroundTransparency = 1
            Frame.BorderSizePixel = 0
            widgets.UIListLayout(Frame, Enum.FillDirection.Horizontal, UDim.new(0, Iris._config.ItemInnerSpacing.X)).VerticalAlignment = Enum.VerticalAlignment.Center

            local TextButton = Instance.new("TextButton")

            TextButton.Name = "PreviewContainer"
            TextButton.AutomaticSize = Enum.AutomaticSize.Y
            TextButton.Size = UDim2.new(Iris._config.ContentWidth, UDim.new(0, 0))
            TextButton.BackgroundTransparency = 1
            TextButton.Text = ""
            TextButton.AutoButtonColor = false
            TextButton.ZIndex = 2
            widgets.applyFrameStyle(TextButton, true)
            widgets.UIListLayout(TextButton, Enum.FillDirection.Horizontal, UDim.new(0, 0))
            widgets.UISizeConstraint(TextButton, Vector2.new(v10))
            TextButton.Parent = Frame

            local TextLabel = Instance.new("TextLabel")

            TextLabel.Name = "PreviewLabel"
            TextLabel.AutomaticSize = Enum.AutomaticSize.Y
            TextLabel.Size = UDim2.new(UDim.new(1, 0), Iris._config.ContentHeight)
            TextLabel.BackgroundColor3 = Iris._config.FrameBgColor
            TextLabel.BackgroundTransparency = Iris._config.FrameBgTransparency
            TextLabel.BorderSizePixel = 0
            TextLabel.ClipsDescendants = true
            widgets.applyTextStyle(TextLabel)
            widgets.UIPadding(TextLabel, Iris._config.FramePadding)
            TextLabel.Parent = TextButton

            local TextLabel2 = Instance.new("TextLabel")

            TextLabel2.Name = "DropdownButton"
            TextLabel2.Size = UDim2.new(
                0,
                v10,
                Iris._config.ContentHeight.Scale,
                (math.max(Iris._config.ContentHeight.Offset, v10))
            )
            TextLabel2.BackgroundColor3 = Iris._config.ButtonColor
            TextLabel2.BackgroundTransparency = Iris._config.ButtonTransparency
            TextLabel2.BorderSizePixel = 0
            TextLabel2.Text = ""

            local v11 = v10 - math.round(v10 * 0.2) * 2
            local ImageLabel = Instance.new("ImageLabel")

            ImageLabel.Name = "Dropdown"
            ImageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
            ImageLabel.Size = UDim2.fromOffset(v11, v11)
            ImageLabel.Position = UDim2.fromScale(0.5, 0.5)
            ImageLabel.BackgroundTransparency = 1
            ImageLabel.BorderSizePixel = 0
            ImageLabel.ImageColor3 = Iris._config.TextColor
            ImageLabel.ImageTransparency = Iris._config.TextTransparency
            ImageLabel.Parent = TextLabel2
            TextLabel2.Parent = TextButton
            widgets.applyInteractionHighlightsWithMultiHighlightee("Background", TextButton, {
                {
                    TextLabel,
                    {
                        Color = Iris._config.FrameBgColor,
                        Transparency = Iris._config.FrameBgTransparency,
                        HoveredColor = Iris._config.FrameBgHoveredColor,
                        HoveredTransparency = Iris._config.FrameBgHoveredTransparency,
                        ActiveColor = Iris._config.FrameBgActiveColor,
                        ActiveTransparency = Iris._config.FrameBgActiveTransparency
                    }
                },
                {
                    TextLabel2,
                    {
                        Color = Iris._config.ButtonColor,
                        Transparency = Iris._config.ButtonTransparency,
                        HoveredColor = Iris._config.ButtonHoveredColor,
                        HoveredTransparency = Iris._config.ButtonHoveredTransparency,
                        ActiveColor = Iris._config.ButtonHoveredColor,
                        ActiveTransparency = Iris._config.ButtonHoveredTransparency
                    }
                }
            })
            widgets.applyButtonClick(TextButton, function()
                if not (v1 and thisWidget ~= thisWidget2) then
                    thisWidget2.state.isOpened:set(not thisWidget2.state.isOpened.value)
                end
            end)

            local TextLabel3 = Instance.new("TextLabel")

            TextLabel3.Name = "TextLabel"
            TextLabel3.AutomaticSize = Enum.AutomaticSize.X
            TextLabel3.Size = UDim2.fromOffset(0, v10)
            TextLabel3.BackgroundTransparency = 1
            TextLabel3.BorderSizePixel = 0
            widgets.applyTextStyle(TextLabel3)
            TextLabel3.Parent = Frame

            local ScrollingFrame = Instance.new("ScrollingFrame")

            ScrollingFrame.Name = "ComboContainer"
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
            ScrollingFrame.ClipsDescendants = true
            widgets.UIStroke(
                ScrollingFrame,
                Iris._config.WindowBorderSize,
                Iris._config.BorderColor,
                Iris._config.BorderTransparency
            )
            widgets.UIPadding(ScrollingFrame, Vector2.new(2, Iris._config.WindowPadding.Y))
            widgets.UISizeConstraint(ScrollingFrame, Vector2.new(100))

            local uiListLayout = widgets.UIListLayout(
                ScrollingFrame,
                Enum.FillDirection.Vertical,
                UDim.new(0, Iris._config.ItemSpacing.Y)
            )

            uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
            ScrollingFrame.Parent = Iris._rootInstance and Iris._rootInstance:WaitForChild("PopupScreenGui")
            thisWidget2.ChildContainer = ScrollingFrame
            thisWidget2.UIListLayout = uiListLayout

            return Frame
        end,
        GenerateState = function(thisWidget)
            if thisWidget.state.index == nil then
                thisWidget.state.index = Iris._widgetState(thisWidget, "index", "No Selection")
            end

            if thisWidget.state.isOpened == nil then
                thisWidget.state.isOpened = Iris._widgetState(thisWidget, "isOpened", false)
            end

            thisWidget.state.index:onChange(function()
                thisWidget.lastChangedTick = Iris._cycleTick + 1

                if thisWidget.state.isOpened.value then
                    thisWidget.state.isOpened:set(false)
                end
            end)
        end,
        Update = function(thisWidget)
            local Instance = thisWidget.Instance
            local PreviewContainer = Instance.PreviewContainer
            local PreviewLabel = PreviewContainer.PreviewLabel
            local DropdownButton = PreviewContainer.DropdownButton

            Instance.TextLabel.Text = thisWidget.arguments.Text or "Combo"

            if thisWidget.arguments.NoButton then
                DropdownButton.Visible = false
                PreviewLabel.Size = UDim2.new(UDim.new(1, 0), PreviewLabel.Size.Height)
            else
                DropdownButton.Visible = true

                local v12 = Iris._config.TextSize + 2 * Iris._config.FramePadding.Y

                PreviewLabel.Size = UDim2.new(UDim.new(1, -v12), PreviewLabel.Size.Height)
            end

            if thisWidget.arguments.NoPreview then
                PreviewLabel.Visible = false
                PreviewContainer.Size = UDim2.new(0, 0, 0, 0)
                PreviewContainer.AutomaticSize = Enum.AutomaticSize.XY
            else
                PreviewLabel.Visible = true
                PreviewContainer.Size = UDim2.new(Iris._config.ContentWidth, Iris._config.ContentHeight)
                PreviewContainer.AutomaticSize = Enum.AutomaticSize.Y
            end
        end,
        UpdateState = function(thisWidget2)
            local Instance = thisWidget2.Instance
            local ChildContainer = thisWidget2.ChildContainer
            local PreviewContainer = Instance.PreviewContainer
            local PreviewLabel = PreviewContainer.PreviewLabel
            local Dropdown = PreviewContainer.DropdownButton.Dropdown

            if thisWidget2.state.isOpened.value then
                v1 = true
                thisWidget = thisWidget2
                n1 = Iris._cycleTick
                thisWidget2.lastOpenedTick = Iris._cycleTick + 1
                Dropdown.Image = widgets.ICONS.RIGHT_POINTING_TRIANGLE
                ChildContainer.Visible = true
                UpdateChildContainerTransform(thisWidget2)
            else
                if v1 then
                    v1 = false
                    thisWidget = nil
                    thisWidget2.lastClosedTick = Iris._cycleTick + 1
                end

                Dropdown.Image = widgets.ICONS.DOWN_POINTING_TRIANGLE
                ChildContainer.Visible = false
            end

            local value = thisWidget2.state.index.value

            PreviewLabel.Text = if typeof(value) == "EnumItem" then value.Name else tostring(value)
        end,
        ChildAdded = function(thisWidget, _)
            UpdateChildContainerTransform(thisWidget)

            return thisWidget.ChildContainer
        end,
        Discard = function(thisWidget2)
            if thisWidget and thisWidget == thisWidget2 then
                thisWidget = nil
                v1 = false
            end

            thisWidget2.Instance:Destroy()
            thisWidget2.ChildContainer:Destroy()
            widgets.discardState(thisWidget2)
        end
    })
end
