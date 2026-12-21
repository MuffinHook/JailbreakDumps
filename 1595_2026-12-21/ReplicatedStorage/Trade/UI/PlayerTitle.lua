local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Spring = require(ReplicatedStorage.Std.Spring)
local Maid = require(ReplicatedStorage.Std.Maid)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local PlayerTitle = Roact.PureComponent:extend("PlayerTitle")

PlayerTitle.defaultProps = {
    aspectRatio = 1,
    parentRatio = 1,
    size = UDim2.new(1, 0, 1, 0),
    position = UDim2.new(0, 0, 0, 0)
}

function PlayerTitle.init(self)
    self.maid = Maid.new()
    self.spinSpring = Spring.new(0, 0, 0.8, 15)
    self.scaleSpring = Spring.new(1, 0, 0.5, 40)
    self.spin, self.updateSpin = Roact.createBinding(0)
    self.scale, self.updateScale = Roact.createBinding(1)
end

function PlayerTitle.render(self)
    local aspectRatio = self.props.aspectRatio
    local v1 = self.props.parentRatio * (self.props.size.X.Scale / self.props.size.Y.Scale)

    assert(self.props.size.X.Offset == 0, "cannot support nonzero offset")
    assert(self.props.size.Y.Offset == 0, "cannot support nonzero offset")

    return createElement("Frame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.new(self.props.size.X.Scale, 0, self.props.size.Y.Scale * v1 * 1 / aspectRatio, 0),
        Position = self.props.position
    }, {
        Icon = createElement("ImageLabel", {
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            BackgroundColor3 = Color3.new(0.1, 0.1, 0.1),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5 / aspectRatio, 0, 0.5, 0),
            Size = self.scale:map(function(yScale)
                return UDim2.new(yScale / aspectRatio, 0, yScale, 0)
            end),
            Image = self.props.ready and "rbxassetid://9474441364"
                or self.props.userId and ("rbxthumb://type=AvatarHeadShot&w=150&h=150&id=%d"):format(self.props.userId),
            Rotation = self.spin
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(1, 0)
            })
        }),
        Title = createElement("Frame", {
            BackgroundTransparency = 1,
            BackgroundColor3 = Color3.new(1, 0, 0),
            Size = UDim2.new(1 - 1 / aspectRatio - 0.0078125, 0, 1, 0),
            Position = UDim2.new(1 / aspectRatio + 0.0078125, 0, 0, 0)
        }, {
            Text = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 1,
                TextScaled = true,
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                TextColor3 = self.props.ready and Color3.fromRGB(0, 200, 90) or Color3.new(1, 1, 1),
                Text = self.props.displayName,
                TextXAlignment = Enum.TextXAlignment.Left,
                Font = Enum.Font.Bangers
            })
        })
    })
end

function PlayerTitle.PopIcon(self)
    self.scaleSpring:Accelerate(15)

    local Target = self.scaleSpring.Target

    self.maid.scaleHeartbeat = RunService.Heartbeat:Connect(function()
        local v2, v3 = self.scaleSpring:Update()

        if math.abs(Target - v2) < 0.001 and math.abs(v3) < 0.001 then
            self.maid.scaleHeartbeat = nil
            v2 = Target
        end

        self.updateScale(v2)
    end)
end

function PlayerTitle.SpinIcon(self)
    self.spinSpring:SetTarget(360)
    self.spinSpring.p = 0
    self.maid.spinHeartbeat = RunService.Heartbeat:Connect(function()
        local v4, v5 = self.spinSpring:Update()

        if math.abs(360 - v4) < 0.001 and math.abs(v5) < 0.001 then
            self.maid.spinHeartbeat = nil
            v4 = 0
        end

        self.updateSpin(v4)
    end)
end

function PlayerTitle.didUpdate(self, prevProps, _)
    if self.props.ready ~= prevProps.ready and self.props.ready then
        self:SpinIcon()
        self:PopIcon()
    end
end

return PlayerTitle
