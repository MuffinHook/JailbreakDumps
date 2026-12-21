local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ColorUtils = require(ReplicatedStorage.Std.ColorUtils)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local TextButton = Roact.PureComponent:extend("TextButton")

TextButton.defaultProps = {
    borderSize = 0,
    disabled = false,
    text = "",
    cornerRadius = 4,
    font = Enum.Font.FredokaOne,
    backgroundColor = Color3.new(1, 1, 1),
    borderColor = Color3.new(0, 0, 0)
}

function TextButton.render(self)
    local children = self.props[Roact.Children] or {}

    if self.props.aspectRatio then
        children.AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = self.props.aspectRatio
        })
    end

    local backgroundColor3 = if self.props.disabled then ColorUtils.brightenBy(self.props.backgroundColor, -0.5) else self.props.backgroundColor
    local v1 = ColorUtils.brightenBy(backgroundColor3, -0.65)

    if self.props.text then
        children.Text = createElement("TextLabel", {
            BackgroundTransparency = 1,
            LineHeight = 1,
            TextScaled = true,
            Size = UDim2.new(0.9, 0, 0.9, 0),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Text = self.props.text,
            TextColor3 = self.props.textColor or v1,
            Font = self.props.font
        })
    end

    if self.props.cornerRadius then
        children.CornerRadius = createElement("UICorner", {
            CornerRadius = UDim.new(0, self.props.cornerRadius)
        })
    end

    return createElement("TextButton", {
        AnchorPoint = self.props.anchorPoint,
        BorderSizePixel = self.props.borderSize,
        BorderColor3 = self.props.borderColor,
        BackgroundColor3 = backgroundColor3,
        Text = "",
        Size = self.props.size,
        TextScaled = true,
        Position = self.props.position,
        LayoutOrder = self.props.layoutOrder,
        Visible = self.props.visible,
        AutoButtonColor = not self.props.disabled,
        [Roact.Event.Activated] = if not self.props.disabled then self.props.onClick else nil
    }, children)
end

return TextButton
