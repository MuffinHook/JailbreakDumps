local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local SafeComponent = require(script.Parent.SafeComponent)
local RewardSpinnerConsts = require(ReplicatedStorage.RewardSpinner.RewardSpinnerConsts)

return function(props)
    local aspectRatio = props.aspectRatio
    local verticalPaddingRatio = props.verticalPaddingRatio
    local numbersChildren = {}
    local count = #RewardSpinnerConsts.RARITIES

    numbersChildren.ListLayout = createElement("UIListLayout", {
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        FillDirection = Enum.FillDirection.Vertical
    })

    local n1 = 0

    for i = 1, count do
        local v1 = RewardSpinnerConsts.RARITIES[i]
        local xScale = 1.6 / count
        local rarityProbability = props.RarityProbabilities[v1.id]

        if rarityProbability then
            n1 += 1
            numbersChildren[n1] = createElement("Frame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 1 / count, 0),
                Position = UDim2.new(0, 0, (n1 - 1) / count, 0),
                LayoutOrder = n1
            }, {
                Number = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    LineHeight = 1,
                    TextScaled = true,
                    Size = UDim2.new(xScale, 0, 1, 0),
                    Position = UDim2.new(0, 0, 0, 0),
                    Text = tostring(rarityProbability) .. "%",
                    TextXAlignment = Enum.TextXAlignment.Right,
                    Font = Enum.Font.Bangers,
                    TextColor3 = v1.color
                }),
                Text = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    LineHeight = 1,
                    TextScaled = true,
                    Size = UDim2.new(1 - xScale, 0, 1, 0),
                    Position = UDim2.new(xScale + 1 / verticalPaddingRatio / aspectRatio, 0, 0, 0),
                    Text = v1.name,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Font = Enum.Font.Bangers,
                    TextColor3 = v1.color
                })
            })
        end
    end

    return Roact.createFragment({
        Title = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            BackgroundColor3 = Color3.new(1, 0, 0),
            Size = UDim2.new(1, 0, 0.1, 0),
            Position = UDim2.new(0, 0, 0, 0)
        }, {
            Text = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 1,
                TextScaled = true,
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Text = props.Title .. " SAFE",
                TextXAlignment = Enum.TextXAlignment.Center,
                Font = Enum.Font.Bangers,
                TextColor3 = Color3.new(1, 1, 1)
            })
        }),
        Safe = createElement(SafeComponent, {
            static = true,
            selected = true,
            aspectRatio = 1,
            layoutOrder = 2,
            size = UDim2.new(aspectRatio / aspectRatio, 0, aspectRatio, 0),
            position = UDim2.new(0, 0, 0.1 + 1 / verticalPaddingRatio, 0),
            imageId = props.ImageId
        }),
        Numbers = createElement("Frame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            LayoutOrder = 4,
            Size = UDim2.new(1, 0, 0.9 - aspectRatio - 2 / verticalPaddingRatio, 0),
            Position = UDim2.new(0, 0, 0.1 + aspectRatio + 2 / verticalPaddingRatio, 0)
        }, numbersChildren)
    })
end
