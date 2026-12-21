local assign = require(script.Parent.assign)
local None = require(script.Parent.None)
local Ref = require(script.Parent.PropMarkers.Ref)
local v1 = require(script.Parent.GlobalConfig).get()
local t1 = {
    [Ref] = None
}

local function forwardRef(p1)
    if v1.typeChecks then
        assert(typeof(p1) == "function", "Expected arg #1 to be a function")
    end

    return function(p2)
        local v2 = p2[Ref]

        return p1(assign({}, p2, t1), v2)
    end
end

return forwardRef
