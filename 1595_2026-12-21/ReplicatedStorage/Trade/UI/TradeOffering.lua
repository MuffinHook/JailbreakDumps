local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local Maid = require(ReplicatedStorage.Std.Maid)
local Interval = require(ReplicatedStorage.Std.Interval)
local ColorUtils = require(ReplicatedStorage.Std.ColorUtils)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local Grid = require(ReplicatedStorage.EzUi.Grid)
local TradeConsts = require(ReplicatedStorage.Trade.TradeConsts)
local TradeButton = require(script.Parent.TradeButton)
local TradeCard = require(script.Parent.TradeCard)
local TradeChat = require(script.Parent.TradeChat)
local PlayerTitle = require(script.Parent.PlayerTitle)
local TradeOffering = Roact.PureComponent:extend("TradeOffering")

TradeOffering.defaultProps = {
    size = UDim2.new(1, 0, 1, 0)
}

function TradeOffering.init(self)
    self.maid = Maid.new()
    self.arrowSine, self.updateArrowSine = Roact.createBinding(0)
end

function TradeOffering.render(self)
    local color = Color3.new(0.2, 0.2, 0.2)

    if self.props.traderMe.ready then
        color = Color3.fromRGB(0, 153, 59)
    end

    if self.props.traderMe.accepted then
        color = ColorUtils.brightenBy(color, -0.5)
    end

    local color2 = Color3.new(0.2, 0.2, 0.2)

    if self.props.traderThem.ready then
        color2 = Color3.fromRGB(0, 153, 59)
    end

    if self.props.traderThem.accepted then
        color2 = ColorUtils.brightenBy(color2, -0.5)
    end

    local items = {}

    for i = 1, TradeConsts.MAX_OFFER_ITEMS do
        local numOfferItems = #self.props.traderMe.offerItems

        if i <= numOfferItems then
            table.insert(
                items,
                Dictionary.merge(self.props.traderMe.offerItems[i], {
                    onClick = function()
                        self.props.removeTraderMeOfferItem(i)
                    end
                })
            )
        elseif i == numOfferItems + 1 and not self.props.traderMe.ready then
            table.insert(items, {
                showPlus = true,
                onClick = self.props.promptInventory,
                onCardFlipped = self.props.onCardFlipped
            })
        else
            table.insert(items, {
                blank = true
            })
        end
    end

    local offerItems = {}

    for i2 = 1, TradeConsts.MAX_OFFER_ITEMS do
        local offerItem = self.props.traderThem.offerItems[i2]

        if not offerItem then
            offerItem = {
                blank = true
            }
            offerItem.onCardFlipped = self.props.onCardFlipped
        end

        table.insert(offerItems, offerItem)
    end

    local text = self.props.traderMe.accepted and "Waiting..."
        or self.props.traderMe.ready and self.props.traderThem.ready and "Accept"
        or self.props.traderMe.ready and "Unready"
        or "Ready"

    if self.state.primaryButtonCountdown ~= nil then
        text ..= " (" .. tostring(self.state.primaryButtonCountdown) .. ")"
    end

    return createElement("Frame", {
        BorderSizePixel = 0,
        BackgroundTransparency = 0.8,
        BackgroundColor3 = Color3.new(0, 0, 0),
        Size = self.props.size,
        Position = self.props.position,
        AnchorPoint = self.props.anchorPoint
    }, {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = 1.6
        }),
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        Offerings = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            BackgroundColor3 = Color3.new(1, 1, 1),
            Size = UDim2.new(0.984375, 0, 0.8797851562500001, 0),
            Position = UDim2.new(0.0078125, 0, 0.0125, 0)
        }, {
            Arrow1 = createElement("ImageLabel", {
                BackgroundTransparency = 1,
                Image = "rbxassetid://9529821938",
                ImageColor3 = color,
                Size = UDim2.new(0.13986013986013987, 0, 0.07459207459207459, 0),
                Position = self.arrowSine:map(function(p3)
                    return UDim2.new(0, 0, 0.4627039627039627 - 0.07459207459207459 * p3 - 0.005, 0)
                end)
            }),
            Arrow2 = createElement("ImageLabel", {
                BackgroundTransparency = 1,
                Image = "rbxassetid://9529821938",
                Rotation = 180,
                ImageColor3 = color2,
                Size = UDim2.new(0.13986013986013987, 0, 0.07459207459207459, 0),
                Position = self.arrowSine:map(function(p4)
                    return UDim2.new(0.8601398601398601, 0, 0.4627039627039627 + 0.07459207459207459 * p4 + 0.005, 0)
                end)
            }),
            Player1Offering = createElement("Frame", {
                BackgroundTransparency = 0,
                BorderSizePixel = 0,
                ZIndex = 3,
                BackgroundColor3 = color,
                Size = UDim2.new(1, 0, 0.4627039627039627, 0),
                Position = UDim2.new(0, 0, 0, 0)
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 4)
                }),
                PlayerTitle = createElement(PlayerTitle, {
                    parentRatio = 3.8690176322418135,
                    aspectRatio = 30,
                    size = UDim2.new(0.984375, 0, 1, 0),
                    position = UDim2.new(0.0078125, 0, 0.030226700251889168, 0),
                    ready = self.props.traderMe.ready,
                    displayName = self.props.traderMe.displayName,
                    userId = self.props.traderMe.userId
                }),
                Cards = createElement("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0.8105793450881612, 0),
                    Position = UDim2.new(0, 0, 0.1894206549118388, 0)
                }, {
                    Grid = createElement(Grid, {
                        aspectRatio = 4.773151025481665,
                        paddingRatio = 128,
                        rowsPerPage = 1,
                        colsPerRow = TradeConsts.MAX_OFFER_ITEMS,
                        component = TradeCard,
                        items = items
                    })
                })
            }),
            Player2Offering = createElement("Frame", {
                BackgroundTransparency = 0,
                BorderSizePixel = 0,
                ZIndex = 3,
                BackgroundColor3 = color2,
                Size = UDim2.new(1, 0, 0.4627039627039627, 0),
                Position = UDim2.new(0, 0, 0.5372960372960373, 0)
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 4)
                }),
                PlayerTitle = createElement(PlayerTitle, {
                    parentRatio = 3.8690176322418135,
                    aspectRatio = 30,
                    size = UDim2.new(0.984375, 0, 1, 0),
                    position = UDim2.new(0.0078125, 0, 0.030226700251889168, 0),
                    ready = self.props.traderThem.ready,
                    displayName = self.props.traderThem.displayName,
                    userId = self.props.traderThem.userId
                }),
                Cards = createElement("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0.8105793450881612, 0),
                    Position = UDim2.new(0, 0, 0.1894206549118388, 0)
                }, {
                    Grid = createElement(Grid, {
                        aspectRatio = 4.773151025481665,
                        paddingRatio = 128,
                        rowsPerPage = 1,
                        colsPerRow = TradeConsts.MAX_OFFER_ITEMS,
                        component = TradeCard,
                        items = offerItems
                    })
                })
            })
        }),
        Info = createElement("Frame", {
            BackgroundTransparency = 1,
            ZIndex = 2,
            Size = UDim2.new(0.6644531250000001, 0, 0.07998046875, 0),
            Position = UDim2.new(0.0078125, 0, 0.9047851562500001, 0)
        }, {
            Title = createElement("Frame", {
                BackgroundTransparency = 1,
                BackgroundColor3 = Color3.new(1, 0, 0),
                Size = UDim2.new(0.9921875, 0, 1, 0),
                Position = UDim2.new(0.0078125, 0, 0, 0)
            }, {
                Text = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    LineHeight = 1,
                    TextScaled = true,
                    Size = UDim2.new(1, 0, 1, 0),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    TextColor3 = Color3.new(1, 1, 1),
                    Text = self.props.infoMessage or "",
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Font = Enum.Font.Bangers
                })
            })
        }),
        Buttons = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundTransparency = 0,
            BackgroundColor3 = Color3.new(0.2, 0.2, 0.2),
            Size = UDim2.new(0.984375, 0, 0.07998046875, 0),
            Position = UDim2.new(0.0078125, 0, 0.9047851562500001, 0)
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0, 4)
            }),
            ListLayout = createElement("UIListLayout", {
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                FillDirection = Enum.FillDirection.Horizontal,
                Padding = UDim.new(0.0078125, 0)
            }),
            Padding = createElement("UIPadding", {
                PaddingLeft = UDim.new(0.0078125, 0),
                PaddingRight = UDim.new(0.0078125, 0),
                PaddingTop = UDim.new(0.15384615384615385, 0),
                PaddingBottom = UDim.new(0.15384615384615385, 0)
            }),
            Button1 = createElement(TradeButton, {
                layoutOrder = 1,
                backgroundColor = Color3.fromRGB(255, 58, 43),
                disabled = self.props.traderMe.accepted and self.props.traderThem.accepted,
                text = if self.props.traderMe.ready and self.props.traderThem.ready then "Decline" else "Exit",
                onClick = if self.props.traderMe.ready and self.props.traderThem.ready then self.props.onClickDecline else self.props.onClickExit
            }),
            Button2 = createElement(TradeButton, {
                layoutOrder = 2,
                backgroundColor = if self.props.traderMe.ready and self.props.traderThem.ready then Color3.fromRGB(0, 200, 90) else Color3.fromRGB(41, 171, 255),
                disabled = self.state.primaryButtonCountdown ~= nil or self.props.traderMe.accepted,
                text = text,
                onClick = if self.props.traderMe.ready and self.props.traderThem.ready then self.props.onClickAccept elseif self.props.traderMe.ready then self.props.onClickUnready else self.props.onClickReady
            })
        }),
        Chat = self.props.showChat ~= nil and createElement(TradeChat, {
            aspectRatio = 0.4,
            verticalPaddingRatio = 80,
            size = UDim2.new(0.25, 0, 1, 0),
            position = UDim2.new(1.0078125, 0, 0, 0),
            messages = self.props.tradeChatMessages
        })
    })
