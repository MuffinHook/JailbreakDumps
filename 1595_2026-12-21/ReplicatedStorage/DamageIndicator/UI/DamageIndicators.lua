local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Dictionary = require(ReplicatedStorage.Std.Dictionary)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local DamageIndicatorService = require(ReplicatedStorage.DamageIndicator.DamageIndicatorService)
local DamageIndicator = Roact.PureComponent:extend("DamageIndicator")

DamageIndicator.defaultProps = {
    innerRadius = 0.5,
    size = UDim2.new(0.2, 0, 0.2, 0),
    anchorPoint = Vector2.new(0.5, 0.5),
    position = UDim2.new(0.5, 0, 0.5, 0)
}

function DamageIndicator.init(self)
    self.maid = Maid.new()
end

function DamageIndicator.render(self)
    local t1 = {}

    for i = 1, #DamageIndicatorService.list do
        local v1 = DamageIndicatorService.list[i]

        t1[i] = createElement("ImageLabel", {
            BackgroundTransparency = 1,
            Image = "rbxassetid://9482691774",
            Size = UDim2.new(0.7, 0, 0.2936241610738255, 0),
            ImageColor3 = v1.color,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = v1.angle:map(function(p3)
                local v2 = self.props.innerRadius * math.cos(p3)
                local v3 = self.props.innerRadius * math.sin(p3)

                return UDim2.new(0.5 + v2, 0, 0.5 + v3, 0)
            end),
            Rotation = v1.angle:map(function(p4)
                return 180 * p4 / 3.141592653589793 + 90
            end),
            ImageTransparency = v1.transparency,
            ZIndex = i
        })
    end

    return createElement(
        "Frame",
        {
            BackgroundTransparency = 1,
            Size = self.props.size,
            AnchorPoint = self.props.anchorPoint,
            Position = self.props.position
        },
        Dictionary.merge({
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = 1
            })
        }, t1)
    )
end

function DamageIndicator.didMount(self)
    self.maid:GiveTask(DamageIndicatorService.onForceUpdate:Connect(function()
        self:setState({
            _c = math.random()
        })
    end))
end

return DamageIndicator
