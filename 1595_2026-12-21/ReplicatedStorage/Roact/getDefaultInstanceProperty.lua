local Nil = require(script.Parent.Symbol).named("Nil")
local t1 = {}

local function getDefaultInstanceProperty(p1, p2)
    local t2 = t1[p1]

    if t2 then
        local v2 = t2[p2]

        if v2 == Nil then
            return true, nil
        end

        if v2 ~= nil then
            return true, v2
        end
    else
        t2 = {}
        t1[p1] = t2
    end

    local v1 = Instance.new(p1)
    local ok, result = pcall(function()
        return v1[p2]
    end)

    v1:Destroy()

    if ok then
        if result == nil then
            t2[p2] = Nil

            return ok, result
        end

        t2[p2] = result
    end

    return ok, result
end

return getDefaultInstanceProperty
