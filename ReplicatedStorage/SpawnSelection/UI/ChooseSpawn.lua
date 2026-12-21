local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Interval = require(ReplicatedStorage.Std.Interval)
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local createElement = Roact.createElement
local ChooseSpawn = Roact.PureComponent:extend("ChooseSpawn")

ChooseSpawn.defaultProps = {
    visible = false,
    mapScale = 1,
    duration = 5,
    bornAt = workspace:GetServerTimeNow(),
    position = UDim2.new(0.5, 0, 0.5, 0),
    size = UDim2.new(0.25, 0, 0.25, 0)
}

function ChooseSpawn.init(self)
    self.maid = Maid.new()
    self:setState({
        remaining = self.props.duration
    })
    self.onSelect = function()
        self.props.onSelect()
        self.props.hide()
    end
end

function ChooseSpawn.render(self)
    if not self.props.visible then
        return
    end

    return createElement("Frame", {
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        Size = self.props.size,
        Position = self.props.position,
        AnchorPoint = Vector2.new(0.5, 0.5)
    }, {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = 6
        }),
        Left = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            Size = UDim2.new(0.16666666666666666, 0, 1, 0)
        }, {
            Inner = createElement("Frame", {
                BackgroundTransparency = 0,
                Size = UDim2.new(0.9, 0, 0.9, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(1, 0)
                }),
                UIStroke = createElement("UIStroke", {
                    Thickness = 1,
                    Color = Color3.new(0.2, 0.2, 0.2),
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }),
                Text = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    LineHeight = 1,
                    TextScaled = true,
                    Size = UDim2.new(0.9, 0, 0.9, 0),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Text = tostring(self.state.remaining),
                    Font = Enum.Font.Bangers,
                    TextColor3 = Color3.new(1, 1, 1)
                })
            })
        }),
        Right = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            Position = UDim2.new(0.16666666666666666, 0, 0, 0),
            Size = UDim2.new(0.8333333333333334, 0, 1, 0)
        }, {
            Inner = createElement("TextButton", {
                Text = "",
                Size = UDim2.new(0.98, 0, 0.9, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundTransparency = 0,
                BackgroundColor3 = Color3.new(0.1, 0.1, 0.1),
                Selectable = true,
                [Roact.Event.Activated] = self.onSelect
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0.25, 0)
                }),
                UIStroke = createElement("UIStroke", {
                    Thickness = 1,
                    Color = Color3.new(1, 1, 1),
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }),
                Title = createElement("Frame", {
                    BackgroundTransparency = 1,
                    BackgroundColor3 = Color3.new(1, 0, 0),
                    Size = UDim2.new(1, 0, 1, 0),
                    Position = UDim2.new(0, 0, 0, 0)
                }, {
                    Text = createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        Text = "Choose Spawn",
                        LineHeight = 1,
                        TextScaled = true,
                        Size = UDim2.new(0.9, 0, 0.9, 0),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Font = Enum.Font.Bangers,
                        TextColor3 = Color3.new(1, 1, 1)
                    })
                })
            })
        })
    })
end

function ChooseSpawn.didUpdate(self, prevProps, _)
    if prevProps.duration ~= self.props.duration or prevProps.bornAt ~= self.props.bornAt then
        self:_startTimer()
    end
end

function ChooseSpawn._startTimer(self)
    local function update()
        local elapsed = workspace:GetServerTimeNow() - self.props.bornAt
        local v1 = false

        if self.props.duration <= elapsed then
            v1 = true
            self.maid.countdown = nil
        end

        self:setState({
            remaining = math.max(0, (math.ceil(self.props.duration - elapsed)))
        })

        if v1 then
            self.props.hide()
        end
    end

    update()
    self.maid.countdown = Interval.every(1):Connect(update)
end

function ChooseSpawn.didMount(self)
    if self.props.visible then
        self:_startTimer()
    end
end

function ChooseSpawn.willUnmount(self)
    self.maid:DoCleaning()
end

return RoactRodux.connect(function(state, _)
    return {
        bornAt = state.lastDiedAt,
        visible = state.spawnSelectionOfferVisible
    }
end, function(dispatch)
    return {
        hide = function()
            dispatch({
                type = "setSpawnSelectionOfferVisible",
                visible = false
            })
        end
    }
end)(ChooseSpawn)
