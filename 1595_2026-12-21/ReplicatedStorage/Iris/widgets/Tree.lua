require(script.Parent.Parent.Types)

return function(Iris, widgets)
    local t1 = {
        hasState = true,
        hasChildren = true,
        Events = {
            collapsed = {
                Init = function(_)
                end,
                Get = function(thisWidget)
                    return thisWidget.lastCollapsedTick == Iris._cycleTick
                end
            },
            uncollapsed = {
                Init = function(_)
                end,
                Get = function(thisWidget)
                    return thisWidget.lastUncollapsedTick == Iris._cycleTick
                end
            },
            hovered = widgets.EVENTS.hover(function(thisWidget)
                return thisWidget.Instance
            end)
        },
        Discard = function(thisWidget)
            thisWidget.Instance:Destroy()
            widgets.discardState(thisWidget)
        end,
        ChildAdded = function(thisWidget, _)
            local ChildContainer = thisWidget.ChildContainer

            ChildContainer.Visible = thisWidget.state.isUncollapsed.value

            return ChildContainer
        end,
        UpdateState = function(thisWidget)
            local value = thisWidget.state.isUncollapsed.value
            local Instance = thisWidget.Instance
            local ChildContainer = thisWidget.ChildContainer

            Instance.Header.Button.Arrow.Image = value and widgets.ICONS.DOWN_POINTING_TRIANGLE
                or widgets.ICONS.RIGHT_POINTING_TRIANGLE

            if value then
                thisWidget.lastUncollapsedTick = Iris._cycleTick + 1
            else
                thisWidget.lastCollapsedTick = Iris._cycleTick + 1
            end

            ChildContainer.Visible = value
        end,
        GenerateState = function(thisWidget)
            if thisWidget.state.isUncollapsed == nil then
                thisWidget.state.isUncollapsed = Iris._widgetState(
                    thisWidget,
                    "isUncollapsed",
                    thisWidget.arguments.DefaultOpen or false
                )
            end
        end
    }

    Iris.WidgetConstructor(
        "Tree",
        widgets.extend(t1, {
            Args = {
                Text = 1,
                SpanAvailWidth = 2,
                NoIndent = 3,
                DefaultOpen = 4
            },
            Generate = function(thisWidget)
                local Frame = Instance.new("Frame")

                Frame.Name = "Iris_Tree"
                Frame.AutomaticSize = Enum.AutomaticSize.Y
                Frame.Size = UDim2.new(Iris._config.ItemWidth, UDim.new(0, 0))
                Frame.BackgroundTransparency = 1
                Frame.BorderSizePixel = 0
                widgets.UIListLayout(Frame, Enum.FillDirection.Vertical, UDim.new(0, 0))

                local Frame2 = Instance.new("Frame")

                Frame2.Name = "TreeContainer"
                Frame2.AutomaticSize = Enum.AutomaticSize.Y
                Frame2.Size = UDim2.fromScale(1, 0)
                Frame2.BackgroundTransparency = 1
                Frame2.BorderSizePixel = 0
                Frame2.LayoutOrder = 1
                Frame2.Visible = false
                widgets.UIListLayout(Frame2, Enum.FillDirection.Vertical, UDim.new(0, Iris._config.ItemSpacing.Y))
                widgets.UIPadding(Frame2, Vector2.zero).PaddingTop = UDim.new(0, Iris._config.ItemSpacing.Y)
                Frame2.Parent = Frame

                local Frame3 = Instance.new("Frame")

                Frame3.Name = "Header"
                Frame3.AutomaticSize = Enum.AutomaticSize.Y
                Frame3.Size = UDim2.fromScale(1, 0)
                Frame3.BackgroundTransparency = 1
                Frame3.BorderSizePixel = 0
                Frame3.Parent = Frame

                local TextButton = Instance.new("TextButton")

                TextButton.Name = "Button"
                TextButton.BackgroundTransparency = 1
                TextButton.BorderSizePixel = 0
                TextButton.Text = ""
                TextButton.AutoButtonColor = false
                widgets.applyInteractionHighlights("Background", TextButton, Frame3, {
                    Transparency = 1,
                    Color = Color3.fromRGB(0, 0, 0),
                    HoveredColor = Iris._config.HeaderHoveredColor,
                    HoveredTransparency = Iris._config.HeaderHoveredTransparency,
                    ActiveColor = Iris._config.HeaderActiveColor,
                    ActiveTransparency = Iris._config.HeaderActiveTransparency
                })
                widgets.UIPadding(TextButton, Vector2.zero).PaddingLeft = UDim.new(0, Iris._config.FramePadding.X)
                widgets.UIListLayout(
                    TextButton,
                    Enum.FillDirection.Horizontal,
                    UDim.new(0, Iris._config.FramePadding.X)
                ).VerticalAlignment = Enum.VerticalAlignment.Center
                TextButton.Parent = Frame3

                local ImageLabel = Instance.new("ImageLabel")

                ImageLabel.Name = "Arrow"
                ImageLabel.Size = UDim2.fromOffset(Iris._config.TextSize, (math.floor(Iris._config.TextSize * 0.7)))
                ImageLabel.BackgroundTransparency = 1
                ImageLabel.BorderSizePixel = 0
                ImageLabel.ImageColor3 = Iris._config.TextColor
                ImageLabel.ImageTransparency = Iris._config.TextTransparency
                ImageLabel.ScaleType = Enum.ScaleType.Fit
                ImageLabel.Parent = TextButton

                local TextLabel = Instance.new("TextLabel")

                TextLabel.Name = "TextLabel"
                TextLabel.AutomaticSize = Enum.AutomaticSize.XY
                TextLabel.Size = UDim2.fromOffset(0, 0)
                TextLabel.BackgroundTransparency = 1
                TextLabel.BorderSizePixel = 0
                widgets.UIPadding(TextLabel, Vector2.zero).PaddingRight = UDim.new(0, 21)
                widgets.applyTextStyle(TextLabel)
                TextLabel.Parent = TextButton
                widgets.applyButtonClick(TextButton, function()
                    thisWidget.state.isUncollapsed:set(not thisWidget.state.isUncollapsed.value)
                end)
                thisWidget.ChildContainer = Frame2

                return Frame
            end,
            Update = function(thisWidget)
                local Instance = thisWidget.Instance
                local ChildContainer = thisWidget.ChildContainer
                local Button = Instance.Header.Button
                local TextLabel = Button.TextLabel
                local UIPadding = ChildContainer.UIPadding

                TextLabel.Text = thisWidget.arguments.Text or "Tree"

                if thisWidget.arguments.SpanAvailWidth then
                    Button.AutomaticSize = Enum.AutomaticSize.Y
                    Button.Size = UDim2.fromScale(1, 0)
                else
                    Button.AutomaticSize = Enum.AutomaticSize.XY
                    Button.Size = UDim2.fromScale(0, 0)
                end

                if thisWidget.arguments.NoIndent then
                    UIPadding.PaddingLeft = UDim.new(0, 0)
                else
                    UIPadding.PaddingLeft = UDim.new(0, Iris._config.IndentSpacing)
                end
            end
        })
    )
    Iris.WidgetConstructor(
        "CollapsingHeader",
        widgets.extend(t1, {
            Args = {
                Text = 1,
                DefaultOpen = 2
            },
            Generate = function(thisWidget)
                local Frame = Instance.new("Frame")

                Frame.Name = "Iris_CollapsingHeader"
                Frame.AutomaticSize = Enum.AutomaticSize.Y
                Frame.Size = UDim2.new(Iris._config.ItemWidth, UDim.new(0, 0))
                Frame.BackgroundTransparency = 1
                Frame.BorderSizePixel = 0
                widgets.UIListLayout(Frame, Enum.FillDirection.Vertical, UDim.new(0, 0))

                local Frame2 = Instance.new("Frame")

                Frame2.Name = "CollapsingHeaderContainer"
                Frame2.AutomaticSize = Enum.AutomaticSize.Y
                Frame2.Size = UDim2.fromScale(1, 0)
                Frame2.BackgroundTransparency = 1
                Frame2.BorderSizePixel = 0
                Frame2.LayoutOrder = 1
                Frame2.Visible = false
                widgets.UIListLayout(Frame2, Enum.FillDirection.Vertical, UDim.new(0, Iris._config.ItemSpacing.Y))
                widgets.UIPadding(Frame2, Vector2.zero).PaddingTop = UDim.new(0, Iris._config.ItemSpacing.Y)
                Frame2.Parent = Frame

                local Frame3 = Instance.new("Frame")

                Frame3.Name = "Header"
                Frame3.AutomaticSize = Enum.AutomaticSize.Y
                Frame3.Size = UDim2.fromScale(1, 0)
                Frame3.BackgroundTransparency = 1
                Frame3.BorderSizePixel = 0
                Frame3.Parent = Frame

                local TextButton = Instance.new("TextButton")

                TextButton.Name = "Button"
                TextButton.AutomaticSize = Enum.AutomaticSize.Y
                TextButton.Size = UDim2.fromScale(1, 0)
                TextButton.BackgroundColor3 = Iris._config.HeaderColor
                TextButton.BackgroundTransparency = Iris._config.HeaderTransparency
                TextButton.BorderSizePixel = 0
                TextButton.Text = ""
                TextButton.AutoButtonColor = false
                TextButton.ClipsDescendants = true
                widgets.UIPadding(TextButton, Iris._config.FramePadding)
                widgets.applyFrameStyle(TextButton, true)
                widgets.UIListLayout(
                    TextButton,
                    Enum.FillDirection.Horizontal,
                    UDim.new(0, 2 * Iris._config.FramePadding.X)
                ).VerticalAlignment = Enum.VerticalAlignment.Center
                widgets.applyInteractionHighlights("Background", TextButton, TextButton, {
                    Color = Iris._config.HeaderColor,
                    Transparency = Iris._config.HeaderTransparency,
                    HoveredColor = Iris._config.HeaderHoveredColor,
                    HoveredTransparency = Iris._config.HeaderHoveredTransparency,
                    ActiveColor = Iris._config.HeaderActiveColor,
                    ActiveTransparency = Iris._config.HeaderActiveTransparency
                })
                TextButton.Parent = Frame3

                local ImageLabel = Instance.new("ImageLabel")

                ImageLabel.Name = "Arrow"
                ImageLabel.AutomaticSize = Enum.AutomaticSize.Y
                ImageLabel.Size = UDim2.fromOffset(Iris._config.TextSize, (math.ceil(Iris._config.TextSize * 0.8)))
                ImageLabel.BackgroundTransparency = 1
                ImageLabel.BorderSizePixel = 0
                ImageLabel.ImageColor3 = Iris._config.TextColor
                ImageLabel.ImageTransparency = Iris._config.TextTransparency
                ImageLabel.ScaleType = Enum.ScaleType.Fit
                ImageLabel.Parent = TextButton

                local TextLabel = Instance.new("TextLabel")

                TextLabel.Name = "TextLabel"
                TextLabel.AutomaticSize = Enum.AutomaticSize.XY
                TextLabel.Size = UDim2.fromOffset(0, 0)
                TextLabel.BackgroundTransparency = 1
                TextLabel.BorderSizePixel = 0
                widgets.UIPadding(TextLabel, Vector2.zero).PaddingRight = UDim.new(0, 21)
                widgets.applyTextStyle(TextLabel)
                TextLabel.Parent = TextButton
                widgets.applyButtonClick(TextButton, function()
                    thisWidget.state.isUncollapsed:set(not thisWidget.state.isUncollapsed.value)
                end)
                thisWidget.ChildContainer = Frame2

                return Frame
            end,
            Update = function(thisWidget)
                thisWidget.Instance.Header.Button.TextLabel.Text = thisWidget.arguments.Text or "Collapsing Header"
            end
        })
    )
end
