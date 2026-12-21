local ReplicatedStorage = game:GetService("ReplicatedStorage")
local createElement = require(ReplicatedStorage.Roact).createElement
local ViewportFrame = require(ReplicatedStorage.EzUi.ViewportFrame)

return function(props)
    local aspectRatio = props.aspectRatio
    local frontGlowEnabled = props.frontGlowEnabled or false
    local backGlowEnabled = props.backGlowEnabled or false
    local bubbleColor = props.bubbleColor
    local pct = props.pct
    local yScale = 0.8 * aspectRatio
    local circle = if props.getInst ~= nil then createElement(ViewportFrame, {
        backgroundTransparency = 0,
        zIndex = 2,
        backgroundColor = bubbleColor,
        getInst = props.getInst,
        getInstCompare = props.getInstCompare,
        updateCamera = props.updateCamera,
        size = UDim2.new(0.8, 0, yScale, 0),
        position = UDim2.new(0.5, 0, 0.5, 0),
        anchorPoint = Vector2.new(0.5, 0.5)
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(1, 0)
        })
    }) else createElement("Frame", {
        ZIndex = 2,
        BackgroundColor3 = bubbleColor,
        Size = UDim2.new(0.8, 0, 0.8 * aspectRatio, 0),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5)
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(1, 0)
        }),
        Icon = createElement("ImageLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0.9, 0, 0.9, 0),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Image = props.image
        })
    })

    return createElement("Frame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = props.size,
        Position = props.position,
        ZIndex = if backGlowEnabled then 2 else 1
    }, {
        BackGlow = createElement("ImageLabel", {
            BackgroundTransparency = 1,
            Image = "rbxassetid://10046133665",
            ZIndex = 1,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            Size = UDim2.new(1.5 / aspectRatio, 0, 1.5, 0),
            ImageColor3 = bubbleColor,
            Visible = backGlowEnabled
        }),
        Card = createElement("Frame", {
            BorderSizePixel = 0,
            ZIndex = 2,
            BackgroundColor3 = Color3.new(0, 0, 0),
            Size = UDim2.new(1, 0, 1, 0)
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0, props.cornerPixel)
            }),
            FrontGlow = createElement("ImageLabel", {
                BackgroundTransparency = 1,
                Image = "rbxassetid://10046133665",
                ImageTransparency = 0.5,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                Size = UDim2.new(1.1 / aspectRatio, 0, 1.1, 0),
                ImageColor3 = bubbleColor,
                Visible = frontGlowEnabled
            }),
            Circle = circle,
            Owned = props.owned and createElement("ImageLabel", {
                BackgroundTransparency = 1,
                Image = "rbxassetid://8724615287",
                ZIndex = 3,
                ImageColor3 = Color3.new(0, 1, 0),
                Size = UDim2.new(0.8, 0, 0.8 * aspectRatio, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5)
            }),
            Type = createElement("Frame", {
                BackgroundTransparency = 1,
                ZIndex = 3,
                Size = UDim2.new(0.5, 0, 0.1, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.075, 0)
            }, {
                Text = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    LineHeight = 1,
                    TextScaled = true,
                    Size = UDim2.new(1, 0, 1, 0),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Text = props.typeTitle,
                    Font = Enum.Font.Bangers,
                    TextColor3 = Color3.new(0.5, 0.5, 0.5)
                }),
                Pct = pct and createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    LineHeight = 1,
                    TextScaled = true,
                    Size = UDim2.new(1, 0, 1, 0),
                    Position = UDim2.new(0.5, 0, 0.8, 0),
                    AnchorPoint = Vector2.new(0.5, 0),
                    Text = tostring(pct) .. "%",
                    FontFace = Font.fromName("Oswald", Enum.FontWeight.Bold),
                    TextColor3 = Color3.new(1, 1, 1)
                })
            }),
            SubTitle = props.subTitle ~= nil and createElement("Frame", {
                BackgroundTransparency = 1,
                ZIndex = 3,
                Size = UDim2.new(0.5, 0, 0.1, 0),
                AnchorPoint = Vector2.new(0.5, 1),
                Position = UDim2.new(0.5, 0, 0.795, 0)
            }, {
                Text = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    LineHeight = 1,
                    TextScaled = true,
                    Size = UDim2.new(1.25, 0, 1.25, 0),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Text = props.subTitle,
                    Font = Enum.Font.Bangers,
                    TextColor3 = Color3.new(1, 1, 1)
                })
            }),
            Title = createElement("Frame", {
                BackgroundTransparency = 1,
                ZIndex = 3,
                Size = UDim2.new(0.8, 0, 0.125, 0),
                AnchorPoint = Vector2.new(0.5, 1),
                Position = UDim2.new(0.5, 0, 0.92, 0)
            }, {
                Text = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    LineHeight = 1,
                    TextScaled = true,
                    Size = UDim2.new(1.25, 0, 1.25, 0),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Text = props.title,
                    Font = Enum.Font.Bangers,
                    TextColor3 = Color3.new(1, 1, 1)
                })
            }),
            Rarity = createElement("Frame", {
                BackgroundTransparency = 1,
                ZIndex = 3,
                Size = UDim2.new(0.5, 0, 0.08, 0),
                AnchorPoint = Vector2.new(0.5, 1),
                Position = UDim2.new(0.5, 0, 1, 0)
            }, {
                Text = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    LineHeight = 1,
                    TextScaled = true,
                    Size = UDim2.new(1.25, 0, 1.25, 0),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Text = props.rarityTitle,
                    Font = Enum.Font.Bangers,
                    TextColor3 = bubbleColor
                })
            })
        })
    })
end
