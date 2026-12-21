local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerDataConsts = require(ReplicatedStorage.PlayerData.PlayerDataConsts)
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local ColorUtils = require(ReplicatedStorage.Std.ColorUtils)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local TradeCategory = Roact.PureComponent:extend("TradeCategory")

TradeCategory.defaultProps = {
    cornerPixel = 8,
    selected = false,
    size = UDim2.new(1, 0, 1, 0),
    position = UDim2.new(0, 0, 0, 0)
}

function TradeCategory.init(self)
    self:setState({
        hover = false
    })
end

function TradeCategory.render(self)
    local backgroundColor3 = if self.props.itemType == PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE then Color3.fromRGB(122, 212, 255)
        elseif self.props.itemType == PlayerDataConsts.VEHICLE_ITEM_TYPE then Color3.fromRGB(255, 90, 82)
        elseif self.props.itemType == PlayerDataConsts.HOME_ITEM_ITEM_TYPE then Color3.fromRGB(255, 213, 122)
        elseif self.props.itemType == PlayerDataConsts.ITEM_SKIN_ITEM_TYPE then Color3.fromRGB(167, 131, 255)
        elseif self.props.itemType == PlayerDataConsts.SAFE_ITEM_TYPE then Color3.fromRGB(255, 126, 191)
        else Color3.new(0.8, 0.8, 0.8)

    if not self.props.selected and self.state.hover then
        backgroundColor3 = ColorUtils.brightenBy(backgroundColor3, -0.2)
    end

    local aspectRatio = self.props.aspectRatio
    local t1 = {}

    return createElement(
        "TextButton",
        {
            BackgroundTransparency = 0,
            AutoButtonColor = false,
            BorderSizePixel = 0,
            Size = self.props.size,
            Position = self.props.position,
            BackgroundColor3 = backgroundColor3,
            Text = "",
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
            [Roact.Event.Activated] = self.props.onClick
        },
        Dictionary.merge({
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0, self.props.cornerPixel)
            }),
            UIStroke = createElement("UIStroke", {
                Thickness = 2,
                Color = ColorUtils.saturateTo(backgroundColor3, 0.3),
                Enabled = self.props.selected,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            }),
            Title = createElement("Frame", {
                BackgroundTransparency = 1,
                BackgroundColor3 = Color3.new(1, 0, 0),
                Size = UDim2.new(0.9375, 0, 1 - 0.0625 * aspectRatio, 0),
                Position = UDim2.new(0.03125, 0, 0.03125 * aspectRatio, 0)
            }, {
                Text = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    LineHeight = 1,
                    TextScaled = true,
                    Size = UDim2.new(1, 0, 1, 0),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    TextColor3 = ColorUtils.brightenBy(backgroundColor3, -0.8),
                    Text = self.props.title,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    Font = Enum.Font.Bangers
                })
            })
        }, t1)
    )
end

return TradeCategory
