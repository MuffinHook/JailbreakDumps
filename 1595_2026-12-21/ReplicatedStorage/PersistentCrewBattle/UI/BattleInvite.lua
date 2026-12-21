local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Interval = require(ReplicatedStorage.Std.Interval)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local PersistentCrewBattleConsts = require(ReplicatedStorage.PersistentCrewBattle.PersistentCrewBattleConsts)
local TradeButton = require(ReplicatedStorage.Trade.UI.TradeButton)
local BattleInvite = Roact.PureComponent:extend("BattleInvite")

BattleInvite.defaultProps = {
    aspectRatio = 6,
    size = UDim2.new(1, 0, 1, 0),
    position = UDim2.new(0, 0, 0, 0)
}

function BattleInvite.init(self)
    self:setState({
        remaining = 0,
        createdAt = workspace:GetServerTimeNow()
    })
    self.onAccept = function()
        self.props.onAccept(self.props.index)
    end
    self.onDecline = function()
        self.props.onDecline(self.props.index)
    end
    self.maid = Maid.new()
end

function BattleInvite.render(self)
    local aspectRatio = self.props.aspectRatio
    local textColor3 = self.props.ranked and Color3.fromRGB(255, 215, 0) or Color3.new(1, 1, 1)
    local text = if self.props.ranked then ("Enter ranked %d player crew battle?"):format(self.props.battleNumPlayersPerTeam) else ("Enter %d player crew battle against %s's %s (%s)?"):format(
        self.props.battleNumPlayersPerTeam,
        self.props.opposingClanOwnerName,
        self.props.clanName,
        self.props.clanDisplayRating or "N/A"
    )
    local children = {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = self.props.aspectRatio
        }),
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        Title = createElement("Frame", {
            BackgroundTransparency = 1,
            BackgroundColor3 = Color3.new(1, 0, 0),
            Size = UDim2.new(0.96875, 0, 0.5 - 0.03125 * aspectRatio, 0),
            Position = UDim2.new(0.015625, 0, 0.015625 * aspectRatio, 0)
        }, {
            Text = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 1,
                TextScaled = true,
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                TextColor3 = textColor3,
                Text = text,
                TextXAlignment = Enum.TextXAlignment.Left,
                Font = Enum.Font.FredokaOne
            })
        }),
        Time = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            BackgroundColor3 = Color3.new(1, 0, 0),
            Size = UDim2.new(0.3177083333333333, 0, 0.5 - 0.03125 * aspectRatio, 0),
            Position = UDim2.new(0.015625, 0, 0.5 + 0.015625 * aspectRatio, 0)
        }, {
            Text = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 1,
                TextScaled = true,
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                TextColor3 = Color3.new(1, 0, 0),
                Text = tostring(self.state.remaining) .. "s",
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Bottom,
                Font = Enum.Font.FredokaOne
            })
        }),
        Accept = createElement(TradeButton, {
            text = "Accept",
            cornerPixel = 0,
            cornerScale = 1,
            backgroundColor = Color3.fromRGB(42, 170, 255),
            size = UDim2.new(0.25, 0, 0.5 - 0.015625 * aspectRatio, 0),
            position = UDim2.new(0.734375, 0, 0.5, 0),
            aspectRatio = Roact.None,
            onClick = self.onAccept
        }),
        Decline = createElement(TradeButton, {
            text = "Decline",
            cornerPixel = 0,
            cornerScale = 1,
            backgroundColor = Color3.fromRGB(255, 58, 43),
            size = UDim2.new(0.25, 0, 0.5 - 0.015625 * aspectRatio, 0),
            position = UDim2.new(0.46875, 0, 0.5, 0),
            aspectRatio = Roact.None,
            onClick = self.onDecline
        })
    }

    return createElement("Frame", {
        BorderSizePixel = 0,
        BackgroundTransparency = 0.5,
        BackgroundColor3 = Color3.new(0, 0, 0),
        Size = self.props.size,
        Position = self.props.position,
        AnchorPoint = self.props.anchorPoint
    }, children)
end

function BattleInvite._hookObj(self)
    self:setState({
        createdAt = self.props.obj:GetAttribute(PersistentCrewBattleConsts.INVITE_CREATED_AT_ATTR_NAME)
    })
    self.maid.listenForInviteCreatedAtChanged = self.props.obj:GetAttributeChangedSignal(PersistentCrewBattleConsts.INVITE_CREATED_AT_ATTR_NAME):Connect(function()
        self:setState({
            createdAt = self.props.obj:GetAttribute(PersistentCrewBattleConsts.INVITE_CREATED_AT_ATTR_NAME)
        })
    end)
end

function BattleInvite.didMount(self)
    if self.props.obj then
        self:_hookObj()
    end

    local function update()
        local elapsed = workspace:GetServerTimeNow() - self.state.createdAt

        self:setState({
            remaining = math.floor((math.max(0, PersistentCrewBattleConsts.INVITE_TIMEOUT_DURATION - elapsed)))
        })
    end

    update()
    self.maid:GiveTask(Interval.every(1):Connect(update))
end

function BattleInvite.didUpdate(self, prevProps, _)
    if self.props.obj ~= prevProps.obj and self.props.obj then
        self:_hookObj()
    end
end

function BattleInvite.willUnmount(self)
    self.maid:DoCleaning()
end

return BattleInvite
