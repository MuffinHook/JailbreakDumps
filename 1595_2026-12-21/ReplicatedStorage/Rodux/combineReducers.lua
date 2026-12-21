local function combineReducers(p1)
    return function(t1, p2)
        if t1 == nil then
            t1 = {}
        end

        local t2 = {}

        for key, value in pairs(p1) do
            t2[key] = value(t1[key], p2)
        end

        return t2
    end
end

return combineReducers
