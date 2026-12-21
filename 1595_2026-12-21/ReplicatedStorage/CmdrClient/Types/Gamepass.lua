local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Util = require(ReplicatedStorage.CmdrClient.Shared.Util)
local GamepassData = require(ReplicatedStorage.Gamepass.GamepassData)
local titles = {}

for _, value in GamepassData do
    table.insert(titles, value.Title)
end

local FuzzyFinder = Util.MakeFuzzyFinder(titles)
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
    registry:RegisterType("gamepass", t1)
end