end

function TradeOffering.didUpdate(self, prevProps, _)
    if prevProps.traderMe.ready == self.props.traderMe.ready
        and prevProps.traderThem.ready == self.props.traderThem.ready then
        return
    end

    local startTime = os.clock()

    local function update(p7)
        local v1 = p7 - (os.clock() - startTime)

        if v1 < 0 then
            self:setState({
                primaryButtonCountdown = Roact.None
            })
            self.maid.countdown = nil
        else
            self:setState({
                primaryButtonCountdown = math.ceil(v1)
            })
        end
    end

    if self.props.traderMe.ready and self.props.traderThem.ready then
        update(5)
        self.maid.countdown = Interval.every(1):Connect(function()
            update(5)
        end)
    elseif prevProps.traderMe.ready and not self.props.traderMe.ready then
        update(1)
        self.maid.countdown = Interval.every(1):Connect(function()
            update(1)
        end)
    else
        self:setState({
            primaryButtonCountdown = Roact.None
        })
        self.maid.countdown = nil
    end
end

function TradeOffering.didMount(self)
    self.maid:GiveTask(RunService.Heartbeat:Connect(function()
        local v2 = math.sin(os.clock() * 3) * 0.5 + 0.5

        self.updateArrowSine(v2)
    end))
end

function TradeOffering.willUnmount(self)
    self.maid:DoCleaning()
end

return TradeOffering
