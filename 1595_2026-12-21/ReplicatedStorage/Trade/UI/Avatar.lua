local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local Avatar = Roact.PureComponent:extend("Avatar")

function Avatar.init(_)
end

function Avatar.render(self)
    return createElement("ImageLabel", {
        BorderSizePixel = 0,
        BackgroundTransparency = 0,
        Position = self.props.position,
        BackgroundColor3 = Color3.new(0.7, 0.7, 0.7),
        Image = "rbxthumb://type=AvatarHeadShot&w=150&h=150&id=" .. tostring(self.props.userId),
        Size = self.props.size
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(1, 0)
        }),
        UIStroke = self.props.isFriend and createElement("UIStroke", {
            Thickness = 1,
            Color = Color3.fromHex("5cc76d")
        }),
        UIAspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = 1
        })
    })
end

return Avatar
