local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local TradeConsts = require(ReplicatedStorage.Trade.TradeConsts)
local TradeInitiation = require(script.Parent.TradeInitiation)
local TradeService = require(ReplicatedStorage.Trade.TradeService)

local function playTick()
    if Players.LocalPlayer.PlayerGui then
        Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
            Volume = 0.15
        })
    end
end

local TradeInitiations = Roact.PureComponent:extend("TradeInitiations")

TradeInitiations.defaultProps = {
    aspectRatio = 1.25,
    maximumItemsDisplayed = 4,
    size = UDim2.new(1, 0, 1, 0),
    position = UDim2.new(0, 0, 0, 0)
}

function TradeInitiations.init(self)
    self.onAccept = function(p3)
        local tradeInitiation = self.props.tradeInitiations[p3]

        TradeService.acceptInitiation(tradeInitiation.userId)
        self.props.removeByIndex(p3)

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
                Volume = 0.15
            })
        end
    end
    self.onDecline = function(p4)
        local tradeInitiation = self.props.tradeInitiations[p4]

        ReplicatedStorage:FindFirstChild(TradeConsts.DECLINE_TRADE_INITIATION_REMOTE_NAME):FireServer(tradeInitiation.userId)
        self.props.removeByIndex(p4)

        if Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
                Volume = 0.15
            })
        end
    end
end

function TradeInitiations.render(self)
    local aspectRatio = 1 / (1 / self.props.maximumItemsDisplayed - 1 / (256 / self.props.maximumItemsDisplayed)) * self.props.aspectRatio
    local v1 = self.props.maximumItemsDisplayed * self.props.aspectRatio
    local t1 = {}
    local numTradeInitiations = #self.props.tradeInitiations

    for i = 1, math.min(numTradeInitiations, self.props.maximumItemsDisplayed) do
        local index = numTradeInitiations - i + 1
        local tradeInitiation = self.props.tradeInitiations[index]

        t1[i] = createElement(TradeInitiation, {
            aspectRatio = aspectRatio,
            position = UDim2.new(0, 0, 1 + (i - numTradeInitiations - 1) / v1 * self.props.aspectRatio, 0),
            displayName = tradeInitiation.name,
            isTradingVIP = tradeInitiation.isTradingVIP,
            obj = tradeInitiation.obj,
            index = index,
            onAccept = self.onAccept,
            onDecline = self.onDecline
        })
    end

    return createElement(
        "Frame",
        {
            BackgroundTransparency = 1,
            ZIndex = 2,
            Size = self.props.size,
            Position = self.props.position,
            AnchorPoint = self.props.anchorPoint
        },
        Dictionary.merge({
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = self.props.aspectRatio
            })
        }, t1)
    )
end

return RoactRodux.connect(function(state, _)
    return {
        tradeInitiations = state.tradeInitiations
    }
end, function(dispatch)
    return {
        removeByIndex = function(index)
            dispatch({
                type = "tradeInitiationsRemoveByIndex",
                index = index
            })
        end
    }
end)(TradeInitiations)
