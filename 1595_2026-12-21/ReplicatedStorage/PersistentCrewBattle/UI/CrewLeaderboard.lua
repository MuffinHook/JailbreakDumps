local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local PaddedContainer = require(ReplicatedStorage.EzUi.PaddedContainer)
local PersistentCrewBattleConsts = require(ReplicatedStorage.PersistentCrewBattle.PersistentCrewBattleConsts)
local paddedScrollingGrid = require(ReplicatedStorage.Safes.UI.paddedScrollingGrid)
local ClanRating = require(ReplicatedStorage.PersistentCrewBattle.UI.ClanRating)
local CrewLeaderboard = Roact.PureComponent:extend("CrewLeaderboard")

CrewLeaderboard.defaultProps = {
    verticalPaddingRatio = 96,
    aspectRatio = 1.7777777777777777
}

function CrewLeaderboard.render(self)
    assert(self.props.displayType, "No display type set")

    local children = {}
    local text, rowsPerPage

    if self.props.displayType == PersistentCrewBattleConsts.LEADERBOARD_DISPLAY_TYPE_ENUM.Leaderboard then
        text = "CREW BATTLES LEADERBOARD"
        rowsPerPage = 7.5
    elseif self.props.displayType == PersistentCrewBattleConsts.LEADERBOARD_DISPLAY_TYPE_ENUM.CrewsInServer then
        rowsPerPage = 7.5
        text = "CREWS IN SERVER"

        local showCrewView = true

        assert(self.props.attemptViewClanId, "No attemptViewClanId function set")

        for _, value in self.props.leaderboardInfo do
            value.attemptViewClanId = self.props.attemptViewClanId
            value.showCrewView = showCrewView
        end
    else
        error("Invalid display type: " .. tostring(self.props.displayType))
    end

    children.Header = createElement(PaddedContainer, {
        backgroundTransparency = 0,
        paddingTop = 0,
        paddingBottom = 0.5,
        paddingLeft = 0,
        paddingRight = 0,
        backgroundColor = Color3.fromRGB(57, 58, 65),
        size = UDim2.new(1, 0, 0.1111111111111111, 0)
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        TitleContainer = createElement(PaddedContainer, {
            backgroundTransparency = 1,
            size = UDim2.new(0.7, 0, 1, 0)
        }, {
            Text = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 1,
                TextScaled = true,
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Font = Enum.Font.FredokaOne,
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = text,
                TextColor3 = Color3.fromRGB(255, 169, 0)
            })
        })
    })
    children.Body = createElement(PaddedContainer, {
        backgroundTransparency = 0,
        paddingTop = 0.5,
        paddingBottom = 0,
        paddingLeft = 0,
        paddingRight = 0,
        backgroundColor = Color3.new(0.2, 0.2, 0.2),
        position = UDim2.new(0, 0, 0.1111111111111111, 0),
        size = UDim2.new(1, 0, 0.8888888888888888, 0)
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        Scrolling = createElement(paddedScrollingGrid, {
            exposePaddedContainerProps = true,
            colsPerRow = 1,
            rowsPerPage = rowsPerPage,
            component = ClanRating,
            items = self.props.leaderboardInfo
        })
    })

    return createElement(PaddedContainer, {
        backgroundTransparency = 1,
        backgroundColor = Color3.new(1, 1, 1),
        aspectRatio = self.props.aspectRatio,
        verticalPaddingRatio = self.props.verticalPaddingRatio
    }, children)
end

return CrewLeaderboard
