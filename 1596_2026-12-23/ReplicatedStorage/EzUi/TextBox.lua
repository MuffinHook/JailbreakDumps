local EzUi = script:FindFirstAncestor("EzUi")
local Roact = require(EzUi.Parent.Roact)
local createElement = Roact.createElement
local TextBox = Roact.Component:extend("TextBox")

TextBox.defaultProps = {
    borderSize = 0,
    backgroundTransparency = 0,
    backgroundColor = Color3.new(1, 1, 1),
    textColor = Color3.new(0, 0, 0),
    borderColor = Color3.new(0, 0, 0)
}

function TextBox.render(self)
    return createElement("TextBox", {
        BorderSizePixel = self.props.borderSize,
        BorderColor3 = self.props.borderColor,
        BackgroundTransparency = self.props.backgroundTransparency,
        BackgroundColor3 = self.props.backgroundColor,
        Text = self.props.text,
        TextColor3 = self.props.textColor,
        Size = self.props.size,
        Position = self.props.position,
        LayoutOrder = self.props.layoutOrder,
        [Roact.Event.FocusLost] = self.props.onFocusLost
    })
end

return TextBox
