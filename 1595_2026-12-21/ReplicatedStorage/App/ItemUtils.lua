local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerDataConsts = require(ReplicatedStorage.PlayerData.PlayerDataConsts)
local SafesConsts = require(ReplicatedStorage.Safes.SafesConsts)
local StoreData = require(ReplicatedStorage.Game.Garage.StoreData)
local ConsumablesData = require(ReplicatedStorage.Consumables.ConsumablesData)
local Localization = require(ReplicatedStorage.Module.Localization)
local OwnershipConsts = require(ReplicatedStorage.Ownership.OwnershipConsts)
local SAFE_DATA = SafesConsts.SAFE_DATA
local VehicleData = require(ReplicatedStorage.Game.Garage.VehicleData)

local function getVehicleDataForMake(make)
    for _, value in ipairs(VehicleData) do
        if value.Make == make then
            return value
        end
    end
end

local ItemSkinList = require(ReplicatedStorage.Game.ItemSkin.ItemSkinList)

local function getItemSkinForName(name)
    for _, value in ipairs(ItemSkinList) do
        if value.Name == name then
            return value
        end
    end
end

local ItemUtils = {}

function ItemUtils.createVehicleItemTable(make)
    assert(typeof(make) == "string", "Incorrect make type passed")

    return {
        ItemType = PlayerDataConsts.VEHICLE_ITEM_TYPE,
        Make = make
    }
end

function ItemUtils.createVehicleCustomizationItemTable(categoryName, itemName)
    if typeof(categoryName) ~= "string" then
        error("Incorrect categoryName type passed: " .. tostring(categoryName) .. ", " .. typeof(categoryName))
    end

    assert(typeof(itemName) == "string", "Incorrect itemName type passed")

    if not OwnershipConsts.VEHICLE_CUSTOMIZATION_CATEGORY_NAME_SET[categoryName] then
        local v1 = "Tried to create vehicleCustomizationItemTable for category: " .. categoryName

        error(v1)
    end

    return {
        ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE,
        CategoryName = categoryName,
        ItemName = itemName
    }
end

function ItemUtils.createHomeItemItemTable(itemName)
    assert(typeof(itemName) == "string", "Incorrect itemName type passed")

    return {
        ItemType = PlayerDataConsts.HOME_ITEM_ITEM_TYPE,
        ItemName = itemName
    }
end

function ItemUtils.createItemSkinTable(skinName)
    assert(typeof(skinName) == "string", "Incorrect skinName type passed")

    return {
        ItemType = PlayerDataConsts.ITEM_SKIN_ITEM_TYPE,
        SkinName = skinName
    }
end

function ItemUtils.createSafeTable(typeEnum)
    assert(typeof(typeEnum) == "number", "Incorrect typeEnum type passed")

    return {
        ItemType = PlayerDataConsts.SAFE_ITEM_TYPE,
        TypeEnum = typeEnum
    }
end

function ItemUtils.createConsumableTable(itemName)
    assert(typeof(itemName) == "string", "Incorrect itemName type passed")

    return {
        ItemType = PlayerDataConsts.CONSUMABLE_ITEM_TYPE,
        ItemName = itemName
    }
end

function ItemUtils.getStoreData(p1)
    local ItemType = p1.ItemType

    if ItemType == PlayerDataConsts.VEHICLE_ITEM_TYPE then
        return getVehicleDataForMake(p1.Make)
    end

    if ItemType == PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE then
        local CategoryName = p1.CategoryName
        local ItemName = p1.ItemName

        return StoreData.GetItemByName(CategoryName, ItemName)
    end

    if ItemType == PlayerDataConsts.HOME_ITEM_ITEM_TYPE then
        local ItemName = p1.ItemName
        local child = ReplicatedStorage.Resource.HomeItem:FindFirstChild(ItemName)

        if not child then
            warn("Missing homeItemModel for: " .. ItemName)

            return nil
        end

        local t1 = {}

        for _, child in child:GetChildren() do
            if child:IsA("ValueBase") then
                t1[child.Name] = child.Value
            end
        end

        return t1
    end

    if ItemType == PlayerDataConsts.ITEM_SKIN_ITEM_TYPE then
        return getItemSkinForName(p1.SkinName)
    end

    if ItemType == PlayerDataConsts.SAFE_ITEM_TYPE then
        return SAFE_DATA[p1.TypeEnum]
    end

    if ItemType == PlayerDataConsts.CONSUMABLE_ITEM_TYPE then
        return ConsumablesData[p1.ItemName]
    end

    error("Could not find store data for itemOwned, invalid itemType: " .. tostring(ItemType))
end

function ItemUtils.getItemTablesForItemType(itemType)
    local ItemType = itemType.ItemType

    if ItemType == PlayerDataConsts.VEHICLE_ITEM_TYPE then
        local t2 = {}

        for _, value in VehicleData do
            table.insert(t2, ItemUtils.createVehicleItemTable(value.Make))
        end

        return t2
    end

    if ItemType == PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE then
        local t3 = {}
        local CategoryName = itemType.CategoryName

        for _, item in StoreData.GetCategoryByName(CategoryName).Items do
            table.insert(t3, ItemUtils.createVehicleCustomizationItemTable(CategoryName, item.Name))
        end

        return t3
    end

    if ItemType == PlayerDataConsts.HOME_ITEM_ITEM_TYPE then
        local t4 = {}

        for _, child in ReplicatedStorage.Resource.HomeItem:GetChildren() do
            table.insert(t4, ItemUtils.createHomeItemItemTable(child.Name))
        end

        return t4
    end

    if ItemType == PlayerDataConsts.ITEM_SKIN_ITEM_TYPE then
        local t5 = {}

        for _, value in ItemSkinList do
            table.insert(t5, ItemUtils.createItemSkinTable(value.Name))
        end

        return t5
    end

    if ItemType == PlayerDataConsts.SAFE_ITEM_TYPE then
        local t6 = {}

        for typeEnum in SafesConsts.TYPE_ENUM:GetEnumItems() do
            table.insert(t6, ItemUtils.createSafeTable(typeEnum))
        end

        return t6
    end

    if ItemType == PlayerDataConsts.CONSUMABLE_ITEM_TYPE then
        local t7 = {}

        for itemName in ConsumablesData do
            table.insert(t7, ItemUtils.createConsumableTable(itemName))
        end

        return t7
    end

    error("Could not find item type data for itemOwned, invalid itemType: " .. tostring(ItemType))
