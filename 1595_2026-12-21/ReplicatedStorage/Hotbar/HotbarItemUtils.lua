local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HotbarItemConsts = require(ReplicatedStorage.Hotbar.HotbarItemConsts)
local InventoryItemConsts = require(ReplicatedStorage.Inventory.InventoryItemConsts)
local HotbarItemUtils = {}

function HotbarItemUtils.calculateNewIndex(p1, p2, p3)
    if p1 == p2 then
        return p3
    end

    if p2 < p3 then
        if p2 < p1 and p1 <= p3 then
            return p1 - 1
        end
    elseif p3 < p2 and p1 < p2 and p3 <= p1 then
        return p1 + 1
    end

    return p1
end

function HotbarItemUtils.getOnHotbar(inventoryItemValue)
    assert(
        CollectionService:HasTag(inventoryItemValue, InventoryItemConsts.TAG_NAME),
        "provided inventoryItemValue is not an InventoryItem"
    )

    return CollectionService:HasTag(inventoryItemValue, HotbarItemConsts.TAG_NAME)
end

function HotbarItemUtils.setOnHotbar(inventoryItemValue, value)
    assert(
        CollectionService:HasTag(inventoryItemValue, InventoryItemConsts.TAG_NAME),
        "provided inventoryItemValue is not an InventoryItem"
    )
    assert(typeof(value) == "boolean", "value must be a boolean")

    if value then
        CollectionService:AddTag(inventoryItemValue, HotbarItemConsts.TAG_NAME)
    else
        CollectionService:RemoveTag(inventoryItemValue, HotbarItemConsts.TAG_NAME)
    end
end

function HotbarItemUtils.getDisplayOrder(hotbarItemValue)
    assert(
        CollectionService:HasTag(hotbarItemValue, HotbarItemConsts.TAG_NAME),
        "provided hotbarItemValue is not a HotbarItem"
    )

    return hotbarItemValue:GetAttribute(HotbarItemConsts.DISPLAY_ORDER_ATTR_NAME)
end

function HotbarItemUtils.setDisplayOrder(hotbarItemValue, value)
    assert(
        CollectionService:HasTag(hotbarItemValue, HotbarItemConsts.TAG_NAME),
        "provided hotbarItemValue is not a HotbarItem"
    )
    assert(typeof(value) == "number", "value must be a string")
    hotbarItemValue:SetAttribute(HotbarItemConsts.DISPLAY_ORDER_ATTR_NAME, value)
end

function HotbarItemUtils.getImageSrc(hotbarItemValue)
    assert(
        CollectionService:HasTag(hotbarItemValue, HotbarItemConsts.TAG_NAME),
        "provided hotbarItemValue is not a HotbarItem"
    )

    return hotbarItemValue:GetAttribute(HotbarItemConsts.IMAGE_SRC_ATTR_NAME)
end

function HotbarItemUtils.setImageSrc(hotbarItemValue, value)
    assert(
        CollectionService:HasTag(hotbarItemValue, HotbarItemConsts.TAG_NAME),
        "provided hotbarItemValue is not a HotbarItem"
    )
    assert(typeof(value) == "string", "value must be a string")
    hotbarItemValue:SetAttribute(HotbarItemConsts.IMAGE_SRC_ATTR_NAME, value)
end

function HotbarItemUtils.setBind(hotbarItemValue, value)
    assert(
        CollectionService:HasTag(hotbarItemValue, HotbarItemConsts.TAG_NAME),
        "provided hotbarItemValue is not a HotbarItem"
    )
    assert(typeof(value) == "string", "value must be a string")
    hotbarItemValue:SetAttribute(HotbarItemConsts.IMAGE_SRC_ATTR_NAME, value)
end

return HotbarItemUtils
