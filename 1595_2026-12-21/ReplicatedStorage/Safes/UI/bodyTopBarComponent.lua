local ReplicatedStorage = game:GetService("ReplicatedStorage")
local createElement = require(ReplicatedStorage.Roact).createElement

return function(props)
    return createElement("Frame", {
        BackgroundTransparency = 1,
        ZIndex = 3,
        Size = UDim2.new(1, 0, 0.1, 0)
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        Title = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            BackgroundColor3 = Color3.new(1, 0, 0),
            Size = UDim2.new(
                1 - 2 / props.verticalPaddingRatio / props.aspectRatio,
                0,
                0.8 - 2 / props.verticalPaddingRatio / 0.1,
                0
            ),
            Position = UDim2.new(
                1 / props.verticalPaddingRatio / props.aspectRatio,
                0,
                0.1 + 1 / props.verticalPaddingRatio / 0.1,
                0
            )
        }, {
            Text = createElement("TextLabel", {
                BackgroundTransparency = 1,
                Text = "Win one of these items:",
                LineHeight = 1,
                TextScaled = true,
                Size = UDim2.new(1, 0, 1.25, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                TextXAlignment = Enum.TextXAlignment.Left,
                Font = Enum.Font.Bangers,
                TextColor3 = Color3.new(1, 1, 1)
            })
        }),
        Line = createElement("Frame", {
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 1),
            Position = UDim2.new(0, 0, 1, -1),
            BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
        })
    })
end
