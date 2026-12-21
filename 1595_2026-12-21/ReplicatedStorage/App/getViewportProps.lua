local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerDataConsts = require(ReplicatedStorage.PlayerData.PlayerDataConsts)
local StoreData = require(ReplicatedStorage.Game.Garage.StoreData)
local ItemSkinUIUtils = require(ReplicatedStorage.Game.ItemSkin.UI.ItemSkinUIUtils)
local HomeItemUIUtils = require(ReplicatedStorage.Home.HomeItem.HomeItemUIUtils)
local getDefaultVehicleModel = require(ReplicatedStorage.Game.getDefaultVehicleModel)
local VehicleData = require(ReplicatedStorage.Game.Garage.VehicleData)
local SAFE_DATA = require(ReplicatedStorage.Safes.SafesConsts).SAFE_DATA
local ConsumablesData = require(ReplicatedStorage.Consumables.ConsumablesData)

local function updateVehicleCamera(camera, p1)
    local v1 = os.clock() / 2

    camera.CFrame = CFrame.Angles(0, v1 % 6.283185307179586, 0) * CFrame.Angles(math.sin(v1 * 0.5) * 0.25 - 0.3, 0, 0) * CFrame.new(
        0,
        0,
        p1.BoundingBox.Size.Magnitude * 0.8
    )
end

local function getVehicleDataForMake(make)
    for _, value in ipairs(VehicleData) do
        if value.Make == make then
            return value
        end
    end
end

return function(p2)
    assert(p2.ItemType, "missing ItemType")

    local t1 = {}

    if p2.ItemType == PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE then
        local CategoryName = p2.CategoryName
        local Category = StoreData.GetCategoryByName(CategoryName)
        local ItemName = p2.ItemName
        local Item = StoreData.GetItemByName(CategoryName, ItemName)

        if not Item or typeof(Item) ~= "table" then
            warn("Missing vehCust for: " .. CategoryName .. "/" .. ItemName)

            return
        end

        t1.getInst = function()
            return Category.GetInstance(Item)
        end
        t1.getInstCompare = "VehCust" .. CategoryName .. ItemName
        t1.updateCamera = Category.Update

        return t1
    end

    local v2

    if p2.ItemType == PlayerDataConsts.VEHICLE_ITEM_TYPE then
        local Make = p2.Make

        for _, v3 in ipairs(VehicleData) do
            if v3.Make == Make then
                v2 = v3
                t1.getInst = function()
                    return getDefaultVehicleModel(Make, v2.Type)
                end
                t1.getInstCompare = "Vehicle" .. Make
                t1.updateCamera = updateVehicleCamera

                return t1
            end
        end

        v2 = nil
        t1.getInst = function()
            return getDefaultVehicleModel(Make, v2.Type)
        end
        t1.getInstCompare = "Vehicle" .. Make
        t1.updateCamera = updateVehicleCamera

        return t1
    end

    if p2.ItemType == PlayerDataConsts.HOME_ITEM_ITEM_TYPE then
        local ItemName = p2.ItemName

        t1.getInst = function()
            return HomeItemUIUtils.getModel(ItemName)
        end
        t1.updateCamera = HomeItemUIUtils.getUpdateCamera()
        t1.getInstCompare = "HomeItem" .. ItemName

        return t1
    end

    if p2.ItemType == PlayerDataConsts.ITEM_SKIN_ITEM_TYPE then
        local SkinName = p2.SkinName

        t1.getInst = function()
            return ItemSkinUIUtils.getModel(SkinName)
        end
        t1.updateCamera = ItemSkinUIUtils.getUpdateCamera()
        t1.getInstCompare = "ItemSkin" .. SkinName

        return t1
    end

    if p2.ItemType == PlayerDataConsts.SAFE_ITEM_TYPE then
        local TypeEnum = p2.TypeEnum

        t1.image = "rbxassetid://" .. tostring(SAFE_DATA[TypeEnum].ImageId)
        t1.getInstCompare = "Safe" .. tostring(TypeEnum)

        return t1
    end

    if p2.ItemType == PlayerDataConsts.CONSUMABLE_ITEM_TYPE then
        local ItemName2 = p2.ItemName

        t1.image = "rbxassetid://" .. tostring(ConsumablesData[ItemName2].ImageId)
        t1.getInstCompare = "Consumable" .. ItemName2
    else
        error("Invalid ItemType: " .. tostring(p2.ItemType))
    end

    return t1
end
