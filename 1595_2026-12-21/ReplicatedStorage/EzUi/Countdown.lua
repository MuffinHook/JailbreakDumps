local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PaddedContainer = require(ReplicatedStorage.EzUi.PaddedContainer)
local Roact = require(ReplicatedStorage.Roact)
local Interval = require(ReplicatedStorage.Std.Interval)
local Maid = require(ReplicatedStorage.Std.Maid)
local createElement = Roact.createElement
local Countdown = Roact.PureComponent:extend("Countdown")

Countdown.defaultProps = {
    aspectRatio = 1,
    verticalPaddingRatio = 64,
    backgroundTransparency = 1,
    prefix = "",
    suffix = "",
    zIndex = nil,
    strokeThickness = 0,
    backgroundColor = Color3.new(0.1, 0.1, 0.1),
    size = UDim2.fromScale(1, 1),
    position = UDim2.fromScale(0.5, 0.5),
    anchorPoint = Vector2.new(0.5, 0.5),
    textColor = Color3.new(1, 1, 1),
    timeFormatFunc = function(p1)
        return p1
    end,
    fontFace = Font.fromEnum(Enum.Font.GothamBold),
    strokeColor = Color3.new(0, 0, 0)
}

function Countdown.init(self)
    self.maid = Maid.new()
end

function Countdown.didMount(self)
    self.maid:GiveTask(Interval.every(0.1):Connect(function()
        self:setState({
            _c = math.random()
        })
    end))
end

function Countdown.render(self)
    local v1 = self.props.endTime - workspace:GetServerTimeNow()

    if v1 < 0 then
        v1 = 0
    end

    local v2 = math.round(v1)
    local v3 = self.props.timeFormatFunc(v2)

    return createElement(PaddedContainer, {
        backgroundTransparency = self.props.backgroundTransparency,
        size = self.props.size,
        position = self.props.position,
        anchorPoint = self.props.anchorPoint,
        verticalPaddingRatio = self.props.verticalPaddingRatio,
        aspectRatio = self.props.aspectRatio,
        paddingRight = self.props.paddingRight,
        paddingLeft = self.props.paddingLeft,
        paddingTop = self.props.paddingTop,
        paddingBottom = self.props.paddingBottom,
        paddingNone = self.props.paddingNone,
        zIndex = self.props.zIndex
    }, {
        Title = createElement("TextLabel", {
            BackgroundTransparency = 1,
            TextScaled = true,
            Size = UDim2.fromScale(1, 1.5),
            Text = self.props.prefix .. tostring(v3) .. self.props.suffix,
            TextColor3 = self.props.textColor,
            Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.45),
            FontFace = self.props.fontFace,
            TextXAlignment = self.props.textXAlignment,
            TextYAlignment = self.props.textYAlignment
        }, {
            Stroke = self.props.strokeThickness > 0 and createElement("UIStroke", {
                Thickness = self.props.strokeThickness,
                Color = self.props.strokeColor
            })
        })
    })
end

function Countdown.willUnmount(self)
    self.maid:Destroy()
end

return Countdown
