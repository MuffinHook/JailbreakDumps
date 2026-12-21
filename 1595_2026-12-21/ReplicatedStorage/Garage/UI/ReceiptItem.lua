local ReplicatedStorage = game:GetService("ReplicatedStorage")
local String = require(ReplicatedStorage.Std.String)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local ReceiptItem = Roact.PureComponent:extend("ReceiptItem")

function ReceiptItem.init(self)
    self:setState({
        hover = false
    })
end

function ReceiptItem.render(self)
    local mainRatio = self.props.mainRatio
    local paddingRatio = self.props.paddingRatio
    local yScale = if self.state.hover then 0.3 else 0.25

    return createElement("TextButton", {
        BackgroundTransparency = if self.state.hover then 0 else 1,
        AutoButtonColor = false,
        Text = "",
        BackgroundColor3 = Color3.new(0.2, 0.2, 0.2),
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, 0),
        LayoutOrder = self.props.layoutOrder,
        Selectable = true,
        [Roact.Event.MouseEnter] = function()
            self:setState({
                hover = true
            })
        end,
        [Roact.Event.MouseLeave] = function()
            self:setState({
                hover = false
            })
        end,
        [Roact.Event.SelectionGained] = function()
            self:setState({
                hover = true
            })
        end,
        [Roact.Event.SelectionLost] = function()
            self:setState({
                hover = false
            })
        end,
        [Roact.Event.Activated] = self.props.onRequestRemove
    }, {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = mainRatio
        }),
        Delete = createElement("Frame", {
            Size = UDim2.new(yScale / mainRatio, 0, yScale, 0),
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1 - 1 / paddingRatio, 0, 0.5, 0),
            BackgroundColor3 = if self.state.hover then Color3.new(1, 0.3, 0.3) else Color3.new(1, 0, 0)
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(1, 0)
            })
        }),
        Title = createElement("Frame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(1 - yScale / mainRatio - 4 / paddingRatio - 0.05, 0, 0.5 - mainRatio / paddingRatio, 0),
            Position = UDim2.new(2 / paddingRatio, 0, mainRatio / paddingRatio, 0)
        }, {
            Title = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 0.95,
                TextScaled = true,
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(1, 0, 1, 0),
                AnchorPoint = Vector2.new(1, 1),
                Text = self.props.title,
                Font = Enum.Font.Bangers,
                TextColor3 = self.state.hover and Color3.new(1, 0, 0) or Color3.new(1, 1, 1),
                TextXAlignment = Enum.TextXAlignment.Right,
                TextYAlignment = Enum.TextYAlignment.Top
            })
        }),
        Type = createElement("Frame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(0.5 - 2 / paddingRatio - 0.05, 0, 0.5 - mainRatio / paddingRatio, 0),
            Position = UDim2.new(2 / paddingRatio, 0, 0.5, 0)
        }, {
            Title = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 0.95,
                TextScaled = true,
                Size = UDim2.new(1, 0, 0.6, 0),
                Position = UDim2.new(0, 0, 1, 0),
                AnchorPoint = Vector2.new(0, 1),
                Text = self.props.categoryTitle,
                Font = Enum.Font.Bangers,
                TextColor3 = Color3.fromRGB(98, 222, 253),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Bottom
            })
        }),
        Price = createElement("Frame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(0.5 - yScale / mainRatio - 2 / paddingRatio, 0, 0.5 - mainRatio / paddingRatio, 0),
            Position = UDim2.new(0.45, 0, 0.5, 0)
        }, {
            Title = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 0.95,
                TextScaled = true,
                Size = UDim2.new(1, 0, 0.8, 0),
                Position = UDim2.new(0, 0, 1, 0),
                AnchorPoint = Vector2.new(0, 1),
                Text = self.props.owned and "OWNED"
                    or self.props.price and "-$" .. String.comma(self.props.price)
                    or "FREE",
                Font = Enum.Font.Bangers,
                TextColor3 = self.props.owned and Color3.fromRGB(134, 195, 81) or Color3.new(1, 0, 0),
                TextXAlignment = Enum.TextXAlignment.Right,
                TextYAlignment = Enum.TextYAlignment.Top
            })
        })
    })
end

return ReceiptItem
