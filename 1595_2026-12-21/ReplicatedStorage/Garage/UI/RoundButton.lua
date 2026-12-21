local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ColorUtils = require(ReplicatedStorage.Std.ColorUtils)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local RoundButton = Roact.PureComponent:extend("RoundButton")

RoundButton.defaultProps = {
    disabled = false,
    size = UDim2.new(1, 0, 1, 0)
}

function RoundButton.render(self)
    local aspectRatio = self.props.aspectRatio

    return createElement("TextButton", {
        AutoButtonColor = not self.props.disabled,
        Text = "",
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        BackgroundColor3 = self.props.disabled and ColorUtils.brightenTo(self.props.color, 0.1) or self.props.color,
        Position = self.props.position,
        AnchorPoint = self.props.anchorPoint,
        Size = self.props.size,
        LayoutOrder = self.props.layoutOrder,
        [Roact.Event.Activated] = self.props.onClick
    }, {
        AspectRatio = self.props.aspectRatio ~= nil and createElement("UIAspectRatioConstraint", {
            AspectRatio = self.props.aspectRatio
        }),
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(1, 0)
        }),
        Title = createElement("TextLabel", {
            BackgroundTransparency = 1,
            LineHeight = 0.9,
            TextScaled = true,
            Size = UDim2.new(0.7, 0, 0.7, 0),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Text = self.props.title,
            Font = Enum.Font.Bangers,
            TextColor3 = Color3.new(1, 1, 1)
        }, {
            UIStroke = createElement("UIStroke", {
                Thickness = 1,
                Color = Color3.new(0, 0, 0)
            })
        }),
        Lock = self.props.locked ~= nil and createElement("ImageLabel", {
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            Size = UDim2.new(0.6 / aspectRatio, 0, 0.6, 0),
            Position = UDim2.new(0.2 / aspectRatio, 0, 0.2, 0),
            Image = if self.props.locked then "rbxassetid://8715708455" else "rbxassetid://8715708824"
        })
    })
end

return RoundButton
