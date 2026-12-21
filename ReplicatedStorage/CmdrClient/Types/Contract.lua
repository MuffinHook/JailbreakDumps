local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Util = require(ReplicatedStorage.CmdrClient.Shared.Util)

local function getContractNames()
    local contractNames = {}

    for _, moduleScript in ReplicatedStorage.Game.Contract.Data:QueryDescendants("ModuleScript") do
        table.insert(contractNames, moduleScript.Name)
    end

    table.sort(contractNames)

    return contractNames
end

local contractNames = getContractNames()
local FuzzyFinder = Util.MakeFuzzyFinder(contractNames)
local t1 = {
    Transform = function(p1)
        return FuzzyFinder(p1)
    end,
    Validate = function(p2)
        return #p2 > 0, "No valid contract with that name could be found."
    end,
    Autocomplete = function(p3)
        return p3
    end,
    Parse = function(p4)
        return p4[1]
    end
}

return function(registry)
    registry:RegisterType("contract", t1)
    registry:RegisterType("contracts", Util.MakeListableType(t1))
end
