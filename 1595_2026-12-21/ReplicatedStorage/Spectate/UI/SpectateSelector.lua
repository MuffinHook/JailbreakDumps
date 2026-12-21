local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PaddedContainer = require(ReplicatedStorage.EzUi.PaddedContainer)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local SpectateSelector = Roact.PureComponent:extend("SpectateSelector")

SpectateSelector.defaultProps = {
    title = "N/A",
    size = UDim2.fromScale(1, 1),
    position = UDim2.fromScale(0.5, 0.5)
}

function SpectateSelector.render(self)
    return createElement("Frame", {
        BackgroundTransparency = 0.8,
        BackgroundColor3 = Color3.new(0, 0, 0),
        Size = self.props.size,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = self.props.position
    }, {
        Corner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = 8
        }),
        PaddedContainer = createElement(PaddedContainer, {
            backgroundTransparency = 1,
            aspectRatio = 8,
            verticalPaddingRatio = 16,
            paddingNone = true
        }, {
            Left = createElement(PaddedContainer, {
                backgroundTransparency = 1,
                paddingRight = 0.5,
                size = UDim2.fromScale(0.125, 1),
                position = UDim2.fromScale(0, 0)
            }, {
                Button = createElement("TextButton", {
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(192, 122, 255),
                    Size = UDim2.fromScale(1, 1),
                    Font = Enum.Font.FredokaOne,
                    TextScaled = true,
                    Text = "<",
                    Selectable = true,
                    [Roact.Event.Activated] = self.props.onClickPrev
                }, {
                    Corner = createElement("UICorner", {
                        CornerRadius = UDim.new(0, 4)
                    })
                })
            }),
            Name = createElement(PaddedContainer, {
                backgroundTransparency = 0,
                paddingLeft = 0.5,
                paddingRight = 0.5,
                backgroundColor = Color3.new(0.2, 0.2, 0.2),
                size = UDim2.fromScale(0.75, 1),
                position = UDim2.fromScale(0.125, 0)
            }, {
                Corner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 4)
                }),
                Title = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    TextScaled = true,
                    Size = UDim2.new(1, 0, 1.25, 0),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Text = self.props.title,
                    Font = Enum.Font.FredokaOne,
                    TextColor3 = Color3.new(1, 1, 1)
                })
            }),
            Right = createElement(PaddedContainer, {
                backgroundTransparency = 1,
                paddingLeft = 0.5,
                size = UDim2.fromScale(0.125, 1),
                position = UDim2.fromScale(0.875, 0)
            }, {
                Button = createElement("TextButton", {
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(192, 122, 255),
                    Size = UDim2.fromScale(1, 1),
                    Font = Enum.Font.FredokaOne,
                    TextScaled = true,
                    Text = ">",
                    Selectable = true,
                    [Roact.Event.Activated] = self.props.onClickNext
                }, {
                    Corner = createElement("UICorner", {
                        CornerRadius = UDim.new(0, 4)
                    })
                })
            })
        })
    })
end

return SpectateSelector
