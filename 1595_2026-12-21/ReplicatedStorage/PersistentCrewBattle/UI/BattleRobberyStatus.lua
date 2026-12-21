local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ColorUtils = require(ReplicatedStorage.Std.ColorUtils)
local RobberyConsts = require(ReplicatedStorage.Robbery.RobberyConsts)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local color = Color3.fromRGB(127, 249, 82)
local BattleRobberyStatus = Roact.PureComponent:extend("BattleRobberyStatus")

function BattleRobberyStatus.render(self)
    local rowIndex = self.props.rowIndex

    return createElement("Frame", {
        BorderSizePixel = 0,
        BackgroundColor3 = if self.props.robberyCompleted then ColorUtils.brightenBy(color, -0.1) else self.props.backgroundColor,
        Size = UDim2.new(1, 0, 0.6666666666666666, 0),
        AnchorPoint = Vector2.new(0, 0),
        Position = UDim2.new(0, 0, 0.6666666666666666 * (rowIndex - 1) + 1, 2.6666666666666665 * rowIndex)
    }, {
        UICorners = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        TitleContainer = createElement("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0.8, 0, 1, 0)
        }, {
            Text = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 1,
                TextScaled = true,
                Size = UDim2.new(0.95, 0, 0.9, 0),
                Position = UDim2.new(1, 0, 0.5, 0),
                AnchorPoint = Vector2.new(1, 0.5),
                Font = Enum.Font.FredokaOne,
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = RobberyConsts.PRETTY_NAME[self.props.robberyType],
                TextColor3 = ColorUtils.brightenBy(self.props.backgroundColor, -0.75)
            })
        }),
        StatusContainer = createElement("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0.2, 0, 1, 0),
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, 0, 0, 0)
        }, {
            Status = createElement("Frame", {
                BackgroundTransparency = 0,
                BackgroundColor3 = if self.props.robberyCompleted then color else ColorUtils.brightenBy(self.props.backgroundColor, -0.8),
                Size = UDim2.fromScale(0.75, 0.75),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5)
            }, {
                UICorners = createElement("UICorner", {
                    CornerRadius = UDim.new(1, 0)
                }),
                AspectRatio = createElement("UIAspectRatioConstraint", {
                    AspectRatio = 3
                })
            })
        })
    })
end

return BattleRobberyStatus
