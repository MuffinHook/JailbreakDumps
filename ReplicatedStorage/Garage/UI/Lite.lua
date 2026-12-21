local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.RoactRodux)
require(ReplicatedStorage.EzUi.Dictionary)
local Maid = require(ReplicatedStorage.Std.Maid)
local Interval = require(ReplicatedStorage.Std.Interval)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local RoundButton = require(script.Parent.RoundButton)
local Lite = Roact.PureComponent:extend("Lite")

function Lite.init(self)
    self.maid = Maid.new()
    self:setState({
        remaining = 0
    })
end

function Lite.render(self)
    local mainRatio = self.props.mainRatio
    local paddingRatio = self.props.paddingRatio
    local cornerPixel = self.props.cornerPixel
    local v1 = not self.props.upgraded and not self.props.inPhysical
    local v2 = math.max(self.state.remaining, 0)
    local v3 = math.floor(v2 / 60)
    local v4 = v2 % 60
    local text = v2 >= 1 and ("%d:%02d COOLDOWN"):format(v3, v4) or "READY"

    return createElement("Frame", {
        BorderSizePixel = 0,
        BackgroundTransparency = 0,
        BackgroundColor3 = Color3.fromRGB(55, 83, 255),
        Size = UDim2.new(1, 0, 1, 0),
        LayoutOrder = self.props.layoutOrder
    }, {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = mainRatio
        }),
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, cornerPixel)
        }),
        UIStroke = createElement("UIStroke", {
            Thickness = 1,
            Color = Color3.new(1, 1, 1),
            Enabled = self.props.active
        }),
        Cooldown = createElement("Frame", {
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(32, 55, 158),
            Size = UDim2.new(1 - 2 / paddingRatio, 0, 0.15, 0),
            Position = UDim2.new(1 / paddingRatio, 0, mainRatio / paddingRatio, 0)
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0, cornerPixel)
            }),
            Title = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 0.95,
                TextScaled = true,
                Size = UDim2.new(0.9, 0, 1, 0),
                Position = UDim2.new(0.05, 0, 0, 0),
                AnchorPoint = Vector2.new(0, 0),
                Text = text,
                Font = Enum.Font.Bangers,
                TextColor3 = Color3.new(1, 1, 1),
                TextXAlignment = Enum.TextXAlignment.Center,
                TextYAlignment = Enum.TextYAlignment.Center
            })
        }),
        Message = v1 and createElement("TextLabel", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Text = "Upgrade to the Pro Garage to spawn and customize anything on the go!",
            TextScaled = true,
            TextColor3 = Color3.new(1, 1, 1),
            Size = UDim2.new(
                1 - 2 / paddingRatio,
                0,
                0.8 - 2 * mainRatio / paddingRatio - 0.15 - 2 * mainRatio / paddingRatio - mainRatio / paddingRatio,
                0
            ),
            Position = UDim2.new(1 / paddingRatio, 0, 0.15 + 2 * mainRatio / paddingRatio, 0),
            Font = Enum.Font.LuckiestGuy
        }),
        Lock = v1 and createElement("ImageLabel", {
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            Image = "rbxassetid://8715708824",
            Size = UDim2.new(0.1 / mainRatio, 0, 0.1, 0),
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0.8 - 2 * mainRatio / paddingRatio, 0)
        }),
        Upgrade = v1 and createElement(RoundButton, {
            layoutOrder = 1,
            title = "UPGRADE",
            color = Color3.fromRGB(21, 33, 99),
            size = UDim2.new(1 - 2 / paddingRatio, 0, 0.1, 0),
            position = UDim2.new(1 / paddingRatio, 0, 0.9 - mainRatio / paddingRatio, 0),
            onClick = self.props.onRequestPremiumUpgrade
        })
    })
end

function Lite.didMount(self)
    self:setState({
        remaining = self.props.getRemainingDebounce()
    })
    self.maid:GiveTask(Interval.every(1):Connect(function()
        self:setState({
            remaining = self.props.getRemainingDebounce()
        })
    end))
end

function Lite.willUnmount(self)
    self.maid:DoCleaning()
end

return Lite
