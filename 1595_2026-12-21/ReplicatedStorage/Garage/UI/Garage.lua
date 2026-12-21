local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local Roact = require(ReplicatedStorage.Roact)
local SaleConsts = require(ReplicatedStorage.Sale.SaleConsts)
local createElement = Roact.createElement
local Receipt = require(script.Parent.Receipt)
local Categories = require(script.Parent.Categories)
local Lite = require(script.Parent.Lite)
local RoundButton = require(script.Parent.RoundButton)
local CashBar = require(script.Parent.CashBar)
local PortalCustomize = require(script.Parent.PortalCustomize)
local PortalLicensePlate = require(script.Parent.PortalLicensePlate)
local PortalSpawn = require(script.Parent.PortalSpawn)
local PortalSaves = require(script.Parent.PortalSaves)
local Garage = Roact.PureComponent:extend("Garage")

Garage.defaultProps = {
    size = UDim2.new(1, 0, 1, 0)
}

function Garage.init(self)
    self:setState({
        showAll = false,
        showFavorited = false
    })
    self.toggleAll = function()
        self:setState({
            showAll = not self.state.showAll
        })
    end
    self.toggleFavorited = function()
        self:setState({
            showFavorited = not self.state.showFavorited
        })
    end
end

function Garage.render(self)
    if self.props.disabled then
        return
    end

    local v1 = false

    if self.props.page == "Saves" then
        local v4 = self.props.receipt[1]

        if v4 then
            v1 = self.props.saves[v4.name]
        end
    end

    local v2 = if v1 then 3 else 2
    local aspectRatio = 1 / (v2 / 6.678733031674209 + (v2 - 1) / 39.36)
    local mainRatio = 1 / (2.4390243902439024 - (0.17597578573188333 + 1 / aspectRatio + 0.0508130081300813))
    local t1 = {}
    local v3

    if self.props.page == "Spawn" then
        v3 = PortalSpawn
        t1.onClickSpawnVehicle = self.props.onClickSpawnVehicle
        t1.onAttemptPurchaseVehicle = self.props.onAttemptPurchaseVehicle
        t1.colsPerRow = self.props.colsPerRow
        t1.rowsPerPage = self.props.rowsPerPage
    elseif self.props.page == "Customize" then
        if self.props.category == "LicensePlate" then
            v3 = PortalLicensePlate
            t1.attemptBuyItem = self.props.attemptBuyItem
        else
            v3 = PortalCustomize
            t1.attemptEquipItem = self.props.attemptEquipItem
        end

        t1.colsPerRow = self.props.colsPerRow
        t1.rowsPerPage = self.props.rowsPerPage

        if self.props.category == SaleConsts.CATEGORY_NAME then
            t1.colsPerRow = 6
            t1.rowsPerPage = 1.5
        end
    elseif self.props.page == "Saves" then
        v3 = PortalSaves
    end

    t1.attemptFavoriteItem = self.props.attemptFavoriteItem
    t1.showAll = self.state.showAll
    t1.onToggleFavorited = self.toggleFavorited
    t1.showFavorited = self.state.showFavorited
    t1.onToggleAll = self.toggleAll
    assert(v3 ~= nil, "missing Portal for this page")

    local categories = if self.props.page == "Customize" then createElement(Categories, {
        mainRatio = 0.6346339890357949,
        layoutOrder = 5,
        cornerPixel = 4,
        paddingRatio = 78.72,
        categoriesPerPage = self.props.categoriesPerPage
    }) elseif self.props.page == "Spawn" then createElement(Lite, {
        mainRatio = 0.6346339890357949,
        layoutOrder = 5,
        cornerPixel = 4,
        paddingRatio = 39.36,
        upgraded = self.props.premium,
        inPhysical = self.props.inPhysical,
        getRemainingDebounce = self.props.getRemainingDebounce,
        onRequestPremiumUpgrade = self.props.onRequestPremiumUpgrade
    }) else createElement("Frame", {
        BorderSizePixel = 0,
        BackgroundTransparency = 0,
        LayoutOrder = 5,
        BackgroundColor3 = Color3.new(0.1, 0.1, 0.1),
        Size = UDim2.new(1, 0, 1, 0)
    }, {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = 0.6346339890357949
        }),
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        })
    })

    return createElement("Frame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        BackgroundColor3 = Color3.new(1, 1, 1),
        Size = self.props.size,
        Position = self.props.position,
        AnchorPoint = self.props.anchorPoint
    }, {
        ListLayout = createElement("UIListLayout", {
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            FillDirection = Enum.FillDirection.Horizontal
        }),
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = 3
        }),
        Left = createElement("Frame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            LayoutOrder = 1,
            BackgroundColor3 = Color3.new(1, 1, 1),
            Size = UDim2.new(0.13666666666666666, 0, 1, 0)
        }, {
            ListLayout = createElement("UIListLayout", {
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                FillDirection = Enum.FillDirection.Vertical
            }),
            Title = createElement("Frame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                LayoutOrder = 1,
                BackgroundColor3 = Color3.new(1, 1, 1),
                Size = UDim2.new(1, 0, 1, 0)
            }, {
                AspectRatio = createElement("UIAspectRatioConstraint", {
                    AspectRatio = 3.2
                }),
                Title = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    Text = "GARAGE",
                    LineHeight = 1,
                    TextScaled = true,
                    Size = UDim2.new(1.1, 0, 1.1, 0),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Font = Enum.Font.Bangers,
                    TextColor3 = Color3.new(1, 1, 1)
                }, {
                    UIStroke = createElement("UIStroke", {
                        Thickness = 3,
                        Color = Color3.new(0, 0, 0)
                    })
                })
            }),
            Padding2 = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundTransparency = 1,
                LayoutOrder = 2,
                BackgroundColor3 = Color3.new(1, 0, 0),
                Size = UDim2.new(1, 0, 1, 0)
            }, {
                AspectRatio = createElement("UIAspectRatioConstraint", {
                    AspectRatio = 39.36
                })
            }),
            ChoosePage = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundTransparency = 1,
                LayoutOrder = 3,
                BackgroundColor3 = Color3.new(1, 1, 1),
                Size = UDim2.new(1, 0, 1, 0)
            }, {
                AspectRatio = createElement("UIAspectRatioConstraint", {
                    AspectRatio = 2
                }),
                ListLayout = createElement("UIListLayout", {
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    FillDirection = Enum.FillDirection.Vertical
                }),
                Spawn = createElement(RoundButton, {
                    aspectRatio = 6.678733031674209,
                    layoutOrder = 1,
                    title = "SPAWN",
                    color = self.props.page == "Spawn" and Color3.fromRGB(98, 222, 253) or Color3.new(0.1, 0.1, 0.1),
                    onClick = function()
                        self.props.onSelectPage({
                            pageName = "Spawn",
                            sortId = self.props.sortId,
                            garageOwned = self.props.saves
                        })
                    end
                }),
                Padding1 = createElement("Frame", {
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    LayoutOrder = 2,
                    BackgroundColor3 = Color3.new(1, 0, 0),
                    Size = UDim2.new(1, 0, 1, 0)
                }, {
                    AspectRatio = createElement("UIAspectRatioConstraint", {
                        AspectRatio = 39.36
                    })
                }),
                Customize = createElement(RoundButton, {
                    aspectRatio = 6.678733031674209,
                    layoutOrder = 3,
                    title = "CUSTOMIZE",
                    locked = not (self.props.inPhysical or self.props.premium) or nil,
                    disabled = not (self.props.inPhysical or self.props.premium),
                    color = self.props.page == "Customize" and Color3.fromRGB(98, 222, 253) or Color3.new(0.1, 0.1, 0.1),
                    onClick = function()
                        if not self.props.inVehicle then
                            self.props.notify("Enter a vehicle to customize it!")
                        elseif not (self.props.inPhysical or self.props.premium) then
                            self.props.notify("Head to a garage (or buy premium) to customize!")
                        else
                            self.props.onSelectPage({
                                pageName = "Customize",
                                sortId = self.props.sortId,
                                categoryName = self.props.category
                            })
                        end
                    end
                }),
                Padding2 = createElement("Frame", {
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    LayoutOrder = 4,
                    BackgroundColor3 = Color3.new(1, 0, 0),
                    Size = UDim2.new(1, 0, 1, 0)
                }, {
                    AspectRatio = createElement("UIAspectRatioConstraint", {
                        AspectRatio = 39.36
                    })
                }),
                Saves = createElement(RoundButton, {
                    aspectRatio = 6.678733031674209,
                    layoutOrder = 5,
                    title = "SAVES",
                    locked = not (self.props.inPhysical or self.props.premium) or nil,
                    disabled = not (self.props.inPhysical or self.props.premium),
                    color = self.props.page == "Saves" and Color3.fromRGB(98, 222, 253) or Color3.new(0.1, 0.1, 0.1),
                    onClick = function()
                        if not self.props.inVehicle then
                            self.props.notify("Enter a vehicle to use saves!")
                        elseif not (self.props.inPhysical or self.props.premium) then
                            self.props.notify("Head to a garage (or buy premium) to use saves!")
                        else
                            self.props.onSelectPage({
                                pageName = "Saves",
                                sortId = self.props.sortId,
                                garageSaves = self.props.saves
                            })
                        end
                    end
                })
            }),
            Padding3 = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundTransparency = 1,
                LayoutOrder = 4,
                BackgroundColor3 = Color3.new(1, 0, 0),
                Size = UDim2.new(1, 0, 1, 0)
            }, {
                AspectRatio = createElement("UIAspectRatioConstraint", {
                    AspectRatio = 39.36
                })
            }),
            Categories = categories
        }),
        LeftPadding = createElement("Frame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            LayoutOrder = 2,
            BackgroundColor3 = Color3.new(1, 0, 0),
            Size = UDim2.new(1, 0, 1, 0)
        }, {
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = 0.010416666666666666
            })
        }),
        Center = createElement("Frame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            LayoutOrder = 3,
            BackgroundColor3 = Color3.new(1, 1, 1),
            Size = UDim2.new(0.7197222222222223, 0, 1, 0)
        }, {
            ListLayout = createElement("UIListLayout", {
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                FillDirection = Enum.FillDirection.Vertical
            }),
            Top = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundTransparency = 1,
                LayoutOrder = 1,
                BackgroundColor3 = Color3.new(1, 1, 1),
                Size = UDim2.new(1, 0, 1, 0)
            }, {
                AspectRatio = createElement("UIAspectRatioConstraint", {
                    AspectRatio = 29.92605
                }),
                CashBar = createElement(CashBar, {
                    mainRatio = 29.92605,
                    cash = self.props.cash,
                    promptCashPurchase = self.props.promptCashPurchase
                })
            }),
            Padding1 = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundTransparency = 1,
                LayoutOrder = 2,
                BackgroundColor3 = Color3.new(1, 0, 0),
                Size = UDim2.new(1, 0, 1, 0)
            }, {
                AspectRatio = createElement("UIAspectRatioConstraint", {
                    AspectRatio = 207.28
                })
            }),
            Portal = createElement(
                v3,
                Dictionary.merge({
                    portalRatio = 2.3534863602850824,
                    paddingRatio = 207.28,
                    cornerPixel = 4,
                    items = self.props.items,
                    owned = self.props.owned,
                    equipped = self.props.equipped,
                    saves = self.props.saves
                }, t1)
            )
        }),
        RightPadding = createElement("Frame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            LayoutOrder = 4,
            BackgroundColor3 = Color3.new(1, 0, 0),
            Size = UDim2.new(1, 0, 1, 0)
        }, {
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = 0.010416666666666666
            })
        }),
        Right = createElement("Frame", {
            BackgroundTransparency = 1,
            LayoutOrder = 5,
            BackgroundColor3 = Color3.new(1, 1, 1),
            Size = UDim2.new(0.13666666666666666, 0, 1, 0)
        }, {
            ListLayout = createElement("UIListLayout", {
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                FillDirection = Enum.FillDirection.Vertical
            }),
            Top = createElement("Frame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                LayoutOrder = 1,
                BackgroundColor3 = Color3.new(1, 1, 1),
                Size = UDim2.new(1, 0, 1, 0)
            }, {
                AspectRatio = createElement("UIAspectRatioConstraint", {
                    AspectRatio = 5.682599999999999
                })
            }),
            Padding1 = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundTransparency = 1,
                LayoutOrder = 2,
                BackgroundColor3 = Color3.new(1, 0, 0),
                Size = UDim2.new(1, 0, 1, 0)
            }, {
                AspectRatio = createElement("UIAspectRatioConstraint", {
                    AspectRatio = 39.36
                })
            }),
            Receipt = createElement(Receipt, {
                cornerPixel = 4,
                paddingRatio = 39.36,
                layoutOrder = 6,
                mainRatio = mainRatio,
                showTotal = self.props.page == "Customize",
                receipt = self.props.receipt,
                owned = self.props.owned
            }),
            Padding3 = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundTransparency = 1,
                LayoutOrder = 7,
                BackgroundColor3 = Color3.new(1, 0, 0),
                Size = UDim2.new(1, 0, 1, 0)
            }, {
                AspectRatio = createElement("UIAspectRatioConstraint", {
                    AspectRatio = 39.36
                })
            }),
            Buttons = createElement("Frame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                LayoutOrder = 8,
                BackgroundColor3 = Color3.new(0, 1, 0),
                Size = UDim2.new(1, 0, 1, 0)
            }, {
                AspectRatio = createElement("UIAspectRatioConstraint", {
                    AspectRatio = aspectRatio
                }),
                ListLayout = createElement("UIListLayout", {
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    FillDirection = Enum.FillDirection.Vertical
                }),
                Delete = v1 and createElement(RoundButton, {
                    aspectRatio = 6.678733031674209,
                    layoutOrder = 1,
                    title = "Delete",
                    color = Color3.fromRGB(100, 100, 100),
                    onClick = function()
                        local v5 = self.props.receipt[1]

                        self.props.onDeleteSlot(v5.name)
                    end
                }),
                Padding1 = v1 and createElement("Frame", {
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    LayoutOrder = 2,
                    BackgroundColor3 = Color3.new(1, 0, 0),
                    Size = UDim2.new(1, 0, 1, 0)
                }, {
                    AspectRatio = createElement("UIAspectRatioConstraint", {
                        AspectRatio = 39.36
                    })
                }),
                Buy = createElement(RoundButton, {
                    aspectRatio = 6.678733031674209,
                    layoutOrder = 3,
                    color = Color3.fromRGB(134, 195, 81),
                    disabled = self.props.page == "Spawn" or self.props.page == "Customize" and #self.props.receipt == 0,
                    title = self.props.page == "Spawn" and "SPAWN"
                        or (if self.props.page == "Saves" then v1 and "LOAD" or "SAVE" else "BUY ITEMS"),
                    onClick = function()
                        if self.props.page == "Customize" then
                            local cash = self.props.cash
                            local v6 = false

                            for _, value in ipairs(self.props.receipt) do
                                local v7 = not (self.props.owned[value.category] and self.props.owned[value.category][value.name])

                                if value.limited then
                                    v7 = false
                                end

                                if v7 then
                                    if cash < value.price then
                                        self.props.notify("You need more cash to buy this item!")
                                        break
                                    end

                                    cash -= value.price

                                    if self.props.attemptBuyItem(value.category, value.name, value) ~= false then
                                        v6 = true
                                    end
                                end
                            end

                            if v6 and Players.LocalPlayer.PlayerGui then
                                Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 4977134975, {
                                    Volume = 0.3
                                })
                            end
                        elseif self.props.page == "Saves" then
                            local v8 = self.props.receipt[1]

                            if v1 then
                                self.props.onClickLoadSlot(v8.name, self.props.saves[v8.name])
                            else
                                self.props.onClickSaveSlot(v8.name, self.props.equipped)
                            end
                        elseif self.props.page ~= "Spawn" then
                            error("Primary button clicked on unknown page.")
                        end
                    end
                }),
                Padding2 = createElement("Frame", {
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    LayoutOrder = 4,
                    BackgroundColor3 = Color3.new(1, 0, 0),
                    Size = UDim2.new(1, 0, 1, 0)
                }, {
                    AspectRatio = createElement("UIAspectRatioConstraint", {
                        AspectRatio = 39.36
                    })
                }),
                Leave = createElement(RoundButton, {
                    aspectRatio = 6.678733031674209,
                    layoutOrder = 5,
                    title = "EXIT GARAGE",
                    color = Color3.fromRGB(235, 60, 0),
                    onClick = self.props.onClickLeaveGarage
                })
            })
        })
    })
