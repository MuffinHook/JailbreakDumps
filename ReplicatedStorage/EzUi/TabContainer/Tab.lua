local EzUi = script:FindFirstAncestor("EzUi")
local ColorUtils = require(EzUi.Parent.Std.ColorUtils)
local Roact = require(EzUi.Parent.Roact)
local createElement = Roact.createElement
local Tab = Roact.PureComponent:extend("Tab")

function Tab.init(self)
    self:setState({
        hover = false
    })
end

function Tab.render(self)
    local backgroundColor = self.props.active and self.props.backgroundColor
        or self.state.hover and ColorUtils.brightenTo(self.props.backgroundColor, 0.4)
        or ColorUtils.brightenTo(self.props.backgroundColor, 0.2)

    return createElement("TextButton", {
        Size = self.props.scaleXBinding:map(function(xScale)
            return UDim2.new(xScale, -self.props.paddingX, 1, 0)
        end),
        BorderSizePixel = 0,
        BackgroundTransparency = 0,
        BackgroundColor3 = backgroundColor,
        LayoutOrder = self.props.layoutOrder,
        Text = "",
        AutoButtonColor = false,
        [Roact.Event.MouseButton1Down] = self.props.onClick,
        [Roact.Event.MouseEnter] = function()
            self:setState({
                hover = true
            })
        end,
        [Roact.Event.MouseLeave] = function()
            self:setState({
                hover = false
            })
        end
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 6)
        }),
        Title = createElement("TextLabel", {
            BackgroundTransparency = 1,
            LineHeight = 0.7,
            TextScaled = true,
            Size = UDim2.new(0.6, 0, 0.6, 0),
            Position = UDim2.new(0.2, 0, 0.2, 0),
            Text = self.props.title,
            Font = Enum.Font.LuckiestGuy,
            TextColor3 = self.props.active and Color3.new(1, 1, 1)
                or ColorUtils.saturateTo(ColorUtils.brightenBy(backgroundColor, 2), 0)
        })
    })
end

return Tab
