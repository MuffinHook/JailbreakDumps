local ReplicatedStorage = game:GetService("ReplicatedStorage")
local store = require(ReplicatedStorage.App.store)
local homeStore = require(ReplicatedStorage.Home.homeStore)
local ItemOwnershipUtils = {}

function ItemOwnershipUtils.isVehicleOwned(vehicle)
    if type(vehicle) ~= "string" then
        return false
    end

    local garageOwned = store:getState().garageOwned

    if not garageOwned or not garageOwned.Vehicles then
        return false
    end

    return garageOwned.Vehicles[vehicle] == true
end

function ItemOwnershipUtils.isVehicleCustomizationOwned(vehicle, p1)
    if type(vehicle) ~= "string" or type(p1) ~= "string" then
        return false
    end

    local garageOwned = store:getState().garageOwned

    if not garageOwned then
        return false
    end

    local v1 = garageOwned[vehicle]

    if not v1 then
        return false
    end

    return v1[p1] == true
end

function ItemOwnershipUtils.isHomeItemOwned(home)
    if type(home) ~= "string" then
        return false
    end

    local state = homeStore:getState()

    if not state or not state.inventory then
        return false
    end

    local HomeItem = state.inventory.HomeItem

    if not HomeItem then
        return false
    end

    return (HomeItem[home] or 0) > 0
end

return ItemOwnershipUtils
