require(script.Parent.Parent.Types)

return function(Iris, widgets)
    Iris.WidgetConstructor("Text", {
        hasState = false,
        hasChildren = false,
        Args = {
            Text = 1,
            Wrapped = 2,
            Color = 3,
            RichText = 4
        },
        Events = {
            hovered = widgets.EVENTS.hover(function(thisWidget)
                return thisWidget.Instance
            end)
        },
        Generate = function(_)
            local TextLabel = Instance.new("TextLabel")

            TextLabel.Name = "Iris_Text"
            TextLabel.AutomaticSize = Enum.AutomaticSize.XY
            TextLabel.Size = UDim2.fromOffset(0, 0)
            TextLabel.BackgroundTransparency = 1
            TextLabel.BorderSizePixel = 0
            widgets.applyTextStyle(TextLabel)
            widgets.UIPadding(TextLabel, Vector2.new(0, 2))

            return TextLabel
        end,
        Update = function(thisWidget)
            local Instance = thisWidget.Instance

            if thisWidget.arguments.Text == nil then
                error("Text argument is required for Iris.Text().", 5)
            end

            if thisWidget.arguments.Wrapped ~= nil then
                Instance.TextWrapped = thisWidget.arguments.Wrapped
            else
                Instance.TextWrapped = Iris._config.TextWrapped
            end

            if thisWidget.arguments.Color then
                Instance.TextColor3 = thisWidget.arguments.Color
            else
                Instance.TextColor3 = Iris._config.TextColor
            end

            if thisWidget.arguments.RichText ~= nil then
                Instance.RichText = thisWidget.arguments.RichText
            else
                Instance.RichText = Iris._config.RichText
            end

            Instance.Text = thisWidget.arguments.Text
        end,
        Discard = function(thisWidget)
            thisWidget.Instance:Destroy()
        end
    })
    Iris.WidgetConstructor("SeparatorText", {
        hasState = false,
        hasChildren = false,
        Args = {
            Text = 1
        },
        Events = {
            hovered = widgets.EVENTS.hover(function(thisWidget)
                return thisWidget.Instance
            end)
        },
        Generate = function(_)
            local Frame = Instance.new("Frame")

            Frame.Name = "Iris_SeparatorText"
            Frame.AutomaticSize = Enum.AutomaticSize.Y
            Frame.Size = UDim2.new(Iris._config.ItemWidth, UDim.new())
            Frame.BackgroundTransparency = 1
            Frame.BorderSizePixel = 0
            Frame.ClipsDescendants = true
            widgets.UIPadding(Frame, Vector2.new(0, Iris._config.SeparatorTextPadding.Y))
            widgets.UIListLayout(Frame, Enum.FillDirection.Horizontal, UDim.new(0, Iris._config.ItemSpacing.X))
            Frame.UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center

            local TextLabel = Instance.new("TextLabel")

            TextLabel.Name = "TextLabel"
            TextLabel.AutomaticSize = Enum.AutomaticSize.XY
            TextLabel.BackgroundTransparency = 1
            TextLabel.BorderSizePixel = 0
            TextLabel.LayoutOrder = 1
            widgets.applyTextStyle(TextLabel)
            TextLabel.Parent = Frame

            local Frame2 = Instance.new("Frame")

            Frame2.Name = "Left"
            Frame2.AnchorPoint = Vector2.new(1, 0.5)
            Frame2.Size = UDim2.fromOffset(
                Iris._config.SeparatorTextPadding.X - Iris._config.ItemSpacing.X,
                Iris._config.SeparatorTextBorderSize
            )
            Frame2.BackgroundColor3 = Iris._config.SeparatorColor
            Frame2.BackgroundTransparency = Iris._config.SeparatorTransparency
            Frame2.BorderSizePixel = 0
            Frame2.Parent = Frame

            local Frame3 = Instance.new("Frame")

            Frame3.Name = "Right"
            Frame3.AnchorPoint = Vector2.new(1, 0.5)
            Frame3.Size = UDim2.new(1, 0, 0, Iris._config.SeparatorTextBorderSize)
            Frame3.BackgroundColor3 = Iris._config.SeparatorColor
            Frame3.BackgroundTransparency = Iris._config.SeparatorTransparency
            Frame3.BorderSizePixel = 0
            Frame3.LayoutOrder = 2
            Frame3.Parent = Frame

            return Frame
        end,
        Update = function(thisWidget)
            local TextLabel = thisWidget.Instance.TextLabel

            if thisWidget.arguments.Text == nil then
                error("Text argument is required for Iris.SeparatorText().", 5)
            end

            TextLabel.Text = thisWidget.arguments.Text
        end,
        Discard = function(thisWidget)
            thisWidget.Instance:Destroy()
        end
    })
end
