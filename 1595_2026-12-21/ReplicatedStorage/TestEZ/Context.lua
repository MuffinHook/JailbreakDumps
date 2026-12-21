local Context = {}

function Context.new(p1)
    local t1 = {}
    local t2 = {}

    t1.__index = t2

    if p1 then
        for key, value in pairs(getmetatable(p1).__index) do
            t2[key] = value
        end
    end

    function t1.__newindex(_, key, value)
        if t2[key] ~= nil then
        end

        assert(t2, string.format("Cannot reassign %s in context", (tostring(key))))
        t2[key] = value
    end

    return (setmetatable({}, t1))
end

return Context
