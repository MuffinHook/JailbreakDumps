require(script.Parent.Parent.Types)

return function(Iris, widgets)
    local function openTab(p1, p2: number)
        if not (p1.state.index.value > 0) then
            p1.state.index:set(p2)
        end
    end

    local function closeTab(p3, index: number)
        if p3.state.index.value ~= index then
            return
        end

        for i = index - 1, 1, -1 do
            if p3.Tabs[i].state.isOpened.value == true then
                p3.state.index:set(i)

                return
            end
        end

        for i = index, #p3.Tabs do
            if p3.Tabs[i].state.isOpened.value == true then
                p3.state.index:set(i)

                return
            end
        end

        p3.state.index:set(0)
    end

    Iris.WidgetConstructor("TabBar", {
        hasState = true,
        hasChildren = true,
        Args = {},
        Events = {},
        Generate = function(thisWidget)
            local Frame = Instance.new("Frame")

            Frame.Name = "Iris_TabBar"
            Frame.AutomaticSize = Enum.AutomaticSize.Y
            Frame.Size = UDim2.fromScale(1, 0)
            Frame.BackgroundTransparency = 1
            Frame.BorderSizePixel = 0
            widgets.UIListLayout(Frame, Enum.FillDirection.Vertical, UDim.new()).VerticalAlignment = Enum.VerticalAlignment.Bottom

            local Frame2 = Instance.new("Frame")

            Frame2.Name = "Bar"
            Frame2.AutomaticSize = Enum.AutomaticSize.Y
            Frame2.Size = UDim2.fromScale(1, 0)
            Frame2.BackgroundTransparency = 1
            Frame2.BorderSizePixel = 0
            widgets.UIListLayout(Frame2, Enum.FillDirection.Horizontal, UDim.new(0, Iris._config.ItemInnerSpacing.X))
            Frame2.Parent = Frame

            local Frame3 = Instance.new("Frame")

            Frame3.Name = "Underline"
            Frame3.Size = UDim2.new(1, 0, 0, 1)
            Frame3.BackgroundColor3 = Iris._config.TabActiveColor
            Frame3.BackgroundTransparency = Iris._config.TabActiveTransparency
            Frame3.BorderSizePixel = 0
            Frame3.LayoutOrder = 1
            Frame3.Parent = Frame

            local Frame4 = Instance.new("Frame")

            Frame4.Name = "TabContainer"
            Frame4.AutomaticSize = Enum.AutomaticSize.Y
            Frame4.Size = UDim2.fromScale(1, 0)
            Frame4.BackgroundTransparency = 1
            Frame4.BorderSizePixel = 0
            Frame4.LayoutOrder = 2
            Frame4.ClipsDescendants = true
            Frame4.Parent = Frame
            thisWidget.ChildContainer = Frame4
            thisWidget.Tabs = {}

            return Frame
        end,
        Update = function(_)
        end,
        ChildAdded = function(thisWidget, tab)
            assert(tab.type == "Tab", "Only Iris.Tab can be parented to Iris.TabBar.")

            local Instance = thisWidget.Instance

            tab.ChildContainer.Parent = thisWidget.ChildContainer
            tab.Index = #thisWidget.Tabs + 1
            thisWidget.state.index.ConnectedWidgets[tab.ID] = tab
            table.insert(thisWidget.Tabs, tab)

            return Instance.Bar
        end,
        ChildDiscarded = function(thisWidget, thisChild)
            local Index = thisChild.Index

            table.remove(thisWidget.Tabs, Index)

            for i = Index, #thisWidget.Tabs do
                thisWidget.Tabs[i].Index = i
            end

            closeTab(thisWidget, Index)
        end,
        GenerateState = function(thisWidget)
            if thisWidget.state.index == nil then
                thisWidget.state.index = Iris._widgetState(thisWidget, "index", 1)
            end
        end,
        UpdateState = function(_)
        end,
        Discard = function(thisWidget)
            thisWidget.Instance:Destroy()
        end
    })
    Iris.WidgetConstructor("Tab", {
        hasState = true,
        hasChildren = true,
        Args = {
            Text = 1,
            Hideable = 2
        },
        Events = {
            clicked = widgets.EVENTS.click(function(thisWidget)
                return thisWidget.Instance
            end),
            hovered = widgets.EVENTS.hover(function(thisWidget)
                return thisWidget.Instance
            end),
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
                    return thisWidget.state.index.value == thisWidget.Index
                end
            },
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
            local TextButton = Instance.new("TextButton")

            TextButton.Name = "Iris_Tab"
            TextButton.AutomaticSize = Enum.AutomaticSize.XY
            TextButton.BackgroundColor3 = Iris._config.TabColor
            TextButton.BackgroundTransparency = Iris._config.TabTransparency
            TextButton.BorderSizePixel = 0
            TextButton.Text = ""
            TextButton.AutoButtonColor = false
            thisWidget.ButtonColors = {
                Color = Iris._config.TabColor,
                Transparency = Iris._config.TabTransparency,
                HoveredColor = Iris._config.TabHoveredColor,
                HoveredTransparency = Iris._config.TabHoveredTransparency,
                ActiveColor = Iris._config.TabActiveColor,
                ActiveTransparency = Iris._config.TabActiveTransparency
            }
            widgets.UIPadding(TextButton, Vector2.new(Iris._config.FramePadding.X, 0))
            widgets.applyFrameStyle(TextButton, true, true)
            widgets.UIListLayout(
                TextButton,
                Enum.FillDirection.Horizontal,
                UDim.new(0, Iris._config.ItemInnerSpacing.X)
            ).VerticalAlignment = Enum.VerticalAlignment.Center
            widgets.applyInteractionHighlights("Background", TextButton, TextButton, thisWidget.ButtonColors)
            widgets.applyButtonClick(TextButton, function()
                thisWidget.state.index:set(thisWidget.Index)
            end)

            local TextLabel = Instance.new("TextLabel")

            TextLabel.Name = "TextLabel"
            TextLabel.AutomaticSize = Enum.AutomaticSize.XY
            TextLabel.BackgroundTransparency = 1
            TextLabel.BorderSizePixel = 0
            widgets.applyTextStyle(TextLabel)
            widgets.UIPadding(TextLabel, Vector2.new(0, Iris._config.FramePadding.Y))
            TextLabel.Parent = TextButton

            local v1 = Iris._config.TextSize + (Iris._config.FramePadding.Y - 1) * 2
            local TextButton2 = Instance.new("TextButton")

            TextButton2.Name = "CloseButton"
            TextButton2.Size = UDim2.fromOffset(v1, v1)
            TextButton2.BackgroundTransparency = 1
            TextButton2.BorderSizePixel = 0
            TextButton2.Text = ""
            TextButton2.AutoButtonColor = false
            TextButton2.LayoutOrder = 1
            widgets.UICorner(TextButton2)
            widgets.applyButtonClick(TextButton2, function()
                thisWidget.state.isOpened:set(false)
                closeTab(thisWidget.parentWidget, thisWidget.Index)
            end)
            widgets.applyInteractionHighlights("Background", TextButton2, TextButton2, {
                Transparency = 1,
                Color = Iris._config.TabColor,
                HoveredColor = Iris._config.ButtonHoveredColor,
                HoveredTransparency = Iris._config.ButtonHoveredTransparency,
                ActiveColor = Iris._config.ButtonActiveColor,
                ActiveTransparency = Iris._config.ButtonActiveTransparency
            })
            TextButton2.Parent = TextButton

            local ImageLabel = Instance.new("ImageLabel")

            ImageLabel.Name = "Icon"
            ImageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
            ImageLabel.Position = UDim2.fromScale(0.5, 0.5)
            ImageLabel.Size = UDim2.fromOffset(math.floor(0.7 * v1), (math.floor(0.7 * v1)))
            ImageLabel.BackgroundTransparency = 1
            ImageLabel.BorderSizePixel = 0
            ImageLabel.Image = widgets.ICONS.MULTIPLICATION_SIGN
            ImageLabel.ImageTransparency = 1
            widgets.applyInteractionHighlights("Image", TextButton, ImageLabel, {
                Transparency = 1,
                Color = Iris._config.TextColor,
                HoveredColor = Iris._config.TextColor,
                HoveredTransparency = Iris._config.TextTransparency,
                ActiveColor = Iris._config.TextColor,
                ActiveTransparency = Iris._config.TextTransparency
            })
            ImageLabel.Parent = TextButton2

            local Frame = Instance.new("Frame")

            Frame.Name = "TabContainer"
            Frame.AutomaticSize = Enum.AutomaticSize.Y
            Frame.Size = UDim2.fromScale(1, 0)
            Frame.BackgroundTransparency = 1
            Frame.BorderSizePixel = 0
            Frame.ClipsDescendants = true
            widgets.UIListLayout(Frame, Enum.FillDirection.Vertical, UDim.new(0, Iris._config.ItemSpacing.Y))
            widgets.UIPadding(Frame, Vector2.new(0, Iris._config.ItemSpacing.Y)).PaddingBottom = UDim.new()
            thisWidget.ChildContainer = Frame

            return TextButton
        end,
        Update = function(thisWidget)
            local Instance = thisWidget.Instance
            local TextLabel = Instance.TextLabel
            local CloseButton = Instance.CloseButton

            TextLabel.Text = thisWidget.arguments.Text
            CloseButton.Visible = thisWidget.arguments.Hideable == true
        end,
        ChildAdded = function(thisWidget, _)
            return thisWidget.ChildContainer
        end,
        GenerateState = function(thisWidget)
            thisWidget.state.index = thisWidget.parentWidget.state.index
            thisWidget.state.index.ConnectedWidgets[thisWidget.ID] = thisWidget

            if thisWidget.state.isOpened == nil then
                thisWidget.state.isOpened = Iris._widgetState(thisWidget, "isOpened", true)
            end
        end,
        UpdateState = function(thisWidget)
            local Instance = thisWidget.Instance
            local ChildContainer = thisWidget.ChildContainer

            if thisWidget.state.isOpened.lastChangeTick == Iris._cycleTick then
                if thisWidget.state.isOpened.value == true then
                    thisWidget.lastOpenedTick = Iris._cycleTick + 1

                    local parentWidget = thisWidget.parentWidget
                    local Index = thisWidget.Index

                    if not (parentWidget.state.index.value > 0) then
                        parentWidget.state.index:set(Index)
                    end

                    Instance.Visible = true
                else
                    thisWidget.lastClosedTick = Iris._cycleTick + 1
                    closeTab(thisWidget.parentWidget, thisWidget.Index)
                    Instance.Visible = false
                end
            end

            if thisWidget.state.index.lastChangeTick == Iris._cycleTick then
                if thisWidget.state.index.value == thisWidget.Index then
                    thisWidget.ButtonColors.Color = Iris._config.TabActiveColor
                    thisWidget.ButtonColors.Transparency = Iris._config.TabActiveTransparency
                    Instance.BackgroundColor3 = Iris._config.TabActiveColor
                    Instance.BackgroundTransparency = Iris._config.TabActiveTransparency
                    ChildContainer.Visible = true
                    thisWidget.lastSelectedTick = Iris._cycleTick + 1
                else
                    thisWidget.ButtonColors.Color = Iris._config.TabColor
                    thisWidget.ButtonColors.Transparency = Iris._config.TabTransparency
                    Instance.BackgroundColor3 = Iris._config.TabColor
                    Instance.BackgroundTransparency = Iris._config.TabTransparency
                    ChildContainer.Visible = false
                    thisWidget.lastUnselectedTick = Iris._cycleTick + 1
                end
            end
        end,
        Discard = function(thisWidget)
            if thisWidget.state.isOpened.value == true then
                closeTab(thisWidget.parentWidget, thisWidget.Index)
            end

            thisWidget.Instance:Destroy()
            thisWidget.ChildContainer:Destroy()
            widgets.discardState(thisWidget)
        end
    })
end
