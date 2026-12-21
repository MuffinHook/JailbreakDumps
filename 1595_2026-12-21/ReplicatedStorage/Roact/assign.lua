local None = require(script.Parent.None)

local function assign(p1, ...)
    for i = 1, select("#", ...) do
        local v1 = select(i, ...)

        if v1 ~= nil then
            for key, value in pairs(v1) do
                if value == None then
                    p1[key] = nil
                else
                    p1[key] = value
                end
            end
        end
    end

    return p1
end

return assign
