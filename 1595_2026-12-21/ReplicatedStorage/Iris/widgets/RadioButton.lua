require(script.Parent.Parent.Types)

return function(Iris, widgets)
    Iris.WidgetConstructor("RadioButton", {
        hasState = true,
        hasChildren = false,
        Args = {
            Text = 1,
            Index = 2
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
            hovered = widgets.EVENTS.hover(function(thisWidget)
                return thisWidget.Instance
            end)
        },
        Generate = function(thisWidget)
            local TextButton = Instance.new("TextButton")

            TextButton.Name = "Iris_RadioButton"
            TextButton.AutomaticSize = Enum.AutomaticSize.XY
            TextButton.Size = UDim2.fromOffset(0, 0)
            TextButton.BackgroundTransparency = 1
            TextButton.BorderSizePixel = 0
            TextButton.Text = ""
            TextButton.AutoButtonColor = false
            widgets.UIListLayout(
                TextButton,
                Enum.FillDirection.Horizontal,
                UDim.new(0, Iris._config.ItemInnerSpacing.X)
            ).VerticalAlignment = Enum.VerticalAlignment.Center

            local v1 = Iris._config.TextSize + 2 * (Iris._config.FramePadding.Y - 1)
            local Frame = Instance.new("Frame")

            Frame.Name = "Button"
            Frame.Size = UDim2.fromOffset(v1, v1)
            Frame.BackgroundColor3 = Iris._config.FrameBgColor
            Frame.BackgroundTransparency = Iris._config.FrameBgTransparency
            Frame.Parent = TextButton
            widgets.UICorner(Frame)
            widgets.UIPadding(
                Frame,
                Vector2.new(math.max(1, (math.floor(v1 / 5))), (math.max(1, (math.floor(v1 / 5)))))
            )

            local Frame2 = Instance.new("Frame")

            Frame2.Name = "Circle"
            Frame2.Size = UDim2.fromScale(1, 1)
            Frame2.BackgroundColor3 = Iris._config.CheckMarkColor
            Frame2.BackgroundTransparency = Iris._config.CheckMarkTransparency
            widgets.UICorner(Frame2)
            Frame2.Parent = Frame
            widgets.applyInteractionHighlights("Background", TextButton, Frame, {
                Color = Iris._config.FrameBgColor,
                Transparency = Iris._config.FrameBgTransparency,
                HoveredColor = Iris._config.FrameBgHoveredColor,
                HoveredTransparency = Iris._config.FrameBgHoveredTransparency,
                ActiveColor = Iris._config.FrameBgActiveColor,
                ActiveTransparency = Iris._config.FrameBgActiveTransparency
            })
            widgets.applyButtonClick(TextButton, function()
                thisWidget.state.index:set(thisWidget.arguments.Index)
            end)

            local TextLabel = Instance.new("TextLabel")

            TextLabel.Name = "TextLabel"
            TextLabel.AutomaticSize = Enum.AutomaticSize.XY
            TextLabel.BackgroundTransparency = 1
            TextLabel.BorderSizePixel = 0
            TextLabel.LayoutOrder = 1
            widgets.applyTextStyle(TextLabel)
            TextLabel.Parent = TextButton

            return TextButton
        end,
        Update = function(thisWidget)
            thisWidget.Instance.TextLabel.Text = thisWidget.arguments.Text or "Radio Button"

            if thisWidget.state then
                thisWidget.state.index.lastChangeTick = Iris._cycleTick
                Iris._widgets[thisWidget.type].UpdateState(thisWidget)
            end
        end,
        Discard = function(thisWidget)
            thisWidget.Instance:Destroy()
            widgets.discardState(thisWidget)
        end,
        GenerateState = function(thisWidget)
            if thisWidget.state.index == nil then
                thisWidget.state.index = Iris._widgetState(thisWidget, "index", thisWidget.arguments.Index)
            end
        end,
        UpdateState = function(thisWidget)
            local Circle = thisWidget.Instance.Button.Circle

            if thisWidget.state.index.value == thisWidget.arguments.Index then
                Circle.BackgroundTransparency = Iris._config.CheckMarkTransparency
                thisWidget.lastSelectedTick = Iris._cycleTick + 1
            else
                Circle.BackgroundTransparency = 1
                thisWidget.lastUnselectedTick = Iris._cycleTick + 1
            end
        end
    })
end
