local ReplicatedStorage = game:GetService("ReplicatedStorage")
local String = require(ReplicatedStorage.Std.String)
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local ReceiptItem = require(script.Parent.ReceiptItem)
local Receipt = Roact.PureComponent:extend("Receipt")

Receipt.defaultProps = {
    showTotal = true
}

function Receipt.init(_)
end

function Receipt.render(self)
    local mainRatio = self.props.mainRatio
    local cornerPixel = self.props.cornerPixel
    local paddingRatio = self.props.paddingRatio
    local aspectRatio = self.props.paddingRatio * 2
    local v1 = self.props.showTotal and 1 / (1 / mainRatio - 0.2222222222222222) or mainRatio
    local n1 = 0
    local t1 = {}
    local n2 = 0

    for i = 1, #self.props.receipt do
        local v2 = self.props.receipt[i]
        local price = v2.price or 0
        local v3 = not (self.props.owned[v2.category] and self.props.owned[v2.category][v2.name])

        if v2.limited then
            v3 = false
        end

        if v3 then
            n1 += price
            table.insert(
                t1,
                (createElement(
                    ReceiptItem,
                    Dictionary.merge({
                        layoutOrder = i * 2,
                        mainRatio = 1 / (1 / (v1 * 6) - 1 / aspectRatio + 1 / aspectRatio / 6),
                        paddingRatio = paddingRatio,
                        cornerPixel = cornerPixel,
                        onRequestRemove = function()
                            self.props.onRequestRemove(v2)
                        end
                    }, v2)
                ))
            )
            table.insert(
                t1,
                (createElement("Frame", {
                    BorderSizePixel = 0,
                    BackgroundTransparency = 0,
                    BackgroundColor3 = Color3.new(0, 0, 0),
                    Size = UDim2.new(1, 0, 1, 0),
                    LayoutOrder = i * 2 + 1
                }, {
                    AspectRatio = createElement("UIAspectRatioConstraint", {
                        AspectRatio = aspectRatio
                    })
                }))
            )
            n2 += 1
        end
    end

    return createElement("Frame", {
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        BackgroundColor3 = Color3.new(0.1, 0.1, 0.1),
        Size = UDim2.new(1, 0, 1, 0),
        LayoutOrder = self.props.layoutOrder
    }, {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = mainRatio
        }),
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, cornerPixel)
        }),
        ScrollingFrame = createElement(
            "ScrollingFrame",
            {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 4,
                BackgroundColor3 = Color3.new(1, 1, 1),
                ScrollBarImageColor3 = Color3.new(1, 1, 1),
                CanvasSize = UDim2.new(
                    0,
                    0,
                    ((1 + mainRatio / aspectRatio) * n2 / 6 - mainRatio / aspectRatio) * mainRatio / v1,
                    0
                ),
                Size = UDim2.new(1, 0, mainRatio / v1, 0),
                ElasticBehavior = Enum.ElasticBehavior.Always,
                VerticalScrollBarPosition = Enum.VerticalScrollBarPosition.Left,
                VerticalScrollBarInset = Enum.ScrollBarInset.None
            },
            Dictionary.merge({
                ListLayout = createElement("UIListLayout", {
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    VerticalAlignment = Enum.VerticalAlignment.Top,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    FillDirection = Enum.FillDirection.Vertical
                })
            }, t1)
        ),
        Bottom = createElement("Frame", {
            BackgroundTransparency = 0.6,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.new(0, 0, 0),
            Size = UDim2.new(1, 0, mainRatio / 4.5, 0),
            Position = UDim2.new(0, 0, 1 - mainRatio / 4.5, 0),
            Visible = self.props.showTotal
        }, {
            Line = createElement("Frame", {
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 1),
                Position = UDim2.new(0, 0, 0, 0),
                BackgroundColor3 = Color3.new(0, 0, 0)
            }),
            Total = createElement("Frame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.new(0.5 - 0.5 / paddingRatio - 1 / paddingRatio, 0, 0.6, 0),
                Position = UDim2.new(1 / paddingRatio, 0, 0.2, 0)
            }, {
                Title = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    Text = "TOTAL:",
                    LineHeight = 0.95,
                    TextScaled = true,
                    Size = UDim2.new(1, 0, 1, 0),
                    Position = UDim2.new(0, 0, 0, 0),
                    AnchorPoint = Vector2.new(0, 0),
                    Font = Enum.Font.Bangers,
                    TextColor3 = Color3.new(1, 1, 1),
                    TextXAlignment = Enum.TextXAlignment.Right,
                    TextYAlignment = Enum.TextYAlignment.Center
                })
            }),
            Price = createElement("Frame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.new(0.5 - 0.5 / paddingRatio - 1 / paddingRatio, 0, 0.6, 0),
                Position = UDim2.new(0.5 + 0.5 / paddingRatio, 0, 0.2, 0)
            }, {
                Title = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    LineHeight = 0.95,
                    TextScaled = true,
                    Size = UDim2.new(1, 0, 1, 0),
                    Position = UDim2.new(0, 0, 0, 0),
                    AnchorPoint = Vector2.new(0, 0),
                    Text = (if n1 > 0 then "-" else "") .. "$" .. String.comma(n1),
                    Font = Enum.Font.Bangers,
                    TextColor3 = n1 > 0 and Color3.new(1, 0, 0) or Color3.fromRGB(134, 195, 81),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextYAlignment = Enum.TextYAlignment.Center
                })
            })
        })
    })
end

return RoactRodux.connect(function(_, _)
end, function(dispatch)
    return {
        onRequestRemove = function(p5)
            dispatch({
                type = "removeReceiptItem",
                name = p5.name,
                category = p5.category
            })
        end
    }
end)(Receipt)
