local Util = require(script.Parent.Parent.Shared.Util)
local t1 = { "^%a[%w_]*$", "^%$%a[%w_]*$", "^%.%a[%w_]*$", "^%$%.%a[%w_]*$" }

return function(registry)
    local t2 = {
        Autocomplete = function(p1)
            return registry.Cmdr.Util.MakeFuzzyFinder(registry.Cmdr.Util.DictionaryKeys(registry:GetStore("vars_used")
                or {}))(p1)
        end,
        Validate = function(p2)
            for _, value in ipairs(t1) do
                if p2:match(value) then
                    return true
                end
            end

            return false, "Key names must start with an optional modifier: . $ or $. and must begin with a letter."
        end,
        Parse = function(p3)
            return p3
        end
    }

    registry:RegisterType("storedKey", t2)
    registry:RegisterType("storedKeys", Util.MakeListableType(t2))
end
