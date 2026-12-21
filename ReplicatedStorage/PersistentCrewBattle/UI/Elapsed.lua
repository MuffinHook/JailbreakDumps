local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Interval = require(ReplicatedStorage.Std.Interval)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local Elapsed = Roact.PureComponent:extend("Elapsed")

Elapsed.defaultProps = {
    createdAt = nil,
    createdAtBinding = nil,
    prefix = "",
    suffix = "",
    disabled = false,
    countDown = false,
    alwaysShowHours = false,
    alwaysShowMinutes = true,
    alwaysShowSeconds = true,
    size = UDim2.fromScale(1, 1),
    position = UDim2.fromScale(0.5, 0.5),
    anchorPoint = Vector2.new(0.5, 0.5),
    textXAlignment = Enum.TextXAlignment.Center,
    font = Enum.Font.FredokaOne,
    textColor = Color3.new(0, 0, 0)
}

function Elapsed.init(self)
    self:setState({
        elapsed = 0
    })
    self.maid = Maid.new()
end

function Elapsed.render(self)
    local elapsed = self.props.elapsed or self.state.elapsed
    local v1 = math.floor(elapsed % 86400 / 3600)
    local v2 = math.floor(elapsed % 3600 / 60)
    local v3 = math.floor(elapsed % 60)
    local alwaysShowHours = self.props.alwaysShowHours or v1 > 0
    local alwaysShowMinutes = self.props.alwaysShowMinutes or alwaysShowHours or v2 > 0
    local alwaysShowSeconds = self.props.alwaysShowSeconds or alwaysShowMinutes or v3 >= 0
    local v4 = if alwaysShowHours then ("%02d:"):format(v1) else ""
    local v5 = if alwaysShowMinutes then ("%02d:"):format(v2) else ""
    local v6 = if alwaysShowSeconds then ("%02d"):format(v3) else ""
    local v7 = ("%s%s%s%s%s"):format(self.props.prefix, v4, v5, v6, self.props.suffix)
    local v8 = ("%s--%s"):format(self.props.prefix, self.props.suffix)

    return createElement("Frame", {
        BackgroundTransparency = 1,
        BackgroundColor3 = Color3.new(1, 0, 0),
        Size = self.props.size,
        Position = self.props.position,
        AnchorPoint = self.props.anchorPoint
    }, {
        Text = createElement("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0.9, 0, 0.8, 0),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Text = if not self.props.disabled then v7 else v8,
            TextXAlignment = self.props.textXAlignment,
            Font = self.props.font,
            LineHeight = 1,
            TextScaled = true,
            TextColor3 = self.props.textColor,
            [Roact.Children] = self.props[Roact.Children]
        })
    })
end

function Elapsed._startCounting(self)
    local function update()
        local ServerTimeNow = workspace:GetServerTimeNow()
        local createdAtBinding = self.props.createdAtBinding
        local createdAt

        if createdAtBinding then
            createdAt = self.props.createdAtBinding:getValue()
        elseif self.props.createdAt then
            createdAt = self.props.createdAt
        else
            warn("No createdAt exists")
            createdAt = 0
        end

        local v9 = if not self.props.countDown then ServerTimeNow - createdAt else createdAt - ServerTimeNow

        self:setState({
            elapsed = math.max(0, (math.floor(v9)))
        })

        if self.props.onElapsed then
            self.props.onElapsed(v9)
        end
    end

    update()
    self.maid.counting = Interval.every(0.5):Connect(update)
end

function Elapsed.didMount(self)
    if not self.props.elapsed and not self.props.disabled then
        self:_startCounting()
    end
end

function Elapsed.didUpdate(self, _, _)
    if self.props.elapsed or self.props.disabled then
        self.maid.counting = nil
    elseif self.maid.counting == nil then
        self:_startCounting()
    end
end

function Elapsed.willUnmount(self)
    self.maid:DoCleaning()
end

return Elapsed
