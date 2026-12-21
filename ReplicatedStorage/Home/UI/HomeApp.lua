local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ItemUtils = require(ReplicatedStorage.App.ItemUtils)
local Checkbox = require(ReplicatedStorage.EzUi.Checkbox)
local ButtonComponent = require(script.Parent.ButtonComponent)
local Roact = require(ReplicatedStorage.Roact)
require(ReplicatedStorage.Std.Maid)
local createElement = Roact.createElement
local PaddedContainer = require(ReplicatedStorage.EzUi.PaddedContainer)
local CashBar = require(ReplicatedStorage.Garage.UI.CashBar)
local CustomizeItem = require(ReplicatedStorage.Garage.UI.CustomizeItem)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local paddedScrollingGrid = require(ReplicatedStorage.Safes.UI.paddedScrollingGrid)
local ColorUtils = require(ReplicatedStorage.Std.ColorUtils)
local CreatorValues = require(ReplicatedStorage.Trade.CreatorValues)
local CategoryButtonComponent = require(script.Parent.CategoryButtonComponent)
local PageButtonComponent = require(script.Parent.PageButtonComponent)
local SettingItem = Roact.PureComponent:extend("SettingItem")

function SettingItem.init(self)
    self:setState({
        value = self.props.defaultValue
    })
end

function SettingItem.render(self)
    return createElement("Frame", {
        BackgroundTransparency = 1,
        Size = self.props.size,
        Position = self.props.position
    }, {
        Value = createElement(Checkbox, {
            layoutOrder = 1,
            size = UDim2.new(1, 0, 1, 0),
            value = self.state.value,
            onChecked = function(value)
                self:setState({
                    value = value
                })

                if self.props.onChecked then
                    self.props.onChecked(value)
                end
            end,
            checkColor = self.props.color,
            cornerRadius = UDim.new(0, 4),
            disabled = self.props.disabled
        }),
        Title = createElement("TextLabel", {
            BackgroundTransparency = 1,
            LineHeight = 0.7,
            TextScaled = true,
            LayoutOrder = 2,
            Size = UDim2.fromScale(
                1 - (1 / self.props.aspectRatio + self.props.paddingRatio / self.props.aspectRatio),
                0.8
            ),
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.fromScale(
                1 / self.props.aspectRatio + self.props.paddingRatio / self.props.aspectRatio,
                0.5
            ),
            Text = self.props.title,
            Font = Enum.Font.LuckiestGuy,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Color3.new(1, 1, 1)
        })
    })
end

local HomeApp = Roact.Component:extend("HomeApp")