end

function ItemUtils.isTradeable(p2)
    local storeData = ItemUtils.getStoreData(p2)

    assert(typeof(storeData) == "table", "itemData is not a table")

    return not storeData.NoTrade
end

function ItemUtils.validateItemTableFormat(itemTableFormat)
    if itemTableFormat.ItemType == PlayerDataConsts.VEHICLE_ITEM_TYPE then
        assert(typeof(itemTableFormat.Make) == "string", "Invalid make given for vehicle")
    elseif itemTableFormat.ItemType == PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE then
        assert(typeof(itemTableFormat.ItemName) == "string", "Invalid ItemName given for vehicle customization")

        local CategoryName = itemTableFormat.CategoryName

        assert(typeof(CategoryName) == "string", "Invalid CategoryName given for vehicle customization")

        if not OwnershipConsts.VEHICLE_CUSTOMIZATION_CATEGORY_NAME_SET[CategoryName] then
            local v2 = "Invalid CategoryName for vehicle customization: " .. CategoryName

            error(v2)
        end
    elseif itemTableFormat.ItemType == PlayerDataConsts.HOME_ITEM_ITEM_TYPE then
        assert(typeof(itemTableFormat.ItemName) == "string", "Invalid ItemName given for home item")
    elseif itemTableFormat.ItemType == PlayerDataConsts.ITEM_SKIN_ITEM_TYPE then
        assert(typeof(itemTableFormat.SkinName) == "string", "Invalid SkinName given for item skin")
    elseif itemTableFormat.ItemType == PlayerDataConsts.SAFE_ITEM_TYPE then
        assert(typeof(itemTableFormat.TypeEnum) == "number", "Invalid TypeEnum given for item skin")
    elseif itemTableFormat.ItemType == PlayerDataConsts.CONSUMABLE_ITEM_TYPE then
        local ItemName = itemTableFormat.ItemName

        assert(typeof(ItemName) == "string", "Invalid ItemName type given for consumable")
        assert(ConsumablesData[ItemName], "Unknown consumable itemName")
    else
        local v3 = "Invalid ItemType: " .. itemTableFormat.ItemType

        error(v3)
    end
end

function ItemUtils.getStrippedItemTable(itemTableFormat)
    local ItemType = itemTableFormat.ItemType
    local strippedItemTable = {
        itemType = ItemType,
        uid = itemTableFormat.Id,
        created = itemTableFormat.CreationTime
    }

    if ItemType == PlayerDataConsts.VEHICLE_ITEM_TYPE then
        strippedItemTable.name = itemTableFormat.Make

        return strippedItemTable
    end

    if ItemType == PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE then
        strippedItemTable.subItemType = itemTableFormat.CategoryName
        strippedItemTable.name = itemTableFormat.ItemName

        return strippedItemTable
    end

    if ItemType == PlayerDataConsts.HOME_ITEM_ITEM_TYPE then
        strippedItemTable.name = itemTableFormat.ItemName

        return strippedItemTable
    end

    if ItemType == PlayerDataConsts.ITEM_SKIN_ITEM_TYPE then
        strippedItemTable.name = itemTableFormat.SkinName

        return strippedItemTable
    end

    if ItemType == PlayerDataConsts.SAFE_ITEM_TYPE then
        strippedItemTable.name = SafesConsts.TYPE_ENUM:GetValueFromEnum(itemTableFormat.TypeEnum)
    elseif ItemType == PlayerDataConsts.CONSUMABLE_ITEM_TYPE then
        strippedItemTable.name = itemTableFormat.ItemName
    end

    return strippedItemTable
end

function ItemUtils.getFullNameFromTable(itemTableFormat)
    local t8 = {}

    ItemUtils.validateItemTableFormat(itemTableFormat)

    local strippedItemTable = ItemUtils.getStrippedItemTable(itemTableFormat)

    table.insert(t8, strippedItemTable.itemType)

    if strippedItemTable.subItemType then
        table.insert(t8, strippedItemTable.subItemType)
    end

    table.insert(t8, strippedItemTable.name)

    return table.concat(t8, "."), strippedItemTable
end

function ItemUtils.getTranslatedTitleFromItemTable(itemTableFormat, p3)
    local v4, v5 = ItemUtils.getFullNameFromTable(itemTableFormat)
    local ItemType = itemTableFormat.ItemType

    if ItemType == PlayerDataConsts.SAFE_ITEM_TYPE then
        return SafesConsts.SAFE_DATA[itemTableFormat.TypeEnum].Title
    end

    if ItemType == PlayerDataConsts.HOME_ITEM_ITEM_TYPE
        or ItemType == PlayerDataConsts.ITEM_SKIN_ITEM_TYPE
        or ItemType == PlayerDataConsts.CONSUMABLE_ITEM_TYPE then
        return v5.name
    end

    if p3 then
        return Localization:EnglishFormatByKey(v4)
    end

    return Localization:FormatByKey(v4)
end

return ItemUtils
