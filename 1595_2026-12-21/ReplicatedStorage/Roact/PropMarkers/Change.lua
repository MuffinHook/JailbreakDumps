local Type = require(script.Parent.Parent.Type)
local Change = {}
local t1 = {
    __tostring = function(p1)
        return ("RoactHostChangeEvent(%s)"):format(p1.name)
    end
}

setmetatable(Change, {
    __index = function(_, name)
        local self = {
            [Type] = Type.HostChangeEvent,
            name = name
        }

        setmetatable(self, t1)
        Change[name] = self

        return self
    end
})

return Change