function HomeApp.init(self)
    self.categories = {
        {
            name = "floorFurniture",
            title = "Floor Furniture",
            module = "HomeItem",
            upDot = 1,
            use = 1
        },
        {
            name = "wallFurniture",
            title = "Wall Furniture",
            module = "HomeItem",
            upDot = 0,
            use = 1
        },
        {
            name = "ceilingFurniture",
            title = "Ceiling Furniture",
            module = "HomeItem",
            upDot = -1,
            use = 1
        },
        {
            name = "defense",
            title = "Defense",
            module = "HomeItem",
            use = 2
        },
        {
            name = "wallColor",
            title = "Wall Color",
            module = "WallColor"
        },
        {
            name = "secondWallColor",
            title = "Second Wall Color",
            module = "SecondWallColor"
        },
        {
            name = "floorMaterial",
            title = "Floor Material",
            module = "FloorMaterial"
        },
        {
            name = "floorColor",
            title = "Floor Color",
            module = "FloorColor"
        },
        {
            name = "windowColor",
            title = "Window Color",
            module = "WindowColor"
        },
        {
            name = "windowTint",
            title = "Window Tint",
            module = "WindowTint"
        }
    }
    self.categoryOnClick = function(p4)
        local category = self.categories[p4]

        if category.name == "floorFurniture"
            or category.name == "wallFurniture"
            or category.name == "ceilingFurniture"
            or category.name == "defense" then
            self.props.setFurnitureCategory(category)
        elseif category.module then
            self.props.setCategory(category)
        end

        self:setState({
            categoryName = category.name,
            selectedName = Roact.None
        })

        local value = self.searchRef:getValue()

        if value then
            value.Text = ""
        end
    end
    self.pages = {
        {
            name = "inventory",
            title = "INVENTORY",
            bgColor = Color3.fromRGB(255, 202, 11)
        },
        {
            name = "store",
            title = "STORE",
            bgColor = Color3.fromRGB(255, 155, 25)
        },
        {
            name = "settings",
            title = "SETTINGS",
            bgColor = Color3.fromRGB(255, 112, 25)
        },
        {
            name = "edit",
            title = "EDIT",
            bgColor = Color3.fromRGB(255, 151, 24)
        }
    }
    self.pageOnClick = function(p5)
        self:setState({
            pageName = self.pages[p5].name,
            selectedName = Roact.None
        })

        local value = self.searchRef:getValue()

        if value then
            value.Text = ""
        end
    end

    local category = self.categories[1]

    self:setState({
        pageName = "inventory",
        categoryName = category.name,
        selectedName = Roact.None
    })
    self.props.setFurnitureCategory(category)
    self.settingItems = {
        {
            name = "entryAllowFriends",
            title = "ENTRY: ALLOW FRIENDS"
        },
        {
            name = "entryAllowTeam",
            title = "ENTRY: ALLOW TEAM"
        },
        {
            name = "entryAllowEveryone",
            title = "ENTRY: ALLOW EVERYONE"
        },
        {
            name = "editingAllowFriends",
            title = "EDITING: ALLOW FRIENDS",
            requires = "entryAllowFriends"
        },
        {
            name = "editingAllowTeam",
            title = "EDITING: ALLOW TEAM",
            requires = "entryAllowTeam"
        },
        {
            name = "editingAllowEveryone",
            title = "EDITING: ALLOW EVERYONE",
            requires = "entryAllowEveryone"
        }
    }
    self.searchRef = Roact.createRef()
    self:setState({
        search = ""
    })
end

local connection = false

