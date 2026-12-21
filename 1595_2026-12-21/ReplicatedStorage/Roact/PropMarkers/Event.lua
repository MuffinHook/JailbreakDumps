local Type = require(script.Parent.Parent.Type)
local Event = {}
local t1 = {
    __tostring = function(p1)
        return ("RoactHostEvent(%s)"):format(p1.name)
    end
}

setmetatable(Event, {
    __index = function(_, name)
        local self = {
            [Type] = Type.HostEvent,
            name = name
        }

        setmetatable(self, t1)
        Event[name] = self

        return self
    end
})

return Event
