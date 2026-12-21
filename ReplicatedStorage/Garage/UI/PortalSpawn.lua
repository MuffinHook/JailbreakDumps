local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local createElement = Roact.createElement
local PortalBase = require(script.Parent.PortalBase)
local GarageConsts = require(script.Parent.Parent.GarageConsts)
local GamepassUtils = require(ReplicatedStorage.Gamepass.GamepassUtils)
local PortalSpawn = Roact.PureComponent:extend("PortalSpawn")

function PortalSpawn.render(self)
    local metadata = {}
    local seen = {}

    for _, value in ipairs(self.props.receipt) do
        seen[value.name] = true
    end

    local t1 = {}
    local Vehicles = self.props.owned.Vehicles

    if Vehicles then
        for key, vehicle in pairs(Vehicles) do
            if vehicle == true then
                t1[key] = true
            end
        end
    end

    local t2 = {}
    local Vehicles2 = self.props.favorited.Vehicles

    if Vehicles2 then
        for key, vehicle in pairs(Vehicles2) do
            if vehicle == true then
                t2[key] = true
            end
        end
    end

    for i = 1, #self.props.items do
        local item = self.props.items[i]
        local owned = t1[item.name] or false
        local v1 = owned or not item.price or item.price == 0
        local v2 = self.props.premium
            or self.props.inPhysical
            or item.lite
            or Players.LocalPlayer and Players.LocalPlayer:GetAttribute(GarageConsts.AERIAL_SPAWN_ATTR_NAME) == true
            or self.props.gamepassOwned[GamepassUtils.EnumGamepass.BOSS] and item.name == "Wraith"
            or self.props.gamepassOwned[GamepassUtils.EnumGamepass.SWAT] and item.name == "SWATVan"
        local t3 = {
            selected = seen[item.name],
            owned = owned,
            faved = t2[item.name] or false,
            masked = not (owned or v1 and item.available),
            locked = not v2
        }

        t3.onSelect = function()
            if not t3.masked then
                self.props.onClickSpawnVehicle(item)
            else
                self.props.onAttemptPurchaseVehicle(item, t3)
            end
        end
        t3.onFavorite = function(p3)
            if self.props.attemptFavoriteItem then
                self.props.attemptFavoriteItem("Vehicles", item.name, p3)
            end

            self.props.onFavoriteItem("Vehicles", item.name, p3)
        end
        metadata[i] = t3
    end

    return createElement(PortalBase, {
        title = "SPAWN",
        sortEnabled = true,
        items = self.props.items,
        metadata = metadata,
        sortId = self.props.sortId,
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
        receipt = state.garageReceipt,
        inPhysical = state.garageInPhysical,
        favorited = state.garageFavorited,
        gamepassOwned = state.gamepassOwned,
        premium = state.garagePremium
    }
end, function(dispatch)
    return {
        onFavoriteItem = function(category, name, favorited)
            dispatch({
                type = "setCategoryItemFavorited",
                category = category,
                name = name,
                favorited = favorited
            })
        end
    }
end)(PortalSpawn)
