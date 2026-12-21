local Expectation = require(script.Parent.Expectation)
local checkMatcherNameCollisions = Expectation.checkMatcherNameCollisions

local function copy(p1)
    local t1 = {}

    for key, value in pairs(p1) do
        t1[key] = value
    end

    return t1
end

local ExpectationContext = {}

ExpectationContext.__index = ExpectationContext

function ExpectationContext.new(p2)
    local t2 = {}
    local extensions

    if p2 then
        local _extensions = p2._extensions

        extensions = {}

        for key, extension in pairs(_extensions) do
            extensions[key] = extension
        end

        if not extensions then
            extensions = {}
        end
    else
        extensions = {}
    end

    t2._extensions = extensions

    return (setmetatable(t2, ExpectationContext))
end

function ExpectationContext.startExpectationChain(self, ...)
    return Expectation.new(...):extend(self._extensions)
end

function ExpectationContext.extend(self, extensions)
    for key, extension in pairs(extensions) do
        if self._extensions[key] ~= nil then
        end

        assert(v1, string.format("Cannot reassign %q in expect.extend", key))
        assert(checkMatcherNameCollisions(key), string.format("Cannot overwrite matcher %q; it already exists", key))
        self._extensions[key] = extension
    end
end

return ExpectationContext
