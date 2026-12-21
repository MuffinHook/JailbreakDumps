local Util = require(script.Parent.Parent.Shared.Util)
local SequenceType = Util.MakeSequenceType({
    Prefixes = "# hexColor3 ! brickColor3",
    Length = 3,
    ValidateEach = function(p1, p2)
        if p1 == nil then
            return false, ("Invalid or missing number at position %d in Color3 type."):format(p2)
        end

        if p1 < 0 or p1 > 255 then
            return false, ("Number out of acceptable range 0-255 at position %d in Color3 type."):format(p2)
        end

        if p1 % 1 ~= 0 then
            return false, ("Number is not an integer at position %d in Color3 type."):format(p2)
        end

        return true
    end,
    TransformEach = tonumber,
    Constructor = Color3.fromRGB
})

local function parseHexDigit(hexDigit)
    if #hexDigit == 1 then
        hexDigit ..= hexDigit
    end

    return (tonumber(hexDigit, 16))
end

local t1 = {
    Transform = function(p3)
        local v1, v2, v3 = p3:match("^#?(%x%x?)(%x%x?)(%x%x?)$")

        return Util.Each(parseHexDigit, v1, v2, v3)
    end,
    Validate = function(p4, p5, p6)
        return p4 ~= nil and p5 ~= nil and p6 ~= nil, "Invalid hex color"
    end,
    Parse = function(...)
        return Color3.fromRGB(...)
    end
}

return function(registry)
    registry:RegisterType("color3", SequenceType)
    registry:RegisterType(
        "color3s",
        Util.MakeListableType(SequenceType, {
            Prefixes = "# hexColor3s ! brickColor3s"
        })
    )
    registry:RegisterType("hexColor3", t1)
    registry:RegisterType("hexColor3s", Util.MakeListableType(t1))
end
