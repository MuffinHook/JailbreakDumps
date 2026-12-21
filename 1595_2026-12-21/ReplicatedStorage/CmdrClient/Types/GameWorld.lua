local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunConsts = require(ReplicatedStorage.App.RunConsts)
local Util = require(ReplicatedStorage.CmdrClient.Shared.Util)
local t1 = {}

for _, value in RunConsts.PLACE_ID_TO_WORLD_MAP do
    if table.find(t1, value) == nil then
        table.insert(t1, value)
    end
end

local FuzzyFinder = Util.MakeFuzzyFinder(t1)
local t2 = {
    Transform = function(p1)
        return FuzzyFinder(p1)
    end,
    Validate = function(p2)
        return #p2 > 0, "No valid world with that name could be found."
    end,
    Autocomplete = function(p3)
        return p3
    end,
    Parse = function(p4)
        return p4[1]
    end
}

return function(registry)
    registry:RegisterType("world", t2)
end