function HomeApp.render(self)
    if not self.props.visible then
        if typeof(connection) == "RBXScriptConnection" then
            connection:Disconnect()
        end

        connection = false

        return
    end

    if not connection then
        connection = true
        task.delay(0.05, function()
            self:setState({
                search = ""
            })

            local value = self.searchRef:getValue()

            if value then
                connection = value:GetPropertyChangedSignal("Text"):Connect(function()
                    task.delay(0.02, function()
                        self:setState({
                            search = value.Text
                        })
                    end)
                end)
            end
        end)
    end

    local v1 = self.props.home ~= nil and self.props.home:GetOwnerId() == Players.LocalPlayer.UserId
    local t1 = {}
    local selectedPage

    for key, page in self.pages do
        t1[key] = {
            selected = page.name == self.state.pageName
        }

        if t1[key].selected then
            selectedPage = page
        end
    end

    assert(selectedPage ~= nil, "selectedPage must not be nil")

    local innerChildren = {}

    for key, page in self.pages do
        local v4 = t1[key]

        innerChildren[page.name] = createElement(PaddedContainer, {
            paddingTop = 0.5,
            paddingBottom = 0.5,
            paddingLeft = 0.5,
            paddingRight = 0.5,
            size = UDim2.fromScale(1, 1 / #self.pages),
            position = UDim2.fromScale(0, (key - 1) / #self.pages),
            component = PageButtonComponent,
            props = {
                title = page.title,
                selected = v4.selected,
                backgroundColor = page.bgColor,
                onClick = function()
                    self.pageOnClick(key)
                end
            }
        })
    end

    local t2 = {}
    local selectedCategory

    for key2, category in self.categories do
        t2[key2] = {
            selected = category.name == self.state.categoryName
        }

        if t2[key2].selected then
            selectedCategory = category
        end
    end

    assert(selectedCategory ~= nil, "selectedCategory must not be nil")

    local t3 = {
        selectedBgColor = selectedPage.bgColor,
        onClick = self.categoryOnClick
    }
    local element, v5
    local v2 = (self.state.search or ""):lower():gsub(" ", "")
    local v3 = #v2 > 0

    if self.state.pageName == "inventory" or self.state.pageName == "store" then
        local items = {}

        for _, item in self.props.items do
            local v6 = (item.title or ""):lower():gsub(" ", "")
            local v7 = v3 and string.find(v6, v2, 1, true) ~= nil

            if not v3 or v7 then
                if self.state.pageName == "inventory" then
                    if self.props.inventory[item.module]
                        and self.props.inventory[item.module][item.name]
                        and not (self.props.inventory[item.module][item.name] <= 0) then
                        table.insert(items, item)
                    end
                elseif self.state.pageName ~= "store" or item.available
                    and (item.module == "HomeItem"
                        or not self.props.inventory[item.module]
                        or not self.props.inventory[item.module][item.name]) then
                    table.insert(items, item)
                end
            end
        end

        local itemDefaults = {
            canFavorite = false,
            accentColor = selectedPage.bgColor
        }
        local metadata = {}

        for key2, v8 in items do
            local text

            if v8.module == "HomeItem" then
                local v9 = self.props.inventory[v8.module] ~= nil and self.props.inventory[v8.module][v8.name] or 0
                local v10 = self.props.quantityPlaced[v8.name] or 0

                if self.state.pageName == "inventory" then
                    text = ("%d/%d"):format(v9 - v10, v9)
                elseif self.state.pageName == "store" then
                    text = ("%d/%s"):format(v9, if v8.maxPlaced ~= nil then tostring(v8.maxPlaced) else "∞")
                end
            end

            local homeItemItemTable = ItemUtils.createHomeItemItemTable(v8.name)
            local fullName = ItemUtils.getFullNameFromTable(homeItemItemTable)
            local creatorName = CreatorValues[fullName] and CreatorValues[fullName].CreatorName
            local t5 = {
                onClick = function()
                    self:setState({
                        selectedName = v8.name
                    })

                    if self.state.pageName == "inventory" then
                        self.props.attemptPlaceItem(v8)
                    elseif self.state.pageName == "store" then
                        self.props.attemptPreviewItem(v8)
                    end
                end,
                selected = v8.name == self.state.selectedName,
                equipped = self.props.equipped[v8.module] == v8.name,
                customComponent = text and createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    TextScaled = true,
                    Size = UDim2.fromScale(1, 1),
                    Text = text,
                    TextColor3 = Color3.new(1, 1, 1),
                    Font = Enum.Font.FredokaOne
                }),
                creatorName = creatorName
            }

            if self.state.pageName == "store" then
                if v8.module ~= "HomeItem" then
                    t5.owned = if self.props.inventory[v8.module] and self.props.inventory[v8.module][v8.name] ~= nil then true else nil
                end
            elseif self.state.pageName == "inventory" then
                t5.owned = true
            end

            metadata[key2] = t5

            if metadata[key2].selected then
                v5 = v8
            end
        end

        element = createElement(PaddedContainer, {
            backgroundTransparency = 0,
            paddingTop = 0.5,
            paddingBottom = 0,
            paddingLeft = 0,
            paddingRight = 0,
            backgroundColor = Color3.new(0.2, 0.2, 0.2),
            size = UDim2.fromScale(1, 0.8350000000000001),
            position = UDim2.fromScale(0, 0.16499999999999998)
        }, {
            Corner = createElement("UICorner", {
                CornerRadius = UDim.new(0, 4)
            }),
            Scrolling = #items > 0 and createElement(paddedScrollingGrid, {
                exposePaddedContainerProps = true,
                rowsPerPage = 2.5,
                colsPerRow = 8,
                component = CustomizeItem,
                items = items,
                metadata = metadata,
                itemDefaults = itemDefaults
            }),
            Help = #items == 0 and not v3 and createElement(PaddedContainer, {
                backgroundTransparency = 1
            }, {
                Title = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    TextScaled = true,
                    Size = UDim2.fromScale(1, 0.1),
                    Text = if self.state.pageName == "inventory" then "You don't have any of these.. check out the store!" else "No more items to buy.. check your inventory!",
                    TextColor3 = Color3.new(1, 1, 1),
                    Font = Enum.Font.FredokaOne
                }),
                Button = createElement(ButtonComponent, {
                    size = UDim2.fromScale(0.3, 0.2),
                    position = UDim2.fromScale(0.5, 0.5),
                    anchorPoint = Vector2.new(0.5, 0.5),
                    cornerRadius = UDim.new(0, 4),
                    backgroundColor = Color3.fromRGB(255, 155, 25),
                    title = if self.state.pageName == "inventory" then "Store" else "Inventory",
                    onClick = function()
                        if self.state.pageName == "inventory" then
                            self:setState({
                                pageName = "store"
                            })
                        else
                            self:setState({
                                pageName = "inventory"
                            })
                        end
                    end
                })
            })
        })
    elseif self.state.pageName == "settings" then
        local itemDefaults = {
            color = selectedPage.bgColor
        }
        local items = {}

        for _, settingItem in self.settingItems do
            if not settingItem.requires or self.props.savedSettings[settingItem.requires] then
                table.insert(items, settingItem)
            end
        end

        local metadata = {}

        for key2, item in items do
            metadata[key2] = {
                onChecked = function(p7)
                    self.props.setSavedSetting(item.name, p7)

                    if self.props.onSettingChanged then
                        self.props.onSettingChanged(item.name, p7)
                    end
                end,
                defaultValue = self.props.savedSettings[item.name] == true,
                disabled = not v1
            }
        end

        element = createElement(PaddedContainer, {
            backgroundTransparency = 0,
            paddingTop = 0.5,
            paddingBottom = 0,
            paddingLeft = 0,
            paddingRight = 0,
            backgroundColor = Color3.new(0.2, 0.2, 0.2),
            size = UDim2.fromScale(1, 0.8350000000000001),
            position = UDim2.fromScale(0, 0.16499999999999998)
        }, {
            Corner = createElement("UICorner", {
                CornerRadius = UDim.new(0, 4)
            }),
            Scrolling = createElement(paddedScrollingGrid, {
                exposePaddedContainerProps = true,
                rowsPerPage = 12,
                colsPerRow = 1,
                component = SettingItem,
                items = items,
                metadata = metadata,
                itemDefaults = itemDefaults
            })
        })
    elseif self.state.pageName ~= "edit" then
    end

    local buttonsChildren = {}
    local t4 = {}

    if self.state.pageName == "store" and v5 ~= nil and v5.available then
        table.insert(t4, {
            name = "purchase",
            title = "BUY"
        })
    end

    table.insert(t4, {
        name = "exit",
        title = "EXIT"
    })

    for key2, value in t4 do
        buttonsChildren[value.name] = createElement(PaddedContainer, {
            paddingTop = 0.5,
            paddingBottom = 0.5,
            paddingLeft = 0.5,
            paddingRight = 0.5,
            size = UDim2.fromScale(1 / #t4, 1),
            position = UDim2.fromScale((key2 - 1) / #t4, 0),
            component = ButtonComponent,
            props = {
                cornerRadius = UDim.new(0, 4),
                title = value.title,
                backgroundColor = selectedPage.bgColor,
                onClick = function()
                    if value.name == "place" then
                        self.props.attemptPlaceItem(v5)
                    elseif value.name == "purchase" then
                        self.props.attemptPurchaseItem(v5)
                    elseif value.name == "delete" then
                        self.props.attemptDeleteItem()
                    elseif value.name == "exit" then
                        self.props.exit()
                    end
                end
            }
        })
    end

    local element2, title

    if self.state.pageName == "store" or self.state.pageName == "inventory" then
        element2 = createElement(PaddedContainer, {
            backgroundTransparency = 0,
            paddingTop = 0,
            paddingLeft = 0,
            paddingRight = 0,
            paddingBottom = 0,
            backgroundColor = Color3.new(0.2, 0.2, 0.2),
            size = UDim2.fromScale(1, 0.56),
            position = UDim2.fromScale(0, 0.44)
        }, {
            Corner = createElement("UICorner", {
                CornerRadius = UDim.new(0, 4)
            }),
            Scrolling = createElement(paddedScrollingGrid, {
                exposePaddedContainerProps = true,
                rowsPerPage = 6.9,
                colsPerRow = 1,
                component = CategoryButtonComponent,
                items = self.categories,
                itemDefaults = t3,
                metadata = t2
            })
        })
        title = selectedCategory.title
    elseif self.state.pageName == "settings" then
        title = "Settings"
    elseif self.state.pageName == "edit" then
        title = "Editing"
    end

    local props = {
        paddingTop = 0,
        paddingBottom = 0,
        paddingLeft = 0,
        paddingRight = 0,
        backgroundTransparency = if self.state.pageName == "edit" then 1 else 0.8,
        backgroundColor = Color3.new(0, 0, 0),
        aspectRatio = self.props.aspectRatio,
        verticalPaddingRatio = self.props.verticalPaddingRatio
    }
    local children = {
        UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
            AspectRatio = self.props.aspectRatio
        }),
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        Sidebar = createElement(PaddedContainer, {
            backgroundTransparency = 1,
            paddingRight = 0.5,
            size = UDim2.fromScale(0.15, 1)
        }, {
            Title = createElement(PaddedContainer, {
                backgroundTransparency = 1,
                paddingTop = 0,
                paddingLeft = 0,
                paddingRight = 0,
                paddingBottom = 0,
                size = UDim2.fromScale(1, 0.16499999999999998)
            }, {
                Title = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    Text = "HOME",
                    LineHeight = 1,
                    TextScaled = true,
                    Size = UDim2.new(0.9, 0, 0.9, 0),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Font = Enum.Font.Bangers,
                    TextColor3 = Color3.fromRGB(255, 202, 11)
                }, {
                    UIStroke = createElement("UIStroke", {
                        Thickness = 3,
                        Color = Color3.new(0, 0, 0)
                    })
                })
            }),
            Pages = createElement(PaddedContainer, {
                backgroundTransparency = 1,
                paddingTop = 0,
                paddingLeft = 0,
                paddingRight = 0,
                paddingBottom = 0,
                size = UDim2.fromScale(1, 0.275),
                position = UDim2.fromScale(0, 0.16499999999999998)
            }, {
                Inner = createElement(PaddedContainer, {
                    backgroundTransparency = 1,
                    paddingLeft = 0.5,
                    paddingRight = 0.5,
                    paddingTop = 0.5,
                    paddingBottom = 0.5
                }, innerChildren)
            }),
            Categories = element2
        })
    }
    local bodyProps = {
        backgroundTransparency = 1,
        paddingLeft = 0.5,
        size = UDim2.fromScale(0.85, 1),
        position = UDim2.fromScale(0.15, 0)
    }
    local bodyChildren = {
        Cash = createElement(PaddedContainer, {
            backgroundTransparency = 1,
            paddingTop = 0,
            paddingLeft = 0,
            paddingRight = 0,
            paddingBottom = 0.5,
            size = UDim2.fromScale(1, 0.075)
        }, {
            Bar = createElement(CashBar, {
                exposePaddedContainerProps = true,
                cash = self.props.cash,
                promptCashPurchase = self.props.promptCashPurchase
            })
        })
    }
    local categoryTitleProps = {
        backgroundTransparency = 0,
        paddingTop = 0.5,
        paddingLeft = 0,
        paddingRight = 0,
        paddingBottom = 0.5,
        backgroundColor = selectedPage.bgColor,
        size = UDim2.fromScale(1, 0.09),
        position = UDim2.fromScale(0, 0.075)
    }
    local categoryTitleChildren = {
        Corner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        })
    }
    local innerProps = {
        backgroundTransparency = 1
    }
    local innerChildren2 = {
        Title = createElement("TextLabel", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            LineHeight = 0.7,
            TextScaled = true,
            ZIndex = 4,
            Size = UDim2.fromScale(0.5, 0.8),
            Position = UDim2.fromScale(0.005, 0.5),
            AnchorPoint = Vector2.new(0, 0.5),
            Text = title,
            Font = Enum.Font.LuckiestGuy,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = ColorUtils.saturateBy(selectedPage.bgColor, -0.7)
        }, {
            UIStroke = createElement("UIStroke", {
                Thickness = 1,
                Color = Color3.new(0, 0, 0)
            })
        })
    }
    local searchBoxProps = {
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(1, 0.5),
        BackgroundColor3 = Color3.new(1, 1, 1),
        Size = UDim2.new(0.15, 0, 1, 0),
        Position = UDim2.new(1, 0, 0.5, 0),
        PlaceholderText = "Search...",
        Text = "",
        Font = Enum.Font.Bangers,
        TextScaled = true,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextColor3 = Color3.new(0, 0, 0),
        PlaceholderColor3 = Color3.new(0.5, 0.5, 0.5),
        ZIndex = 1,
        [Roact.Ref] = self.searchRef
    }

    searchBoxProps.Visible = title ~= "Settings" and title ~= "Editing"
    innerChildren2.SearchBox = createElement("TextBox", searchBoxProps, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        })
    })
    categoryTitleChildren.Inner = createElement(PaddedContainer, innerProps, innerChildren2)
    bodyChildren.CategoryTitle = createElement(PaddedContainer, categoryTitleProps, categoryTitleChildren)
    bodyChildren.GridContainer = element
    children.Body = createElement(PaddedContainer, bodyProps, bodyChildren)

    local element3 = false

    if #t4 > 0 then
        local props = {
            backgroundTransparency = 0.8,
            paddingTop = 1,
            paddingBottom = 0,
            paddingLeft = 0,
            paddingRight = 0,
            backgroundColor = Color3.new(0, 0, 0),
            size = UDim2.fromScale(0.25, 0.1)
        }
        local yScale = if self.state.pageName == "edit" then 0.2 else 1

        props.position = UDim2.fromScale(0.375, yScale)
        element3 = createElement(PaddedContainer, props, {
            Corners = createElement("UICorner", {
                CornerRadius = UDim.new(0, 4)
            }),
            Buttons = createElement(PaddedContainer, {
                backgroundTransparency = 1,
                paddingTop = 0.5,
                paddingBottom = 0.5,
                paddingLeft = 0.5,
                paddingRight = 0.5
            }, buttonsChildren)
        })
    end

    children.Bottom = element3

    return createElement(PaddedContainer, props, children)
end

return RoactRodux.connect(function(state, _)
    return {
        home = state.home,
        cash = state.cash,
        items = state.items,
        visible = state.visible,
        inventory = state.inventory,
        equipped = state.equipped,
        quantityPlaced = state.quantityPlaced,
        savedSettings = state.savedSettings
    }
end, function(dispatch)
    return {
        setFurnitureCategory = function(p9: table)
            dispatch({
                type = "setFurnitureCategory",
                upDot = p9.upDot,
                use = p9.use
            })
        end,
        setCategory = function(p10: table)
            dispatch({
                type = "setCategory",
                module = p10.module
            })
        end,
        setSavedSetting = function(key: string, value)
            dispatch({
                type = "setSavedSetting",
                key = key,
                value = value
            })
        end
    }
end)(HomeApp)
