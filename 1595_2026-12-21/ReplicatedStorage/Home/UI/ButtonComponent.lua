local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local ColorUtils = require(ReplicatedStorage.Std.ColorUtils)
local createElement = Roact.createElement

local function buttonComponent(props)
    local cornerRadius = props.cornerRadius

    return createElement("TextButton", {
        BackgroundColor3 = props.backgroundColor,
        Size = props.size,
        Position = props.position,
        AnchorPoint = props.anchorPoint,
        Text = "",
        Selectable = true,
        [Roact.Event.Activated] = props.onClick
    }, {
        Corner = cornerRadius and createElement("UICorner", {
            CornerRadius = cornerRadius
        }),
        Title = createElement("TextLabel", {
            BackgroundTransparency = 1,
            LineHeight = 1,
            TextScaled = true,
            Size = UDim2.fromScale(1, 1),
            Text = props.title,
            Font = Enum.Font.Bangers,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextColor3 = ColorUtils.saturateBy(props.backgroundColor, -0.7)
        }, {
            Stroke = createElement("UIStroke", {
                Thickness = 1,
                Color = Color3.new(0, 0, 0)
            })
        })
    })
end

return buttonComponent
