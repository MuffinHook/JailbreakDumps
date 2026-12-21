local EzUi = script:FindFirstAncestor("EzUi")
local Dictionary = require(script.Parent.Dictionary)
local Roact = require(EzUi.Parent.Roact)
local createElement = Roact.createElement
local Checkbox = Roact.Component:extend("Checkbox")

Checkbox.defaultProps = {
    disabled = false,
    size = UDim2.new(0.5, 0, 0.5, 0),
    backgroundColor = Color3.new(0.8, 0.8, 0.8),
    checkColor = Color3.new(0, 0, 0)
}

function Checkbox.render(self)
    return createElement("Frame", {
        Size = self.props.size,
        Position = self.props.position,
        LayoutOrder = self.props.layoutOrder,
        BackgroundColor3 = self.props.value and Color3.new(0, 0, 0) or Color3.new(0.1, 0.1, 0.1)
    }, {
        Corner = self.props.cornerRadius and createElement("UICorner", {
            CornerRadius = self.props.cornerRadius
        }),
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = 1,
            DominantAxis = Enum.DominantAxis.Height
        }),
        Checkbox = createElement(
            "TextButton",
            {
                AutoButtonColor = not self.props.disabled,
                Size = UDim2.fromScale(0.92, 0.92),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                LayoutOrder = self.props.layoutOrder,
                BackgroundColor3 = self.props.backgroundColor,
                Selectable = true,
                Text = "",
                [Roact.Event.Activated] = if not self.props.disabled then function()
                    if self.props.onChecked then
                        self.props.onChecked(not self.props.value)
                    end
                end else nil
            },
            Dictionary.merge(self.props[Roact.Children], {
                Check = createElement("ImageLabel", {
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    Image = "rbxassetid://8724615287",
                    Size = UDim2.new(1, 0, 1, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    ImageColor3 = self.props.checkColor,
                    Visible = self.props.value
                }),
                Corner = self.props.cornerRadius and createElement("UICorner", {
                    CornerRadius = self.props.cornerRadius
                })
            })
        )
    })
end

return Checkbox