end

function Garage.didMount(_)
end

function Garage.willUnmount(_)
end

function Garage.didUpdate(self, prevProps, _)
    if self.props.disabled ~= prevProps.disabled and self.props.disabled then
        self:setState({
            showAll = false,
            showFavorited = false
        })
    end
end

return RoactRodux.connect(function(state, _)
    return {
        cash = state.cash,
        items = state.garageItems,
        owned = state.garageOwned,
        equipped = state.garageEquipped,
        page = state.garagePage,
        categories = state.garageCategories,
        category = state.garageCategory,
        sortId = state.garageSort,
        receipt = state.garageReceipt,
        saves = state.garageSaves,
        premium = state.garagePremium,
        inPhysical = state.garageInPhysical,
        inVehicle = state.garageInVehicle
    }
end, function(dispatch)
    return {
        onSelectPage = function(p8)
            assert(p8.pageName ~= nil, "pageName is required")

            if Players.LocalPlayer then
                Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
                    Volume = 0.25
                })
            end

            local t2 = {
                type = "setPage",
                pageName = p8.pageName,
                sortId = p8.sortId,
                categoryName = p8.categoryName,
                garageSaves = p8.saves,
                garageOwned = p8.garageOwned
            }

            dispatch(t2)
        end,
        onClickSaveSlot = function(name, equipped)
            dispatch({
                type = "setSaveSlot",
                name = name,
                equipped = equipped
            })
        end,
        onClickLoadSlot = function(name, _)
            dispatch({
                type = "loadSaveSlot",
                name = name
            })
        end
    }
end)(Garage)
