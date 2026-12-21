local assertDeepEqual = require(script.Parent.assertDeepEqual)

local function createSpy(p1)
    local spy = {}

    spy.callCount = 0
    spy.values = {}
    spy.valuesLength = 0

    function spy.value(...)
        spy.callCount += 1
        spy.values = { ... }
        spy.valuesLength = select("#", ...)

        if p1 ~= nil then
            return p1(...)
        end

        return nil
    end

    function spy.assertCalledWith(_, ...)
        local count = select("#", ...)

        if spy.valuesLength ~= count then
            error(("Expected %d arguments, but was called with %d arguments"):format(spy.valuesLength, count), 2)
        end

        for i = 1, count do
            local v1 = select(i, ...)

            assert(spy.values[i] == v1, "value differs")
        end
    end

    function spy.assertCalledWithDeepEqual(_, ...)
        local count = select("#", ...)

        if spy.valuesLength ~= count then
            error(("Expected %d arguments, but was called with %d arguments"):format(spy.valuesLength, count), 2)
        end

        for i = 1, count do
            local v2 = select(i, ...)

            assertDeepEqual(spy.values[i], v2)
        end
    end

    function spy.captureValues(_, ...)
        local count = select("#", ...)
        local t1 = {}

        assert(spy.valuesLength == count, "length of expected values differs from stored values")

        for i = 1, count do
            t1[select(i, ...)] = spy.values[i]
        end

        return t1
    end

    setmetatable(spy, {
        __index = function(_, key)
            error(("%q is not a valid member of spy"):format(key))
        end
    })

    return spy
end

return createSpy
