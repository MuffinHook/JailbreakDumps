local ActionButtonDefaults = require(script.Parent.ActionButtonDefaults)
local ActionButtonLayoutValidate = {}

local function isFiniteNumber(number)
    return typeof(number) == "number" and number == number and number ~= (1/0) and number ~= (-1/0)
end

local function validateEntry(p1, p2)
    if typeof(p1) ~= "string" then
        return false, "name must be string"
    end

    if not ActionButtonDefaults.isKnownName(p1) then
        return false, "unknown button name"
    end

    if typeof(p2) ~= "table" then
        return false, "entry must be table"
    end

    local n1 = 0

    for key, value in pairs(p2) do
        n1 += 1

        if key ~= "x" and key ~= "y" and key ~= "size" then
            return false, "unexpected entry key"
        end

        if typeof(value) ~= "number" or value ~= value or value == (1/0) or value == (-1/0) then
            return false, "entry values must be finite numbers"
        end
    end

    if n1 ~= 3 then
        return false, "entry must have exactly x, y, size"
    end

    if p2.x < ActionButtonDefaults.RIGHT_SIDE_MIN_X or p2.x > 1 then
        return false, "x out of range"
    end

    if p2.y < 0 or p2.y > 1 then
        return false, "y out of range"
    end

    if p2.size < ActionButtonDefaults.SIZE_MIN or p2.size > ActionButtonDefaults.SIZE_MAX then
        return false, "size out of range"
    end

    return true
end

function ActionButtonLayoutValidate.validate(p3)
    if typeof(p3) ~= "table" then
        return nil, "layouts must be table"
    end

    if p3[1] ~= nil then
        return nil, "layouts must be map keyed by name"
    end

    local n2 = 0
    local t1 = {}

    for key, value in pairs(p3) do
        n2 += 1

        if n2 > 64 then
            return nil, "too many entries"
        end

        local v1, v2 = validateEntry(key, value)

        if not v1 then
            return nil, v2
        end

        t1[key] = ActionButtonDefaults.clampLayout(value)
    end

    return t1
end

ActionButtonLayoutValidate.SETTING_KEY = "actionButtonLayout"

return ActionButtonLayoutValidate
