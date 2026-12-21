local Binding = require(script.Parent.Binding)

local function createRef()
    local binding = Binding.create(nil)
    local ref = {}

    setmetatable(ref, {
        __index = function(_, key)
            if key == "current" then
                return binding:getValue()
            end

            return binding[key]
        end,
        __newindex = function(_, key, value)
            if key == "current" then
                error("Cannot assign to the 'current' property of refs", 2)
            end

            binding[key] = value
        end,
        __tostring = function(_)
            return ("RoactRef(%s)"):format((tostring(binding:getValue())))
        end
    })

    return ref
end

return createRef
