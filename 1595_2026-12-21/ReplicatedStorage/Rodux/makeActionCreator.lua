local function makeActionCreator(name, p1)
    assert(type(name) == "string", "Bad argument #1: Expected a string name for the action creator")
    assert(type(p1) == "function", "Bad argument #2: Expected a function that creates action objects")

    return (setmetatable({
        name = name
    }, {
        __call = function(_, ...)
            local v1 = p1(...)

            assert(type(v1) == "table", "Invalid action: An action creator must return a table")
            v1.type = name

            return v1
        end
    }))
end

return makeActionCreator
