local ReplicatedStorage = game:GetService("ReplicatedStorage")
local String = require(ReplicatedStorage.Std.String)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local CashBar = Roact.PureComponent:extend("CashBar")

CashBar.defaultProps = {
    cash = 0
}

function CashBar.render(self)
    local mainRatio = self.props.mainRatio or self.props.aspectRatio

    return createElement("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0)
    }, {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = mainRatio * 5 / 9
        }),
        Left = createElement("Frame", {
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(134, 195, 81),
            Position = UDim2.new(0, 0, 0, 0),
            Size = UDim2.new(0.75, 0, 1, 0)
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0.2, 0)
            })
        }),
        Right = createElement("Frame", {
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(134, 195, 81),
            Position = UDim2.new(0.25, 0, 0, 0),
            Size = UDim2.new(0.75, 0, 1, 0)
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(1, 0)
            })
        }),
        Title = createElement("TextLabel", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            LineHeight = 0.7,
            TextScaled = true,
            ZIndex = 4,
            Size = UDim2.new(0.7, 0, 0.5, 0),
            Position = UDim2.new(0.25 / (mainRatio * 5 / 7), 0, 0.5, 0),
            AnchorPoint = Vector2.new(0, 0.5),
            Text = ("YOUR CASH: $%s"):format(String.comma(self.props.cash)),
            Font = Enum.Font.LuckiestGuy,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Color3.new(0, 0, 0)
        }),
        BuyCash = createElement("TextButton", {
            Text = "",
            BackgroundColor3 = Color3.new(0.1, 0.1, 0.1),
            Size = UDim2.new(1, 0, 0.8, 0),
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1 - 0.12499999999999997 / (mainRatio * 5 / 7), 0, 0.5, 0),
            ZIndex = 5,
            [Roact.Event.Activated] = self.props.promptCashPurchase
        }, {
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = 5.5
            }),
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(1, 0)
            }),
            Title = createElement("TextLabel", {
                BackgroundTransparency = 1,
                Text = "BUY CASH?",
                LineHeight = 0.7,
                TextScaled = true,
                ZIndex = 4,
                Size = UDim2.new(0.8, 0, 0.8, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Font = Enum.Font.LuckiestGuy,
                TextColor3 = Color3.new(1, 1, 1)
            })
        })
    })
end

return CashBar
