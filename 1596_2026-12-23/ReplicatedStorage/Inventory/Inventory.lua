local InventoryUtils = require(script.Parent.InventoryUtils)
local Inventory = {}

Inventory.__index = Inventory

function Inventory.new(obj)
    local self = {}

    setmetatable(self, Inventory)
    self.obj = obj

    return self
end

function Inventory.HasItem(self, item)
    return InventoryUtils.doesInventoryValueHave(self.obj, item)
end

function Inventory.Destroy(_)
end

return Inventory
