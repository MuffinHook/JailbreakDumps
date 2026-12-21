local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local Format = require(ReplicatedStorage.Module.Format)
local Bounty = Roact.PureComponent:extend("Bounty")

Bounty.defaultProps = {
    size = UDim2.new(1, 0, 1, 0)
}

function Bounty.render(self)
    return createElement("Frame", {
        BackgroundTransparency = 1,
        Size = self.props.size,
        LayoutOrder = self.props.displayOrder,
        Visible = self.props.enabled
    }, {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = 5
        }),
        Label = createElement("TextLabel", {
            BackgroundTransparency = 1,
            TextScaled = true,
            FontFace = Font.fromName("Oswald", Enum.FontWeight.Bold),
            Text = ("Bounty: %s"):format(Format.Currency(self.props.amount)),
            TextColor3 = Color3.fromRGB(255, 0, 0),
            Size = UDim2.new(1, 0, 1, 0),
            Position = UDim2.new(0, 0, 0.15, 0)
        }, {
            UIStroke = createElement("UIStroke", {
                Thickness = 0.1,
                Color = Color3.fromRGB(47, 0, 0),
                StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
            })
        })
    })
end

return Bounty
