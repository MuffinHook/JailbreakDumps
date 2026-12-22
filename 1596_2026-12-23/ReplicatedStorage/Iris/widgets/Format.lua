require(script.Parent.Parent.Types)

return function(Iris, p1)
    Iris.WidgetConstructor("Separator", {
        hasState = false,
        hasChildren = false,
        Args = {},
        Events = {},
        Generate = function(thisWidget)
            local Frame = Instance.new("Frame")

            Frame.Name = "Iris_Separator"

            if thisWidget.parentWidget.type == "SameLine" then
                Frame.Size = UDim2.new(0, 1, Iris._config.ItemWidth.Scale, Iris._config.ItemWidth.Offset)
            else
                Frame.Size = UDim2.new(Iris._config.ItemWidth.Scale, Iris._config.ItemWidth.Offset, 0, 1)
            end

            Frame.BackgroundColor3 = Iris._config.SeparatorColor
            Frame.BackgroundTransparency = Iris._config.SeparatorTransparency
            Frame.BorderSizePixel = 0
            p1.UIListLayout(Frame, Enum.FillDirection.Vertical, UDim.new(0, 0))

            return Frame
        end,
        Update = function(_)
        end,
        Discard = function(thisWidget)
            thisWidget.Instance:Destroy()
        end
    })
    Iris.WidgetConstructor("Indent", {
        hasState = false,
        hasChildren = true,
        Args = {
            Width = 1
        },
        Events = {},
        Generate = function(_)
            local Frame = Instance.new("Frame")

            Frame.Name = "Iris_Indent"
            Frame.AutomaticSize = Enum.AutomaticSize.Y
            Frame.Size = UDim2.new(Iris._config.ItemWidth, UDim.new())
            Frame.BackgroundTransparency = 1
            Frame.BorderSizePixel = 0
            p1.UIListLayout(Frame, Enum.FillDirection.Vertical, UDim.new(0, Iris._config.ItemSpacing.Y))
            p1.UIPadding(Frame, Vector2.zero)

            return Frame
        end,
        Update = function(thisWidget)
            local UIPadding = thisWidget.Instance.UIPadding
            local v1 = if thisWidget.arguments.Width then thisWidget.arguments.Width else Iris._config.IndentSpacing

            UIPadding.PaddingLeft = UDim.new(0, v1)
        end,
        ChildAdded = function(thisWidget, _)
            return thisWidget.Instance
        end,
        Discard = function(thisWidget)
            thisWidget.Instance:Destroy()
        end
    })
    Iris.WidgetConstructor("SameLine", {
        hasState = false,
        hasChildren = true,
        Args = {
            Width = 1,
            VerticalAlignment = 2,
            HorizontalAlignment = 3
        },
        Events = {},
        Generate = function(_)
            local Frame = Instance.new("Frame")

            Frame.Name = "Iris_SameLine"
            Frame.AutomaticSize = Enum.AutomaticSize.Y
            Frame.Size = UDim2.new(Iris._config.ItemWidth, UDim.new())
            Frame.BackgroundTransparency = 1
            Frame.BorderSizePixel = 0
            p1.UIListLayout(Frame, Enum.FillDirection.Horizontal, UDim.new(0, 0))

            return Frame
        end,
        Update = function(thisWidget)
            local UIListLayout = thisWidget.Instance.UIListLayout
            local v2 = if thisWidget.arguments.Width then thisWidget.arguments.Width else Iris._config.ItemSpacing.X

            UIListLayout.Padding = UDim.new(0, v2)

            if thisWidget.arguments.VerticalAlignment then
                UIListLayout.VerticalAlignment = thisWidget.arguments.VerticalAlignment
            else
                UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
            end

            if thisWidget.arguments.HorizontalAlignment then
                UIListLayout.HorizontalAlignment = thisWidget.arguments.HorizontalAlignment
            else
                UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
            end
        end,
        ChildAdded = function(thisWidget, _)
            return thisWidget.Instance
        end,
        Discard = function(thisWidget)
            thisWidget.Instance:Destroy()
        end
    })
    Iris.WidgetConstructor("Group", {
        hasState = false,
        hasChildren = true,
        Args = {},
        Events = {},
        Generate = function(_)
            local Frame = Instance.new("Frame")

            Frame.Name = "Iris_Group"
            Frame.AutomaticSize = Enum.AutomaticSize.XY
            Frame.Size = UDim2.fromOffset(0, 0)
            Frame.BackgroundTransparency = 1
            Frame.BorderSizePixel = 0
            Frame.ClipsDescendants = false
            p1.UIListLayout(Frame, Enum.FillDirection.Vertical, UDim.new(0, Iris._config.ItemSpacing.Y))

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
end
