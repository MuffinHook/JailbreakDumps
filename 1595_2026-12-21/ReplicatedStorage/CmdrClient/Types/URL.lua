local Util = require(script.Parent.Parent.Shared.Util)
local t1 = {
    Validate = function(p1)
        if p1:match("^https?://.+$") then
            return true
        end

        return false, "URLs must begin with http:// or https://"
    end,
    Parse = function(p2)
        return p2
    end
}

return function(registry)
    registry:RegisterType("url", t1)
    registry:RegisterType("urls", Util.MakeListableType(t1))
end
