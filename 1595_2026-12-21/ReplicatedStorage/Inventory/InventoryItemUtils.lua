local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local InventoryItemConsts = require(script.Parent.InventoryItemConsts)
local InventoryItemUtils = {}

local function getEquippedAttrName(inventoryItemValue)
    if RunService:IsServer() or InventoryItemUtils.getOwner(inventoryItemValue) ~= Players.LocalPlayer then
        return InventoryItemConsts.EQUIPPED_ATTR_NAME
    end

    return InventoryItemConsts.EQUIPPED_LOCAL_ATTR_NAME
end

function InventoryItemUtils.getEquipped(inventoryItemValue)
    assert(
        CollectionService:HasTag(inventoryItemValue, InventoryItemConsts.TAG_NAME),
        "provided inventoryItemValue is not a InventoryItem"
    )

    return (inventoryItemValue:GetAttribute(if RunService:IsServer() or InventoryItemUtils.getOwner(inventoryItemValue) ~= Players.LocalPlayer then InventoryItemConsts.EQUIPPED_ATTR_NAME else InventoryItemConsts.EQUIPPED_LOCAL_ATTR_NAME) or 0) % 2 == 1
end

function InventoryItemUtils.setEquipped(inventoryItemValue, value)
    assert(
        CollectionService:HasTag(inventoryItemValue, InventoryItemConsts.TAG_NAME),
        "provided inventoryItemValue is not a InventoryItem"
    )
    assert(typeof(value) == "boolean", "value must be a boolean")

    local Attribute = inventoryItemValue:GetAttribute(if RunService:IsServer() or InventoryItemUtils.getOwner(inventoryItemValue) ~= Players.LocalPlayer then InventoryItemConsts.EQUIPPED_ATTR_NAME else InventoryItemConsts.EQUIPPED_LOCAL_ATTR_NAME) or 0
    local v1 = if value then 1 else 0
    local v2 = Attribute + (Attribute % 2 - v1 + 2)

    if v2 % 2 ~= Attribute % 2 then
        inventoryItemValue:SetAttribute(
            if RunService:IsServer() or InventoryItemUtils.getOwner(inventoryItemValue) ~= Players.LocalPlayer then InventoryItemConsts.EQUIPPED_ATTR_NAME else InventoryItemConsts.EQUIPPED_LOCAL_ATTR_NAME,
            v2
        )
    end
end

function InventoryItemUtils.getEquippedSignal(inventoryItemValue)
    assert(
        CollectionService:HasTag(inventoryItemValue, InventoryItemConsts.TAG_NAME),
        "provided inventoryItemValue is not a InventoryItem"
    )

    return inventoryItemValue:GetAttributeChangedSignal(if RunService:IsServer() or InventoryItemUtils.getOwner(inventoryItemValue) ~= Players.LocalPlayer then InventoryItemConsts.EQUIPPED_ATTR_NAME else InventoryItemConsts.EQUIPPED_LOCAL_ATTR_NAME)
end

function InventoryItemUtils.getLocked(inventoryItemValue)
    assert(
        CollectionService:HasTag(inventoryItemValue, InventoryItemConsts.TAG_NAME),
        "provided inventoryItemValue is not a InventoryItem"
    )

    return inventoryItemValue:GetAttribute(InventoryItemConsts.LOCKED_ATTR_NAME)
end

function InventoryItemUtils.setLocked(inventoryItemValue, value)
    assert(
        CollectionService:HasTag(inventoryItemValue, InventoryItemConsts.TAG_NAME),
        "provided inventoryItemValue is not a InventoryItem"
    )
    assert(typeof(value) == "boolean", "value must be a boolean")
    inventoryItemValue:SetAttribute(InventoryItemConsts.LOCKED_ATTR_NAME, value)
end

function InventoryItemUtils.getPriority(inventoryItemValue)
    assert(
        CollectionService:HasTag(inventoryItemValue, InventoryItemConsts.TAG_NAME),
        "provided inventoryItemValue is not a InventoryItem"
    )

    return inventoryItemValue:GetAttribute(InventoryItemConsts.PRIORITY_ATTR_NAME)
end

function InventoryItemUtils.setPriority(inventoryItemValue, value)
    assert(
        CollectionService:HasTag(inventoryItemValue, InventoryItemConsts.TAG_NAME),
        "provided inventoryItemValue is not a InventoryItem"
    )
    assert(typeof(value) == "number", "value must be a number")
    inventoryItemValue:SetAttribute(InventoryItemConsts.PRIORITY_ATTR_NAME, value)
end

function InventoryItemUtils.getName(inventoryItemValue)
    assert(
        CollectionService:HasTag(inventoryItemValue, InventoryItemConsts.TAG_NAME),
        "provided inventoryItemValue is not a InventoryItem"
    )

    return inventoryItemValue.Name
end

function InventoryItemUtils.setName(inventoryItemValue, value)
    assert(
        CollectionService:HasTag(inventoryItemValue, InventoryItemConsts.TAG_NAME),
        "provided inventoryItemValue is not a InventoryItem"
    )
    assert(typeof(value) == "string", "value must be a string")
    inventoryItemValue.Name = value
end

function InventoryItemUtils.getAttr(inventoryItem, attribute)
    return inventoryItem:GetAttribute(attribute)
end

function InventoryItemUtils.setAttr(inventoryItem, attribute, p1)
    inventoryItem:SetAttribute(attribute, p1)
end

function InventoryItemUtils.getOwner(inventoryItemValue)
    assert(
        CollectionService:HasTag(inventoryItemValue, InventoryItemConsts.TAG_NAME),
        "provided inventoryItemValue is not a InventoryItem"
    )

    local ParentParent = inventoryItemValue.Parent.Parent

    return if ParentParent.Parent == game:GetService("Players") then ParentParent else nil
end

return InventoryItemUtils
