require(script.Parent.Parent.Types)

return function(Iris, widgets)
    local abstractButton = {
        hasState = false,
        hasChildren = false,
        Args = {
            Text = 1,
            Size = 2
        },
        Events = {
            clicked = widgets.EVENTS.click(function(thisWidget)
                return thisWidget.Instance
            end),
            rightClicked = widgets.EVENTS.rightClick(function(thisWidget)
                return thisWidget.Instance
            end),
            doubleClicked = widgets.EVENTS.doubleClick(function(thisWidget)
                return thisWidget.Instance
            end),
            ctrlClicked = widgets.EVENTS.ctrlClick(function(thisWidget)
                return thisWidget.Instance
            end),
            hovered = widgets.EVENTS.hover(function(thisWidget)
                return thisWidget.Instance
            end)
        },
        Generate = function(_)
            local TextButton = Instance.new("TextButton")

            TextButton.AutomaticSize = Enum.AutomaticSize.XY
            TextButton.Size = UDim2.fromOffset(0, 0)
            TextButton.BackgroundColor3 = Iris._config.ButtonColor
            TextButton.BackgroundTransparency = Iris._config.ButtonTransparency
            TextButton.AutoButtonColor = false
            widgets.applyTextStyle(TextButton)
            TextButton.TextXAlignment = Enum.TextXAlignment.Center
            widgets.applyFrameStyle(TextButton)
            widgets.applyInteractionHighlights("Background", TextButton, TextButton, {
                Color = Iris._config.ButtonColor,
                Transparency = Iris._config.ButtonTransparency,
                HoveredColor = Iris._config.ButtonHoveredColor,
                HoveredTransparency = Iris._config.ButtonHoveredTransparency,
                ActiveColor = Iris._config.ButtonActiveColor,
                ActiveTransparency = Iris._config.ButtonActiveTransparency
            })

            return TextButton
        end,
        Update = function(thisWidget)
            local Instance = thisWidget.Instance

            Instance.Text = thisWidget.arguments.Text or "Button"
            Instance.Size = thisWidget.arguments.Size or UDim2.fromOffset(0, 0)
        end,
        Discard = function(thisWidget)
            thisWidget.Instance:Destroy()
        end
    }

    widgets.abstractButton = abstractButton
    Iris.WidgetConstructor(
        "Button",
        widgets.extend(abstractButton, {
            Generate = function(thisWidget)
                local v1 = abstractButton.Generate(thisWidget)

                v1.Name = "Iris_Button"

                return v1
            end
        })
    )
    Iris.WidgetConstructor(
        "SmallButton",
        widgets.extend(abstractButton, {
            Generate = function(thisWidget)
                local v2 = abstractButton.Generate(thisWidget)

                v2.Name = "Iris_SmallButton"

                local UIPadding = v2.UIPadding

                UIPadding.PaddingLeft = UDim.new(0, 2)
                UIPadding.PaddingRight = UDim.new(0, 2)
                UIPadding.PaddingTop = UDim.new(0, 0)
                UIPadding.PaddingBottom = UDim.new(0, 0)

                return v2
            end
        })
    )
end
