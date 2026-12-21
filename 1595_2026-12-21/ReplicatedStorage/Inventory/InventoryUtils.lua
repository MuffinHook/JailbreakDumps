local InventoryUtils = {}

function InventoryUtils.doesInventoryValueHave(inventoryValue, itemName)
    assert(inventoryValue, "missing inventoryValue")
    assert(itemName, "missing itemName")

    return inventoryValue:FindFirstChild(itemName) ~= nil
end

function InventoryUtils.getInventoryItemValue(inventoryValue, itemName)
    assert(inventoryValue, "missing inventoryValue")
    assert(itemName, "missing itemName")

    return inventoryValue:FindFirstChild(itemName)
end

return InventoryUtils
