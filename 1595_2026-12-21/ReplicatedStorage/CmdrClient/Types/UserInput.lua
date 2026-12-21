local Util = require(script.Parent.Parent.Shared.Util)
local EnumItems = Enum.UserInputType:GetEnumItems()

for _, enumItem in pairs(Enum.KeyCode:GetEnumItems()) do
    EnumItems[#EnumItems + 1] = enumItem
end

local t1 = {
    Transform = function(p1)
        return Util.MakeFuzzyFinder(EnumItems)(p1)
    end,
    Validate = function(p2)
        return #p2 > 0
    end,
    Autocomplete = function(p3)
        return Util.GetNames(p3)
    end,
    Parse = function(p4)
        return p4[1]
    end
}

return function(registry)
    registry:RegisterType("userInput", t1)
    registry:RegisterType("userInputs", Util.MakeListableType(t1))
end
