local function join(...)
    local t1 = {}

    for i = 1, select("#", ...) do
        local v1 = select(i, ...)

        if v1 ~= nil then
            for key, value in pairs(v1) do
                t1[key] = value
            end
        end
    end

    return t1
end

return join
