require(script.Parent.Parent.Types)

return function(Iris, widgets)
    Iris.WidgetConstructor("Checkbox", {
        hasState = true,
        hasChildren = false,
        Args = {
            Text = 1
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

            TextButton.Name = "Iris_Checkbox"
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

            local v1 = Iris._config.TextSize + 2 * Iris._config.FramePadding.Y
            local Frame = Instance.new("Frame")

            Frame.Name = "Box"
            Frame.Size = UDim2.fromOffset(v1, v1)
            Frame.BackgroundColor3 = Iris._config.FrameBgColor
            Frame.BackgroundTransparency = Iris._config.FrameBgTransparency
            widgets.applyFrameStyle(Frame, true)
            widgets.UIPadding(Frame, Vector2.new(math.floor(v1 / 10), (math.floor(v1 / 10))))
            widgets.applyInteractionHighlights("Background", TextButton, Frame, {
                Color = Iris._config.FrameBgColor,
                Transparency = Iris._config.FrameBgTransparency,
                HoveredColor = Iris._config.FrameBgHoveredColor,
                HoveredTransparency = Iris._config.FrameBgHoveredTransparency,
                ActiveColor = Iris._config.FrameBgActiveColor,
                ActiveTransparency = Iris._config.FrameBgActiveTransparency
            })
            Frame.Parent = TextButton

            local ImageLabel = Instance.new("ImageLabel")

            ImageLabel.Name = "Checkmark"
            ImageLabel.Size = UDim2.fromScale(1, 1)
            ImageLabel.BackgroundTransparency = 1
            ImageLabel.Image = widgets.ICONS.CHECK_MARK
            ImageLabel.ImageColor3 = Iris._config.CheckMarkColor
            ImageLabel.ImageTransparency = 1
            ImageLabel.ScaleType = Enum.ScaleType.Fit
            ImageLabel.Parent = Frame
            widgets.applyButtonClick(TextButton, function()
                thisWidget.state.isChecked:set(not thisWidget.state.isChecked.value)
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
        GenerateState = function(thisWidget)
            if thisWidget.state.isChecked == nil then
                thisWidget.state.isChecked = Iris._widgetState(thisWidget, "checked", false)
            end
        end,
        Update = function(thisWidget)
            thisWidget.Instance.TextLabel.Text = thisWidget.arguments.Text or "Checkbox"
        end,
        UpdateState = function(thisWidget)
            local Checkmark = thisWidget.Instance.Box.Checkmark

            if thisWidget.state.isChecked.value then
                Checkmark.ImageTransparency = Iris._config.CheckMarkTransparency
                thisWidget.lastCheckedTick = Iris._cycleTick + 1
            else
                Checkmark.ImageTransparency = 1
                thisWidget.lastUncheckedTick = Iris._cycleTick + 1
            end
        end,
        Discard = function(thisWidget)
            thisWidget.Instance:Destroy()
            widgets.discardState(thisWidget)
        end
    })
end
