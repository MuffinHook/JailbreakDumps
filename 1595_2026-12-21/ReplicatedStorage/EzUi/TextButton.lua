local EzUi = script:FindFirstAncestor("EzUi")
local Roact = require(EzUi.Parent.Roact)
local createElement = Roact.createElement
local TextButton = Roact.Component:extend("TextButton")

TextButton.defaultProps = {
    borderSize = 0,
    backgroundColor = Color3.new(1, 1, 1),
    textColor = Color3.new(0, 0, 0),
    borderColor = Color3.new(0, 0, 0)
}

function TextButton.render(self)
    return createElement("TextButton", {
        AnchorPoint = self.props.anchorPoint,
        BorderSizePixel = self.props.borderSize,
        BorderColor3 = self.props.borderColor,
        BackgroundColor3 = self.props.backgroundColor,
        Text = self.props.text,
        TextColor3 = self.props.textColor,
        Size = self.props.size,
        Font = Enum.Font.SourceSansBold,
        TextScaled = true,
        Position = self.props.position,
        LayoutOrder = self.props.layoutOrder,
        Visible = self.props.visible,
        [Roact.Event.Activated] = self.props.onClick
    }, self.props[Roact.Children])
end

return TextButton
