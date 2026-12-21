local ReplicatedStorage = game:GetService("ReplicatedStorage")
local store = require(ReplicatedStorage.App.store)
local OtherTradeServerItem = require(script.Parent.OtherTradeServerItem)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local PaddedContainer = require(ReplicatedStorage.EzUi.PaddedContainer)
require(ReplicatedStorage.EzUi.ScrollingGrid)
local paddedScrollingGrid = require(ReplicatedStorage.EzUi.paddedScrollingGrid)
local OtherTradeServerList = Roact.PureComponent:extend("OtherTradeServerList")

OtherTradeServerList.defaultProps = {
    verticalPaddingRatio = 96,
    aspectRatio = 1.7777777777777777
}

function OtherTradeServerList.render(self)
    if not self.props.visible then
        return
    end

    local children = {}

    if not self.props.otherTradeServerInfo then
        return
    end

    local otherTradeServerInfo = table.clone(self.props.otherTradeServerInfo)

    table.sort(otherTradeServerInfo, function(a, b)
        return #a.userIds < #b.userIds
    end)
    children.Header = createElement(PaddedContainer, {
        backgroundTransparency = 0,
        paddingTop = 0,
        paddingBottom = 0.5,
        paddingLeft = 0,
        paddingRight = 0,
        backgroundColor = Color3.fromRGB(57, 58, 65),
        size = UDim2.new(1, 0, 0.15, 0)
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 6)
        }),
        TitleContainer = createElement(PaddedContainer, {
            backgroundTransparency = 1,
            size = UDim2.new(0.7, 0, 1, 0)
        }, {
            Text = createElement("TextLabel", {
                BackgroundTransparency = 1,
                Text = "FIND A TRADE SERVER",
                LineHeight = 1,
                TextScaled = true,
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Font = Enum.Font.FredokaOne,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = Color3.fromHex("489ff8")
            })
        }),
        CloseContainer = createElement(PaddedContainer, {
            backgroundTransparency = 1,
            backgroundColor = Color3.fromHex("eb4d39"),
            size = UDim2.new(0.15, 0, 1, 0),
            position = UDim2.new(0.85, 0, 0, 0)
        }, {
            TextButton = createElement("TextButton", {
                BackgroundTransparency = 0,
                BackgroundColor3 = Color3.fromHex("eb4d39"),
                Size = UDim2.new(1, 0, 1, 0),
                Font = Enum.Font.FredokaOne,
                TextXAlignment = Enum.TextXAlignment.Center,
                Text = "CLOSE",
                LineHeight = 1,
                TextScaled = true,
                TextColor3 = Color3.fromHex("ffffff"),
                [Roact.Event.Activated] = function()
                    store:dispatch({
                        type = "setOtherTradeServerListVisible",
                        value = false
                    })
                end
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 6)
                })
            })
        })
    })
    children.Body = createElement(PaddedContainer, {
        backgroundTransparency = 0,
        paddingTop = 0,
        paddingBottom = 0,
        paddingLeft = 0,
        paddingRight = 0,
        backgroundColor = Color3.new(0.2, 0.2, 0.2),
        position = UDim2.new(0, 0, 0.15, 0),
        size = UDim2.new(1, 0, 0.85, 0)
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 6)
        }),
        Scrolling = paddedScrollingGrid({
            rowsPerPage = 7,
            colsPerRow = 1,
            component = OtherTradeServerItem,
            items = otherTradeServerInfo,
            itemDefaults = {
                onJoinOtherTradeServer = self.props.onJoinOtherTradeServer
            }
        })
    })

    local element = createElement(PaddedContainer, {
        backgroundTransparency = 1,
        exposePaddedContainerProps = true,
        aspectRatio = self.props.aspectRatio,
        verticalPaddingRatio = self.props.verticalPaddingRatio
    }, children)

    return createElement("Frame", {
        BackgroundTransparency = 1,
        Size = self.props.size,
        Position = self.props.position,
        AnchorPoint = Vector2.new(0.5, 0.5)
    }, {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = self.props.aspectRatio
        }),
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        Container = element
    })
end

return OtherTradeServerList
