local proxy = newproxy(true)
local mt = getmetatable(proxy)

function mt.__tostring()
    return "None"
end

return {
    None = proxy,
    merge = function(...)
        local t1 = {}

        for i = 1, select("#", ...) do
            local v1 = select(i, ...)

            if v1 ~= nil then
                for key, value in pairs(v1) do
                    if value == proxy then
                        t1[key] = nil
                    else
                        t1[key] = value
                    end
                end
            end
        end

        return t1
    end
}
