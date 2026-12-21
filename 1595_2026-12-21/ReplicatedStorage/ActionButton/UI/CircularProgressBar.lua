local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement

local function makeGradient(p1, p2, progressBinding)
    local props = {
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Size = UDim2.fromScale(0.5, 1)
    }
    local xScale = if p2 then 0 else 0.5

    props.Position = UDim2.fromScale(xScale, 0)

    local children = {}
    local imageProps = {
        BackgroundTransparency = 1,
        Image = "rbxasset://textures/ui/Controls/RadialFill.png",
        ImageTransparency = p1.transparency,
        ImageColor3 = p1.color,
        Size = UDim2.fromScale(2, 1)
    }
    local v1 = if p2 then 0 else -1

    imageProps.Position = UDim2.fromScale(v1, 0)
    children.Image = createElement("ImageLabel", imageProps, {
        Gradient = createElement("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0),
                NumberSequenceKeypoint.new(0.4999, 0),
                NumberSequenceKeypoint.new(0.5, 1),
                NumberSequenceKeypoint.new(1, 1)
            }),
            Rotation = progressBinding:map(function(p3)
                return (math.clamp(math.clamp(p3 * 360, 0, 360), if p2 then 180 else 0, if p2 then 360 else 180))
            end)
        })
    })

    return createElement("Frame", props, children)
end

local CircularProgressBar = Roact.PureComponent:extend("CircularProgressBar")

CircularProgressBar.defaultProps = {
    transparency = 0,
    zIndex = 1,
    size = UDim2.fromScale(1, 1),
    position = UDim2.fromScale(0.5, 0.5),
    anchorPoint = Vector2.new(0.5, 0.5),
    color = Color3.new(1, 1, 1)
}

function CircularProgressBar.init(_)
end

function CircularProgressBar.render(self)
    return createElement("Frame", {
        BackgroundTransparency = 1,
        Size = self.props.size,
        Position = self.props.position,
        AnchorPoint = self.props.anchorPoint,
        ZIndex = self.props.zIndex,
        Visible = self.props.visible
    }, {
        UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
            AspectRatio = 1
        }),
        Gradient1 = makeGradient(self.props, true, self.props.progressBinding),
        Gradient2 = makeGradient(self.props, false, self.props.progressBinding)
    })
end

return CircularProgressBar
