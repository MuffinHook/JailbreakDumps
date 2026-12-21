local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Util = require(ReplicatedStorage.CmdrClient.Shared.Util)
local ConsumablesData = require(ReplicatedStorage.Consumables.ConsumablesData)
local keys = {}

for key, _ in ConsumablesData do
    table.insert(keys, key)
end

local FuzzyFinder = Util.MakeFuzzyFinder(keys)
local t1 = {
    Transform = function(p1)
        return FuzzyFinder(p1)
    end,
    Validate = function(p2)
        return #p2 > 0, "No valid consumable with that name could be found."
    end,
    Autocomplete = function(p3)
        return p3
    end,
    Parse = function(p4)
        return p4[1]
    end
}

return function(registry)
    registry:RegisterType("consumable", t1)
end
