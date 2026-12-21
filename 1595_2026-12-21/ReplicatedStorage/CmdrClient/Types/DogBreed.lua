local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Util = require(ReplicatedStorage.CmdrClient.Shared.Util)
local LIST_BREED = require(ReplicatedStorage.Game.Dog.DogConsts).LIST_BREED
local FuzzyFinder = Util.MakeFuzzyFinder(LIST_BREED)
local t1 = {
    Transform = function(p1)
        return FuzzyFinder(p1)
    end,
    Validate = function(p2)
        return #p2 > 0, "No valid breeds with that name could be found."
    end,
    Autocomplete = function(p3)
        return p3
    end,
    Parse = function(p4)
        return p4[1]
    end
}

return function(registry)
    registry:RegisterType("dogbreed", t1)
end
