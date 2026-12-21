local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Util = require(ReplicatedStorage.CmdrClient.Shared.Util)
local TYPE_ENUM_TO_NAME = require(ReplicatedStorage.AirDrop.AirDropConsts).TYPE_ENUM_TO_NAME
local FuzzyFinder = Util.MakeFuzzyFinder(TYPE_ENUM_TO_NAME)
local t1 = {
    Transform = function(p1)
        return FuzzyFinder(p1)
    end,
    Validate = function(p2)
        return #p2 > 0, "No valid airDropDifficulty with that name could be found."
    end,
    Autocomplete = function(p3)
        return p3
    end,
    Parse = function(p4)
        return p4[1]
    end
}

return function(registry)
    registry:RegisterType("airDropDifficulty", t1)
end
