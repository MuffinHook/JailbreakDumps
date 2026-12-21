local prettyPrint = require(script.Parent.prettyPrint)
local loggerMiddleware = {
    outputFunction = print
}

function loggerMiddleware.middleware(callback, p1)
    return function(p2)
        local v1 = callback(p2)

        loggerMiddleware.outputFunction(("Action dispatched: %s\nState changed to: %s"):format(
            prettyPrint(p2),
            prettyPrint(p1:getState())
        ))

        return v1
    end
end

return loggerMiddleware
