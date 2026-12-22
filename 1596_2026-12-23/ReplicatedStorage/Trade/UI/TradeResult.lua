local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local createElement = Roact.createElement
local TradeResult = Roact.PureComponent:extend("TradeResult")

TradeResult.defaultProps = {
    size = UDim2.new(1, 0, 1, 0),
    position = UDim2.new(0, 0, 0, 0),
    anchorPoint = Vector2.new()
}

function TradeResult.init(_)
end

function TradeResult.render(self)
    local tradeResult = self.props.tradeResult

    if not tradeResult then
        return
    end

    local success = tradeResult.success
    local body = tradeResult.body
    local title = tradeResult.title

    return createElement("Frame", {
        BackgroundTransparency = 0,
        Size = self.props.size,
        Position = self.props.position,
        AnchorPoint = self.props.anchorPoint,
        BackgroundColor3 = Color3.new(1, 1, 1)
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 8)
        }),
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = 3
        }),
        Title = createElement("Frame", {
            BackgroundTransparency = 1,
            BackgroundColor3 = Color3.new(1, 0, 0),
            Size = UDim2.new(1, 0, 0.5, 0),
            Position = UDim2.new(0, 0, 0, 0)
        }, {
            Text = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 1,
                TextScaled = true,
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                TextColor3 = success and Color3.fromRGB(53, 171, 84) or Color3.fromRGB(237, 66, 69),
                Text = title,
                TextXAlignment = Enum.TextXAlignment.Center,
                Font = Enum.Font.Bangers
            })
        }),
        Desc = createElement("Frame", {
            BackgroundTransparency = 1,
            BackgroundColor3 = Color3.new(1, 0, 0),
            Size = UDim2.new(1, 0, 0.5, 0),
            Position = UDim2.new(0, 0, 0.5, 0)
        }, {
            Text = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 1,
                TextScaled = true,
                Size = UDim2.new(0.8, 0, 0.8, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                TextColor3 = Color3.new(0.1, 0.1, 0.1),
                Text = body,
                TextXAlignment = Enum.TextXAlignment.Center,
                Font = Enum.Font.Bangers
            })
        })
    })
end

function TradeResult.willUnmount(_)
end

return RoactRodux.connect(function(state, _)
    return {
        tradeResult = state.tradeResult
    }
end)(TradeResult)
