local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local BattleInvite = require(script.Parent.BattleInvite)

local function playTick()
    if Players.LocalPlayer and Players.LocalPlayer.PlayerGui then
        Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
            Volume = 0.15
        })
    end
end

local BattleInvites = Roact.PureComponent:extend("BattleInvites")

BattleInvites.defaultProps = {
    aspectRatio = 1.25,
    maximumItemsDisplayed = 4,
    size = UDim2.new(1, 0, 1, 0),
    position = UDim2.new(0, 0, 0, 0)
}

function BattleInvites.init(self)
    self.onAccept = function(p3)
        local battleInvite = self.props.battleInvites[p3]

        self.props.removeByIndex(p3)

        if Players.LocalPlayer and Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
                Volume = 0.15
            })
        end

        if self.props.onAccept then
            self.props.onAccept(battleInvite)
        end
    end
    self.onDecline = function(p4)
        local battleInvite = self.props.battleInvites[p4]

        self.props.removeByIndex(p4)

        if Players.LocalPlayer and Players.LocalPlayer.PlayerGui then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
                Volume = 0.15
            })
        end

        if self.props.onDecline then
            self.props.onDecline(battleInvite)
        end
    end
end

function BattleInvites.render(self)
    local aspectRatio = 1 / (1 / self.props.maximumItemsDisplayed - 1 / (256 / self.props.maximumItemsDisplayed)) * self.props.aspectRatio
    local v1 = self.props.maximumItemsDisplayed * self.props.aspectRatio
    local t1 = {}
    local numBattleInvites = #self.props.battleInvites

    for i = 1, math.min(numBattleInvites, self.props.maximumItemsDisplayed) do
        local index = numBattleInvites - i + 1
        local battleInvite = self.props.battleInvites[index]

        t1[i] = createElement(
            BattleInvite,
            Dictionary.merge({
                aspectRatio = aspectRatio,
                position = UDim2.new(0, 0, 1 + (i - numBattleInvites - 1) / v1 * self.props.aspectRatio, 0),
                index = index,
                onAccept = self.onAccept,
                onDecline = self.onDecline
            }, battleInvite)
        )
    end

    return createElement(
        "Frame",
        {
            BackgroundTransparency = 1,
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
        battleInvites = state.battleInvites
    }
end, function(dispatch)
    return {
        removeByIndex = function(index)
            dispatch({
                type = "battleInvitesRemoveByIndex",
                index = index
            })
        end
    }
end)(BattleInvites)
