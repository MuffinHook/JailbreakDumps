local function tracebackReporter(p1)
    return debug.traceback(p1)
end

local function thunkMiddleware(callback, p2)
    return function(p3)
        if typeof(p3) ~= "function" then
            return callback(p3)
        end

        local v1, thrownValue = xpcall(function()
            return p3(p2)
        end, tracebackReporter)

        if not v1 then
            p2._errorReporter.reportReducerError(p2:getState(), p3, {
                message = "Caught error in thunk",
                thrownValue = thrownValue
            })

            return nil
        end

        return thrownValue
    end
end

return thunkMiddleware
