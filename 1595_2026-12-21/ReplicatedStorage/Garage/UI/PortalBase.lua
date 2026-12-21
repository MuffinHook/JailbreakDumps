local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Checkbox = require(ReplicatedStorage.EzUi.Checkbox)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local ScrollingGrid = require(ReplicatedStorage.EzUi.ScrollingGrid)
local SaleConsts = require(ReplicatedStorage.Sale.SaleConsts)
local SaleUtils = require(ReplicatedStorage.Sale.SaleUtils)
local Interval = require(ReplicatedStorage.Std.Interval)
local Maid = require(ReplicatedStorage.Std.Maid)
local CustomizeItem = require(script.Parent.CustomizeItem)
local EnumSort = require(script.Parent.Parent.EnumSort)
local GarageConsts = require(script.Parent.Parent.GarageConsts)
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local PortalBase = Roact.PureComponent:extend("PortalBase")

function PortalBase.init(self)
    self.titleBinding, self.updateTitleBinding = Roact.createBinding(self.props.title)
    self.maid = Maid.new()
    self.searchRef = Roact.createRef()
    self:setState({
        search = "",
        aerialEnabled = false
    })
end

function PortalBase.render(self)
    local portalRatio = self.props.portalRatio
    local paddingRatio = self.props.paddingRatio
    local aspectRatio = portalRatio * 10
    local cornerPixel = self.props.cornerPixel
    local v1 = 1 / (1 / portalRatio - 1 / aspectRatio - 1 / paddingRatio)
    local v2 = 0.125 / aspectRatio
    local v3 = 4.5 / aspectRatio
    local xScale = 1 - v2
    local v4 = 1 - 3 * v2 - v3
    local v5 = 1 - 5 * v2 - 2 * v3
    local v6 = 1 - 7 * v2 - 2 * v3 - 0.75 / aspectRatio
    local text = if self.props.sortId == EnumSort.Alphabetical then "ALPHABETICAL"
        elseif self.props.sortId == EnumSort.Newest then "NEWEST"
        elseif self.props.sortId == EnumSort.Price then "EXPENSIVE"
        elseif self.props.sortId == EnumSort.PriceLow then "LOWEST"
        elseif self.props.sortId == EnumSort.Popular then "POPULAR"
        else nil
    local items = self.props.items
    local metadata = self.props.metadata
    local t1 = {}
    local t2 = {}
    local search = self.state.search
    local aerialEnabled = self.state.aerialEnabled

    local function shouldShow(item, p3, search)
        local v7 = (search or ""):lower():gsub(" ", "")
        local v8 = (item.title or ""):lower():gsub(" ", "")
        local v9 = #v7 > 0
        local v10 = v9 and string.find(v8, v7, 1, true) ~= nil
        local v11 = not self.props.showFavorited or p3.faved
        local v12 = if self.props.showAll then not item.hiddenAll or item.available or p3.owned else item.available or p3.owned
        local v13 = not aerialEnabled and not item.aerialOnly
            or aerialEnabled and item.vehicleType == "Heli"
            or self.props.title ~= "SPAWN"
            or RunUtils.isTradeWorld()

        if v9 then
            return v11 and v12 and v10 and v13
        end

        return v11 and v12 and v13
    end

    for i = 1, #items do
        local item = items[i]
        local v14 = metadata[i]

        if shouldShow(item, v14, search) then
            local v15 = #t1 + 1

            t1[v15] = item
            t2[v15] = v14
        end
    end

    self:_updateTitle()

    local props = {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = 3,
        BackgroundColor3 = Color3.new(1, 1, 1),
        Size = UDim2.new(1, 0, 1, 0)
    }
    local children = {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = portalRatio
        }),
        ListLayout = createElement("UIListLayout", {
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            FillDirection = Enum.FillDirection.Vertical
        })
    }
    local topProps = {
        BackgroundTransparency = 0.4,
        BorderSizePixel = 0,
        LayoutOrder = 1,
        BackgroundColor3 = Color3.new(0.1, 0.1, 0.1),
        Size = UDim2.new(1, 0, 1, 0)
    }
    local topChildren = {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = aspectRatio
        }),
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, cornerPixel)
        }),
        Title = createElement("TextLabel", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            LineHeight = 0.7,
            TextScaled = true,
            ZIndex = 4,
            Size = UDim2.new(0.5, 0, 0.5, 0),
            Position = UDim2.new(0.25 / aspectRatio, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0, 0.5),
            Text = self.titleBinding,
            Font = Enum.Font.LuckiestGuy,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = if self.props.title == SaleConsts.CATEGORY_NAME then Color3.new(1, 0.1, 0.1) else Color3.fromRGB(98, 222, 253)
        }, {
            UIStroke = createElement("UIStroke", {
                Thickness = 1,
                Color = Color3.new(0, 0, 0)
            })
        }),
        OwnedCheckbox = self.props.sortEnabled and createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0.75, 0),
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(v6, 0, 0.5, 0)
        }, {
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = 2
            }),
            Left = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundTransparency = 1,
                Size = UDim2.new(0.4, 0, 1, 0)
            }, {
                Title = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Text = "ALL:",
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
                Size = UDim2.new(0.5, 0, 1, 0),
                Position = UDim2.new(0.5, 0, 0, 0)
            }, {
                Checkbox = createElement(Checkbox, {
                    size = UDim2.new(1, 0, 1, 0),
                    value = self.props.showAll,
                    onChecked = self.props.onToggleAll
                })
            })
        })
    }

    topChildren.FavoritedCheckbox = self.props.sortEnabled and createElement("Frame", {
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0.75, 0),
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(v5, 0, 0.5, 0)
    }, {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = 1
        }),
        Star = createElement("ImageButton", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 1, 0),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            ImageColor3 = (self.props.showFavorited or self.state.favHover) and Color3.fromRGB(255, 251, 0)
                or Color3.new(0.7, 0.7, 0.7),
            Image = "rbxassetid://8552830996",
            ZIndex = 10,
            [Roact.Event.MouseEnter] = function()
                self:setState({
                    favHover = true
                })
            end,
            [Roact.Event.MouseLeave] = function()
                self:setState({
                    favHover = false
                })
            end,
            [Roact.Event.SelectionGained] = function()
                self:setState({
                    favHover = true
                })
            end,
            [Roact.Event.SelectionLost] = function()
                self:setState({
                    favHover = false
                })
            end,
            [Roact.Event.Activated] = self.props.onToggleFavorited
        })
    })
    topChildren.SortContainer = self.props.sortEnabled and createElement("Frame", {
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0.75, 0),
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(v4, 0, 0.5, 0)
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
    topChildren.SearchContainer = self.props.sortEnabled and createElement("Frame", {
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0.75, 0),
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(xScale, 0, 0.5, 0)
    }, {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = 6
        }),
        SearchBox = createElement("TextBox", {
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.new(1, 1, 1),
            Size = UDim2.new(1, 0, 1, 0),
            Position = UDim2.new(0, 0, 0, 0),
            PlaceholderText = "Search...",
            Text = "",
            Font = Enum.Font.Bangers,
            TextScaled = true,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextColor3 = Color3.new(0, 0, 0),
            PlaceholderColor3 = Color3.new(0.5, 0.5, 0.5),
            ZIndex = 1,
            [Roact.Ref] = self.searchRef
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0, cornerPixel)
            })
        })
    })
    children.Top = createElement("Frame", topProps, topChildren)
    children.Padding1 = createElement("Frame", {
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        LayoutOrder = 2,
        BackgroundColor3 = Color3.new(1, 0, 0),
        Size = UDim2.new(1, 0, 1, 0)
    }, {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = paddingRatio
        })
    })
    children.Body = createElement("Frame", {
        BackgroundTransparency = 0.4,
        BorderSizePixel = 0,
        LayoutOrder = 3,
        BackgroundColor3 = Color3.new(0.1, 0.1, 0.1),
        Size = UDim2.new(1, 0, 1, 0)
    }, {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = v1
        }),
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, cornerPixel)
        }),
        BodyContent = self.props.bodyElement,
        ScrollingGrid = not self.props.bodyElement and createElement(ScrollingGrid, {
            aspectRatio = v1,
            paddingRatio = paddingRatio,
            component = CustomizeItem,
            items = t1,
            metadata = t2,
            onSelectItem = self.props.onSelectItem,
            colsPerRow = self.props.colsPerRow,
            rowsPerPage = self.props.rowsPerPage
        })
    })

    return createElement("Frame", props, children)
