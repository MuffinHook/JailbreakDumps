local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local Util = require(ReplicatedStorage.CmdrClient.Shared.Util)
local v1 = TableUtils.map(ReplicatedStorage.Resource.ItemSystem.Models:GetChildren(), function(p1)
    return p1.Name
end)
local FuzzyFinder = Util.MakeFuzzyFinder(v1)
local t1 = {
    Transform = function(p2)
        return FuzzyFinder(p2)
    end,
    Validate = function(p3)
        return #p3 > 0, "No valid vehicle makes with that name could be found."
    end,
    Autocomplete = function(p4)
        return p4
    end,
    Parse = function(p5)
        return p5[1]
    end
}

return function(registry)
    registry:RegisterType("tool", t1)
    registry:RegisterType("tools", Util.MakeListableType(t1))
end
