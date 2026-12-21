local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local EnumSort = require(ReplicatedStorage.Garage.EnumSort)
local TradeCard = require(script.Parent.TradeCard)
local TradeCategory = require(script.Parent.TradeCategory)
local TradeButton = require(script.Parent.TradeButton)
local ScrollingGrid = require(ReplicatedStorage.EzUi.ScrollingGrid)
local store = require(ReplicatedStorage.App.store)
local TradeChat = require(script.Parent.TradeChat)
local TradeInventory = Roact.PureComponent:extend("TradeInventory")

TradeInventory.defaultProps = {
    cornerPixel = 4,
    sortEnabled = true,
    displayName = "",
    size = UDim2.new(1, 0, 1, 0),
    position = UDim2.new(0, 0, 0, 0)
}

function TradeInventory.init(self)
    self.itemDefaults = {
        cornerPixel = self.props.cornerPixel,
        onClick = self.props.onClickItem,
        onCardFlipped = self.props.onCardFlipped
    }
end

function TradeInventory.render(self)
    local cornerPixel = self.props.cornerPixel
    local backgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    local text = if self.props.sortId == EnumSort.Alphabetical then "ALPHABETICAL"
        elseif self.props.sortId == EnumSort.Newest then "RECENT"
        elseif self.props.sortId == EnumSort.Price then "EXPENSIVE"
        elseif self.props.sortId == EnumSort.Popular then "HIGH DEMAND"
        else nil
    local t1 = {}

    for _, category in ipairs(self.props.categories) do
        table.insert(t1, {
            itemType = category.match.itemType,
            title = category.categoryTitle,
            onClick = function()
                if self.props.onClickCategory then
                    self.props.onClickCategory(category)
                end
            end,
            selected = category == self.props.category
        })
    end

    local items = {}

    if self.props.inventoryPlayers then
        for _, player in self.props.inventoryPlayers.allPlayers do
            table.insert(items, {
                title = player.DisplayName,
                onClick = function()
                    if self.props.onClickInventoryPlayer and player ~= self.props.inventoryPlayers.selectedPlayer then
                        self.props.onClickInventoryPlayer(player)
                    end
                end,
                selected = player == self.props.inventoryPlayers.selectedPlayer
            })
        end
    end

    local children = {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = 1.6
        }),
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, cornerPixel)
        }),
        Header = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundColor3 = backgroundColor3,
            Size = UDim2.new(0.984375, 0, 0.08, 0),
            Position = UDim2.new(0.0078125, 0, 0.0125, 0)
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0, cornerPixel)
            }),
            Title = createElement("Frame", {
                BackgroundTransparency = 1,
                BackgroundColor3 = Color3.new(1, 0, 0),
                Size = UDim2.new(0.4875, 0, 1, 0),
                Position = UDim2.new(0.0125, 0, 0, 0)
            }, {
                Text = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    LineHeight = 1,
                    TextScaled = true,
                    Size = UDim2.new(1, 0, 1, 0),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    TextColor3 = Color3.new(1, 1, 1),
                    Text = ("%s's Inventory"):format(self.props.inventoryPlayers
                        and self.props.inventoryPlayers.selectedPlayer
                        and self.props.inventoryPlayers.selectedPlayer.DisplayName or "Player"),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Font = Enum.Font.Bangers
                })
            }),
            Input = createElement("Frame", {
                BackgroundTransparency = 0.6666666666666666,
                BackgroundColor3 = Color3.new(0.1, 0.1, 0.1),
                Size = UDim2.new(0.2, 0, 0.7, 0),
                Position = UDim2.new(0.65, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5)
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0.125, 0)
                }),
                UIStroke = createElement("UIStroke", {
                    Thickness = 3,
                    Color = Color3.new(1, 1, 1)
                }),
                Box = createElement("TextBox", {
                    Size = UDim2.new(0.9, 0, 0.8, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0.5, 0, 0.6, 0),
                    BackgroundTransparency = 1,
                    TextScaled = true,
                    Font = Enum.Font.LuckiestGuy,
                    TextColor3 = Color3.new(1, 1, 1),
                    PlaceholderText = "SEARCH ITEMS...",
                    Text = "",
                    [Roact.Ref] = self.boxRef,
                    [Roact.Change.Text] = function(p3)
                        local v1 = p3.Text:upper():gsub("[^%w%s]", "")

                        p3.Text = v1
                        store:dispatch({
                            type = "setTradeInventorySearchText",
                            value = v1
                        })
                    end
                })
            }),
            SortContainer = self.props.sortEnabled and createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0.75, 0),
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(0.99, 0, 0.5, 0)
            }, {
                AspectRatio = createElement("UIAspectRatioConstraint", {
                    AspectRatio = 6
                }),
                Left = createElement("Frame", {
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0.3, 0, 1, 0)
                }, {
                    Title = createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        Text = "SORT:",
                        LineHeight = 0.95,
                        TextScaled = true,
                        ZIndex = 1,
                        Size = UDim2.new(1, 0, 0.8, 0),
                        Position = UDim2.new(0, 0, 0.5, 0),
                        AnchorPoint = Vector2.new(0, 0.5),
                        Font = Enum.Font.Bangers,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextColor3 = Color3.new(1, 1, 1)
                    })
                }),
                Right = createElement("Frame", {
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    BackgroundColor3 = Color3.new(1, 1, 0),
                    Size = UDim2.new(0.7, 0, 1, 0),
                    Position = UDim2.new(0.3, 0, 0, 0)
                }, {
                    Container = createElement("TextButton", {
                        Text = "",
                        BackgroundTransparency = 0,
                        BorderSizePixel = 0,
                        BackgroundColor3 = Color3.new(1, 1, 1),
                        Size = UDim2.new(1, 0, 1, 0),
                        Position = UDim2.new(0, 0, 0, 0),
                        [Roact.Event.Activated] = function()
                            self.props.onSelectSort(self.props.sortId)
                        end
                    }, {
                        UICorner = createElement("UICorner", {
                            CornerRadius = UDim.new(0, cornerPixel)
                        }),
                        Title = createElement("TextLabel", {
                            BackgroundTransparency = 1,
                            BorderSizePixel = 0,
                            LineHeight = 0.95,
                            TextScaled = true,
                            ZIndex = 1,
                            Size = UDim2.new(0.9, 0, 0.8, 0),
                            Position = UDim2.new(0.5, 0, 0.5, 0),
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            Text = text,
                            Font = Enum.Font.Bangers,
                            TextXAlignment = Enum.TextXAlignment.Center,
                            TextColor3 = Color3.new(0, 0, 0)
                        })
                    })
                })
            })
        }),
        OtherPlayerInventoryContainers = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundTransparency = 0,
            BackgroundColor3 = backgroundColor3,
            Size = UDim2.new(0.13828125, 0, 1, 0),
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(-0.0078125, 0, 0, 0),
            Visible = not self.props.tradeActive
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0, cornerPixel)
            }),
            ScrollingGrid = createElement(ScrollingGrid, {
                aspectRatio = 0.2800632911392405,
                paddingRatio = 17.700000000000003,
                rowsPerPage = 14,
                colsPerRow = 1,
                component = TradeCategory,
                itemDefaults = {
                    cornerPixel = cornerPixel
                },
                items = items
            })
        }),
        ItemTypesContainer = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundColor3 = backgroundColor3,
            Size = UDim2.new(0.13828125, 0, 0.79, 0),
            Position = UDim2.new(0.0078125, 0, 0.10500000000000001, 0)
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0, cornerPixel)
            }),
            ScrollingGrid = createElement(ScrollingGrid, {
                aspectRatio = 0.2800632911392405,
                paddingRatio = 17.700000000000003,
                rowsPerPage = 12,
                colsPerRow = 1,
                component = TradeCategory,
                itemDefaults = {
                    cornerPixel = cornerPixel
                },
                items = t1
            })
        }),
        ItemsContainer = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundColor3 = backgroundColor3,
            Size = UDim2.new(0.83828125, 0, 0.79, 0),
            Position = UDim2.new(0.15390625, 0, 0.10500000000000001, 0)
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0, cornerPixel)
            }),
            ScrollingGrid = createElement(ScrollingGrid, {
                aspectRatio = 1.6977848101265822,
                paddingRatio = 107.30000000000001,
                rowsPerPage = 3,
                colsPerRow = 7,
                component = TradeCard,
                itemDefaults = self.itemDefaults,
                items = self.props.items,
                metadata = self.props.itemMetadata
            })
        }),
        Footer = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundColor3 = backgroundColor3,
            Size = UDim2.new(0.984375, 0, 0.08, 0),
            Position = UDim2.new(0.0078125, 0, 0.9075, 0)
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0, cornerPixel)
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
                PaddingTop = UDim.new(0.15625, 0),
                PaddingBottom = UDim.new(0.15625, 0)
            }),
            Button1 = createElement(TradeButton, {
                layoutOrder = 1,
                text = "Back",
                backgroundColor = Color3.fromRGB(255, 58, 43),
                onClick = self.props.onClickExit
            })
        })
    }

    if self.props.showChat then
        children.Chat = createElement(TradeChat, {
            aspectRatio = 0.4,
            verticalPaddingRatio = 80,
            size = UDim2.new(0.25, 0, 1, 0),
            position = UDim2.new(1.0078125, 0, 0, 0),
            messages = self.props.tradeChatMessages
        })
    end

    return createElement("Frame", {
        BorderSizePixel = 0,
        BackgroundTransparency = 0.8,
        BackgroundColor3 = Color3.new(0, 0, 0),
        Size = self.props.size,
        Position = self.props.position,
        AnchorPoint = self.props.anchorPoint
    }, children)
end

return TradeInventory
