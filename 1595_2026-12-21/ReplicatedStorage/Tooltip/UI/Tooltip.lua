local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local Maid = require(ReplicatedStorage.Std.Maid)
local TooltipService = require(script.Parent.Parent.TooltipService)
local createElement = Roact.createElement
local Tooltip = Roact.PureComponent:extend("Tooltip")

Tooltip.defaultProps = {
    size = UDim2.fromScale(0.75, 0.05),
    anchorPoint = Vector2.new(0.5, 0),
    position = UDim2.fromScale(0.5, 0)
}

function Tooltip.init(self)
    self.maid = Maid.new()
end

function Tooltip.render(self)
    if not self.props.visible then
        return
    end

    return createElement("Frame", {
        BackgroundTransparency = 1,
        BackgroundColor3 = Color3.new(0, 0, 0),
        Size = self.props.size,
        AnchorPoint = self.props.anchorPoint,
        Position = self.props.position
    }, {
        Text = createElement("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0, 1),
            Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Font = Enum.Font.FredokaOne,
            Text = self.props.text,
            TextColor3 = Color3.new(0.95, 0.95, 0.95),
            TextScaled = true,
            AutomaticSize = Enum.AutomaticSize.X,
            [Roact.Event.InputBegan] = function(_, input)
                if input.UserInputState == Enum.UserInputState.Begin
                    and (input.UserInputType == Enum.UserInputType.Touch
                        or input.UserInputType == Enum.UserInputType.MouseButton1) then
                    TooltipService.advanceTooltip()
                end
            end
        }, {
            Stroke = createElement("UIStroke", {
                Thickness = 1,
                Transparency = 0.2,
                Color = Color3.new(0.4, 0.4, 0.4)
            })
        })
    })
end

function Tooltip.willUnmount(self)
    self.maid:DoCleaning()
end

return Tooltip
