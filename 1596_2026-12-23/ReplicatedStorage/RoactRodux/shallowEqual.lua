local function shallowEqual(p1, value_2s)
    if p1 == nil then
        return value_2s == nil
    end

    if value_2s == nil then
        return p1 == nil
    end

    for key, value in pairs(p1) do
        if value ~= value_2s[key] then
            return false
        end
    end

    for key, value in pairs(value_2s) do
        if value ~= p1[key] then
            return false
        end
    end

    return true
end

return shallowEqual
