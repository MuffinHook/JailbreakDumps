local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local RadioTheme = require(ReplicatedStorage.Radio.UI.RadioTheme)
local createElement = Roact.createElement
local TunerRuler = Roact.PureComponent:extend("TunerRuler")

TunerRuler.defaultProps = {
    width = 558,
    height = 30,
    tickWidth = 4,
    tickSpacing = 16,
    tallHeight = 26,
    shortHeight = 14,
    firstTickX = 8,
    tickTop = 4
}

function TunerRuler.render(self)
    local props = self.props
    local v1 = props.tickSpacing * 2
    local v2 = math.ceil(props.width / props.tickSpacing) + 4
    local offset = props.offset or 0
    local position = if type(offset) == "number" then UDim2.fromOffset(offset % v1 - v1, 0) else offset:map(function(p2)
        return UDim2.fromOffset(p2 % v1 - v1, 0)
    end)
    local stripChildren = {}

    for i = 0, v2 - 1 do
        local v3 = "Tick" .. i
        local props2 = {
            BorderSizePixel = 0,
            BackgroundColor3 = RadioTheme.TICK,
            Position = UDim2.fromOffset(props.firstTickX + i * props.tickSpacing, props.tickTop)
        }
        local tickWidth = props.tickWidth
        local yOffset = if i % 2 == 0 then props.tallHeight else props.shortHeight

        props2.Size = UDim2.fromOffset(tickWidth, yOffset)
        stripChildren[v3] = createElement("Frame", props2)
    end

    return createElement("Frame", {
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Position = props.position,
        Size = UDim2.fromOffset(props.width, props.height)
    }, {
        Strip = createElement("Frame", {
            BackgroundTransparency = 1,
            Position = position,
            Size = UDim2.fromOffset(props.width + v1 * 2, props.height)
        }, stripChildren)
    })
end

return TunerRuler
