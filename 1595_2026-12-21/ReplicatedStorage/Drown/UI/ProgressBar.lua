local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PaddedContainer = require(ReplicatedStorage.EzUi.PaddedContainer)
local Roact = require(ReplicatedStorage.Roact)
require(ReplicatedStorage.Std.ColorUtils)
local createElement = Roact.createElement
local ProgressBar = Roact.PureComponent:extend("ProgressBar")

ProgressBar.defaultProps = {
    aspectRatio = 19,
    verticalPaddingRatio = 4.266666666666667,
    text = "",
    textStrokeThickness = 1,
    barStrokeThickness = 3,
    progress = 0.4,
    size = UDim2.fromScale(1, 0.3),
    position = UDim2.fromScale(0, 0),
    barStrokeColor = Color3.new(0, 0, 0),
    unfilledColor = Color3.new(0, 0, 0),
    filledColor = Color3.new(0.47451, 0.760784, 0.309804)
}

function ProgressBar.render(self)
    local unfilledColor = self.props.unfilledColor
    local filledColor = self.props.filledColor
    local progress = self.props.progress

    if progress > 1 then
        warn("Passed larger progress than max:", progress)
        progress = 1
    elseif progress < 0 then
        warn("Passed negative progress:", progress)
        progress = 0
    end

    local textStrokeThickness = self.props.textStrokeThickness
    local barStrokeThickness = self.props.barStrokeThickness
    local text = self.props.text
    local children = {
        TotalCurrency = createElement(PaddedContainer, {
            backgroundTransparency = 0,
            paddingNone = true,
            backgroundColor = unfilledColor,
            aspectRatio = self.props.aspectRatio,
            verticalPaddingRatio = self.props.verticalPaddingRatio,
            size = UDim2.fromScale(1, 1),
            position = UDim2.fromScale(0, 0),
            anchorPoint = self.props.anchorPoint
        }, {
            Stroke = createElement("UIStroke", {
                Thickness = barStrokeThickness,
                Color = self.props.barStrokeColor
            }),
            Corner = createElement("UICorner", {
                CornerRadius = UDim.new(1, 0)
            }),
            CurrCurrency = createElement(PaddedContainer, {
                size = UDim2.fromScale(progress, 1),
                position = UDim2.fromScale(0, 0),
                paddingNone = true,
                backgroundColor = filledColor,
                [Roact.Ref] = self.props.currCurrencyRef
            }, {
                Corner = createElement("UICorner", {
                    CornerRadius = UDim.new(1, 0)
                })
            }),
            ReasonText = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 1,
                TextScaled = true,
                ZIndex = 3,
                Size = UDim2.fromScale(1, 1),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Font = Enum.Font.GothamBlack,
                TextXAlignment = Enum.TextXAlignment.Center,
                Text = text,
                TextColor3 = Color3.new(1, 1, 1)
            }, {
                Stroke = createElement("UIStroke", {
                    Thickness = textStrokeThickness,
                    Color = Color3.new(0, 0, 0)
                })
            })
        })
    }

    return createElement("Frame", {
        BackgroundTransparency = 1,
        Size = self.props.size,
        Position = self.props.position
    }, children)
end

return ProgressBar
