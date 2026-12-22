local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local createElement = Roact.createElement
local PortalBase = require(script.Parent.PortalBase)
local PortalCustomize = Roact.PureComponent:extend("PortalCustomize")

function PortalCustomize.render(self)
    local category = self.props.category
    local title

    for _, category2 in ipairs(self.props.categories) do
        if category2.name == category then
            title = category2.title
            break
        end
    end

    local metadata = {}
    local seen = {}

    for _, value in ipairs(self.props.receipt) do
        seen[value.category .. value.name] = true
    end

    for i = 1, #self.props.items do
        local item = self.props.items[i]
        local categoryName = item.categoryName
        local title

        for _, category in ipairs(self.props.categories) do
            if category.name == categoryName then
                title = category.title
                break
            end
        end

        if not title then
            error("missing category title for " .. categoryName)
        end

        local faved = if not self.props.favorited[categoryName] or self.props.favorited[categoryName][item.name] ~= true then false else true
        local owned = if not self.props.owned[categoryName] or self.props.owned[categoryName][item.name] ~= true then false else true
        local t1 = {
            selected = seen[item.categoryName .. item.name],
            equipped = item.name == (self.props.equipped[categoryName] or "None"),
            owned = owned,
            faved = faved
        }

        t1.onSelect = function()
            if self.props.attemptEquipItem then
                self.props.attemptEquipItem(categoryName, item.name)
            end

            self.props.onSelectItem(categoryName, title, item, t1)
        end
        t1.onFavorite = function(p3)
            if self.props.attemptFavoriteItem then
                self.props.attemptFavoriteItem(categoryName, item.name, p3)
            end

            self.props.onFavoriteItem(categoryName, item.name, p3)
        end
        metadata[i] = t1
    end

    return createElement(PortalBase, {
        sortEnabled = true,
        title = title,
        items = self.props.items,
        metadata = metadata,
        cornerPixel = self.props.cornerPixel,
        portalRatio = self.props.portalRatio,
        paddingRatio = self.props.paddingRatio,
        onSelectSort = self.props.onSelectSort,
        showFavorited = self.props.showFavorited,
        onToggleFavorited = self.props.onToggleFavorited,
        showAll = self.props.showAll,
        onToggleAll = self.props.onToggleAll,
        colsPerRow = self.props.colsPerRow,
        rowsPerPage = self.props.rowsPerPage
    })
end

return RoactRodux.connect(function(state, _)
    return {
        category = state.garageCategory,
        categories = state.garageCategories,
        receipt = state.garageReceipt,
        favorited = state.garageFavorited
    }
end, function(dispatch)
    return {
        onSelectItem = function(category, categoryTitle, p5, p6)
            if Players.LocalPlayer and Players.LocalPlayer.PlayerGui then
                Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
                    Volume = 0.25
                })
            end

            if p5.onItemSelected then
                p5.onItemSelected()
            end

            dispatch({
                type = "addReceiptItem",
                category = category,
                categoryTitle = categoryTitle,
                name = p5.name,
                title = p5.title,
                price = p5.price,
                limited = p5.limited,
                groupId = p5.groupId
            })

            if p6.owned then
                dispatch({
                    type = "setCategoryEquipped",
                    category = category,
                    name = p5.name
                })
            end
        end,
        onFavoriteItem = function(category, name, favorited)
            dispatch({
                type = "setCategoryItemFavorited",
                category = category,
                name = name,
                favorited = favorited
            })
        end
    }
end)(PortalCustomize)
