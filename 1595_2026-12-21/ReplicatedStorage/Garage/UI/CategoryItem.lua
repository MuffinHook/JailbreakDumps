local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local CategoryItem = Roact.PureComponent:extend("CategoryItem")

function CategoryItem.init(self)
    self:setState({
        hover = false
    })
end

function CategoryItem.render(self)
    local mainRatio = self.props.mainRatio
    local cornerPixel = self.props.cornerPixel

    return createElement("TextButton", {
        BackgroundTransparency = if self.state.hover or self.props.selected then 0 else 1,
        AutoButtonColor = false,
        Text = "",
        BackgroundColor3 = if self.props.selected then Color3.fromRGB(98, 222, 253) else Color3.new(0.2, 0.2, 0.2),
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
        [Roact.Event.Activated] = self.props.onSelect
    }, {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = mainRatio
        }),
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, cornerPixel)
        }),
        Title = createElement("TextLabel", {
            BackgroundTransparency = 1,
            LineHeight = 0.7,
            TextScaled = true,
            Size = UDim2.new(1 - 0.6 / mainRatio, 0, 0.4, 0),
            Position = UDim2.new(1 - 0.3 / mainRatio, 0, 0.3, 0),
            AnchorPoint = Vector2.new(1, 0),
            Text = self.props.title,
            Font = Enum.Font.LuckiestGuy,
            TextColor3 = self.props.selected and Color3.new(0, 0, 0) or Color3.new(1, 1, 1),
            TextXAlignment = Enum.TextXAlignment.Right,
            TextYAlignment = Enum.TextYAlignment.Center
        })
    })
end

return CategoryItem