end

function PortalBase._updateTitle(self)
    if self.props.title == SaleConsts.CATEGORY_NAME then
        self.updateTitleBinding(SaleConsts.CATEGORY_NAME .. ": " .. SaleUtils.formatRemaining(SaleUtils.getTimeToNextSale()))
    else
        self.updateTitleBinding(self.props.title)
    end
end

function PortalBase.didMount(self)
    self.maid.updateTitle = Interval.every(1):Connect(function()
        self:_updateTitle()
    end)

    local value = self.searchRef:getValue()

    if value then
        self.maid:GiveTask(value:GetPropertyChangedSignal("Text"):Connect(function()
            self.maid.searchDelay = task.delay(0.1, function()
                self:setState({
                    search = value.Text
                })
            end)
        end))
    end

    if Players.LocalPlayer then
        self.maid:GiveTask(Players.LocalPlayer:GetAttributeChangedSignal(GarageConsts.AERIAL_SPAWN_ATTR_NAME):Connect(function()
            self:setState({
                aerialEnabled = Players.LocalPlayer:GetAttribute(GarageConsts.AERIAL_SPAWN_ATTR_NAME) == true
            })
        end))

        if self.state.aerialEnabled ~= Players.LocalPlayer:GetAttribute(GarageConsts.AERIAL_SPAWN_ATTR_NAME) then
            self:setState({
                aerialEnabled = Players.LocalPlayer:GetAttribute(GarageConsts.AERIAL_SPAWN_ATTR_NAME) == true
            })
        end
    end
end

function PortalBase.willUnmount(self)
    self.maid:DoCleaning()
end

return RoactRodux.connect(function(state, _)
    return {
        sortId = state.garageSort
    }
end, function(dispatch)
    return {
        onSelectSort = function(p8)
            local n1 = 0

            for _ in EnumSort:GetEnumItems() do
                n1 += 1
            end

            dispatch({
                type = "setSort",
                id = p8 % n1 + 1
            })
        end
    }
end)(PortalBase)
