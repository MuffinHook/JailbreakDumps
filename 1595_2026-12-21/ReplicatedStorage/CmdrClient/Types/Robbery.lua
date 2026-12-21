local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Util = require(ReplicatedStorage.CmdrClient.Shared.Util)
local LIST_ROBBERY = require(ReplicatedStorage.Robbery.RobberyConsts).LIST_ROBBERY
local FuzzyFinder = Util.MakeFuzzyFinder(LIST_ROBBERY)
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
    registry:RegisterType("robbery", t1)
    registry:RegisterType("robberies", Util.MakeListableType(t1))
end
