local Util = require(script.Parent.Parent.Shared.Util)

return function(registry)
    local t1 = {
        Transform = function(p1)
            return Util.MakeFuzzyFinder(registry:GetTypeNames())(p1)
        end,
        Validate = function(p2)
            return #p2 > 0, "No type with that name could be found."
        end,
        Autocomplete = function(p3)
            return p3
        end,
        Parse = function(p4)
            return p4[1]
        end
    }

    registry:RegisterType("type", t1)
    registry:RegisterType("types", Util.MakeListableType(t1))
end
