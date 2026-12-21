local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Avatar = require(script.Parent.Avatar)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local PaddedContainer = require(ReplicatedStorage.EzUi.PaddedContainer)
local ScrollingGrid = require(ReplicatedStorage.EzUi.ScrollingGrid)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local TradeConsts = require(ReplicatedStorage.Trade.TradeConsts)
local Players = game:GetService("Players")
local FriendsService = require(ReplicatedStorage.Friends.FriendsService)
local OtherTradeServerItem = Roact.PureComponent:extend("OtherTradeServerItem")

function OtherTradeServerItem.render(self)
    local aspectRatio = self.props.aspectRatio
    local verticalPaddingRatio = self.props.verticalPaddingRatio
    local items = TableUtils.map(self.props.userIds, function(userId)
        return {
            userId = userId,
            isFriend = FriendsService.getIsFriendsWith(Players.LocalPlayer, userId)
        }
    end)

    table.sort(items, function(a, b)
        return a.isFriend and not b.isFriend
    end)

    local props = {
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        Size = self.props.size,
        Position = self.props.position,
        AnchorPoint = self.props.anchorPoint
    }
    local children = {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 6)
        })
    }
    local containerProps = {
        backgroundTransparency = 0,
        paddingTop = 0,
        paddingLeft = 0,
        paddingRight = 0,
        paddingBottom = 0,
        backgroundColor = Color3.new(0.3, 0.3, 0.3),
        aspectRatio = aspectRatio,
        verticalPaddingRatio = verticalPaddingRatio,
        size = UDim2.fromScale(1, 1)
    }
    local containerChildren = {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 6)
        })
    }
    local joinServerProps = {
        backgroundTransparency = 1,
        paddingTop = 1,
        paddingLeft = 1,
        paddingRight = 2,
        paddingBottom = 1,
        size = UDim2.fromScale(0.12, 1),
        position = UDim2.fromScale(0, 0)
    }
    local joinServerChildren = {}
    local textButtonProps = {}
    local numUserIds = #self.props.userIds

    textButtonProps.BackgroundColor3 = if TradeConsts.MAX_TRADE_SERVER_SIZE <= numUserIds then Color3.fromHex("908f91") else Color3.fromHex("5cc76d")
    textButtonProps.BackgroundTransparency = 0
    textButtonProps.Size = UDim2.new(1, 0, 1, 0)
    textButtonProps.Position = UDim2.new(0.5, 0, 0.5, 0)
    textButtonProps.AnchorPoint = Vector2.new(0.5, 0.5)
    textButtonProps.Text = "JOIN"
    textButtonProps.TextTransparency = 0.3
    textButtonProps.Font = Enum.Font.FredokaOne
    textButtonProps.TextXAlignment = Enum.TextXAlignment.Center
    textButtonProps.LineHeight = 1
    textButtonProps.TextSize = 26
    textButtonProps.TextColor3 = Color3.new(1, 1, 1)
    textButtonProps[Roact.Event.Activated] = function()
        self.props.onJoinOtherTradeServer(self.props.otherServerId)
    end
    joinServerChildren.TextButton = createElement("TextButton", textButtonProps, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 6)
        })
    })
    containerChildren.JoinServer = createElement(PaddedContainer, joinServerProps, joinServerChildren)
    containerChildren.NumPlayers = createElement(PaddedContainer, {
        backgroundTransparency = 1,
        paddingTop = 1,
        paddingLeft = 1,
        paddingRight = 1,
        paddingBottom = 1,
        size = UDim2.fromScale(0.06999999999999999, 1),
        position = UDim2.fromScale(0.12, 0)
    }, {
        Text = createElement("TextLabel", {
            BackgroundTransparency = 1,
            TextScaled = true,
            Size = UDim2.new(1, 0, 1, 0),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Font = Enum.Font.FredokaOne,
            TextXAlignment = Enum.TextXAlignment.Center,
            Text = tostring(#self.props.userIds) .. "/" .. tostring(TradeConsts.MAX_TRADE_SERVER_SIZE),
            TextColor3 = Color3.fromHex("5cc76d")
        })
    })
    containerChildren.ServerPlayersContainer = createElement(PaddedContainer, {
        backgroundTransparency = 1,
        paddingLeft = 0.5,
        paddingRight = 0.5,
        size = UDim2.fromScale(0.81, 1),
        position = UDim2.fromScale(0.19, 0)
    }, {
        Scrolling = createElement(ScrollingGrid, {
            exposePaddedContainerProps = true,
            rowsPerPage = 1,
            colsPerRow = 17,
            component = Avatar,
            items = items
        })
    })
    children.Container = createElement(PaddedContainer, containerProps, containerChildren)

    return createElement("Frame", props, children)
end

return OtherTradeServerItem
