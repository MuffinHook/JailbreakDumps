local Util = require(script.Parent.Parent.Shared.Util)
local t1 = {
    Validate = function(p1)
        return p1 ~= nil
    end,
    Parse = function(p2)
        return (tostring(p2))
    end
}
local t2 = {
    Transform = function(p3)
        return (tonumber(p3))
    end,
    Validate = function(p4)
        return p4 ~= nil
    end,
    Parse = function(p5)
        return p5
    end
}
local t3 = {
    Transform = function(p6)
        return (tonumber(p6))
    end,
    Validate = function(p7)
        return p7 ~= nil and p7 == math.floor(p7), "Only whole numbers are valid."
    end,
    Parse = function(p8)
        return p8
    end
}
local t4 = {
    Transform = function(p9)
        return (tonumber(p9))
    end,
    Validate = function(p10)
        return p10 ~= nil and p10 == math.floor(p10) and p10 > 0, "Only positive whole numbers are valid."
    end,
    Parse = function(p11)
        return p11
    end
}
local t5 = {
    Transform = function(p12)
        return (tonumber(p12))
    end,
    Validate = function(p13)
        return p13 ~= nil and p13 == math.floor(p13) and p13 >= 0, "Only non-negative whole numbers are valid."
    end,
    Parse = function(p14)
        return p14
    end
}
local t6 = {
    Transform = function(p15)
        return (tonumber(p15))
    end,
    Validate = function(p16)
        return p16 ~= nil and p16 == math.floor(p16) and p16 >= 0 and p16 <= 255, "Only bytes are valid."
    end,
    Parse = function(p17)
        return p17
    end
}
local t7 = {
    Transform = function(p18)
        return (tonumber(p18))
    end,
    Validate = function(p19)
        return p19 ~= nil and p19 == math.floor(p19) and p19 >= 0 and p19 <= 9, "Only digits are valid."
    end,
    Parse = function(p20)
        return p20
    end
}
local Dictionary = Util.MakeDictionary({ "true", "t", "yes", "y", "on", "enable", "enabled", "1", "+" })
local Dictionary2 = Util.MakeDictionary({ "false", "f", "no", "n", "off", "disable", "disabled", "0", "-" })
local t8 = {
    Transform = function(str)
        return str:lower()
    end,
    Validate = function(p21)
        return Dictionary[p21] ~= nil or Dictionary2[p21] ~= nil, "Please use true/yes/on or false/no/off."
    end,
    Parse = function(p22)
        if Dictionary[p22] then
            return true
        end

        if Dictionary2[p22] then
            return false
        end

        return nil
    end
}

return function(registry)
    registry:RegisterType("string", t1)
    registry:RegisterType("number", t2)
    registry:RegisterType("integer", t3)
    registry:RegisterType("positiveInteger", t4)
    registry:RegisterType("nonNegativeInteger", t5)
    registry:RegisterType("byte", t6)
    registry:RegisterType("digit", t7)
    registry:RegisterType("boolean", t8)
    registry:RegisterType("strings", Util.MakeListableType(t1))
    registry:RegisterType("numbers", Util.MakeListableType(t2))
    registry:RegisterType("integers", Util.MakeListableType(t3))
    registry:RegisterType("positiveIntegers", Util.MakeListableType(t4))
    registry:RegisterType("nonNegativeIntegers", Util.MakeListableType(t5))
    registry:RegisterType("bytes", Util.MakeListableType(t6))
    registry:RegisterType("digits", Util.MakeListableType(t7))
    registry:RegisterType("booleans", Util.MakeListableType(t8))
end
