local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameLocations = require(ReplicatedStorage.App.GameLocations)
local Util = require(ReplicatedStorage.CmdrClient.Shared.Util)
local keys = {}

for key in GameLocations do
    table.insert(keys, key)
end

local FuzzyFinder = Util.MakeFuzzyFinder(keys)
local t1 = {
    Transform = function(p1)
        return FuzzyFinder(p1)
    end,
    Validate = function(p2)
        return #p2 > 0, "No valid robbery with that name could be found."
    end,
    Autocomplete = function(p3)
        return p3
    end,
    Parse = function(p4)
        return p4[1]
    end
}

return function(registry)
    registry:RegisterType("gameLocation", t1)
end
