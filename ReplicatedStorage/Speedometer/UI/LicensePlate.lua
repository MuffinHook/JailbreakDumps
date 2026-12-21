local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local LicensePlate = Roact.PureComponent:extend("LicensePlate")

LicensePlate.defaultProps = {
    text = "JAILBRK"
}

function LicensePlate.init(self)
    self.boxRef = Roact.createRef()
end

function LicensePlate.render(self)
    return createElement("Frame", {
        BackgroundTransparency = 0.6666666666666666,
        BackgroundColor3 = Color3.new(0.2, 0.2, 0.2),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = self.props.size,
        Position = self.props.position
    }, {
        Close = nil,
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = 3
        }),
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0.125, 0)
        }),
        UIStroke = createElement("UIStroke", {
            Thickness = 3,
            Color = Color3.new(1, 1, 1)
        }),
        Input = createElement("Frame", {
            BackgroundTransparency = 0.6666666666666666,
            BackgroundColor3 = Color3.new(0.1, 0.1, 0.1),
            Size = UDim2.new(0.8, 0, 0.3333333333333333, 0),
            Position = UDim2.new(0.5, 0, 0.3333333333333333, 0),
            AnchorPoint = Vector2.new(0.5, 0.5)
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0.125, 0)
            }),
            UIStroke = createElement("UIStroke", {
                Thickness = 3,
                Color = Color3.new(1, 1, 1)
            }),
            Box = createElement("TextBox", {
                Size = UDim2.new(0.9, 0, 0.8, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.6, 0),
                BackgroundTransparency = 1,
                TextScaled = true,
                Font = Enum.Font.LuckiestGuy,
                TextColor3 = Color3.new(1, 1, 1),
                PlaceholderText = self.props.text .. "...",
                Text = "",
                [Roact.Ref] = self.boxRef,
                [Roact.Change.Text] = function(p3)
                    p3.Text = p3.Text:upper():gsub("[^%w%s]", ""):sub(1, 7)
                end
            })
        }),
        Apply = createElement("TextButton", {
            BackgroundTransparency = 0.3333333333333333,
            BackgroundColor3 = Color3.new(0.1, 0.1, 0.1),
            Size = UDim2.new(0.4, 0, 0.2333333333333333, 0),
            Position = UDim2.new(0.5, 0, 0.7666666666666666, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Text = "",
            [Roact.Event.MouseButton1Down] = function()
                if self.props.onClickApply then
                    self.props.onClickApply(self.boxRef:getValue().Text)
                end
            end
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0.125, 0)
            }),
            UIStroke = createElement("UIStroke", {
                Thickness = 3,
                Color = Color3.new(1, 1, 1),
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            }),
            Title = createElement("TextLabel", {
                BackgroundTransparency = 1,
                TextScaled = true,
                Text = "Apply",
                Size = UDim2.new(0.9, 0, 0.8, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.6, 0),
                Font = Enum.Font.LuckiestGuy,
                TextColor3 = Color3.new(1, 1, 1)
            })
        })
    })
end

return LicensePlate
