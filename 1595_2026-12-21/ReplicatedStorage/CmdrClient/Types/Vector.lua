local Util = require(script.Parent.Parent.Shared.Util)

local function validateVector(p1, p2)
    if p1 == nil then
        return false, ("Invalid or missing number at position %d in Vector type."):format(p2)
    end

    return true
end

local SequenceType = Util.MakeSequenceType({
    Length = 3,
    ValidateEach = validateVector,
    TransformEach = tonumber,
    Constructor = Vector3.new
})
local SequenceType2 = Util.MakeSequenceType({
    Length = 2,
    ValidateEach = validateVector,
    TransformEach = tonumber,
    Constructor = Vector2.new
})

return function(registry)
    registry:RegisterType("vector3", SequenceType)
    registry:RegisterType("vector3s", Util.MakeListableType(SequenceType))
    registry:RegisterType("vector2", SequenceType2)
    registry:RegisterType("vector2s", Util.MakeListableType(SequenceType2))
end
