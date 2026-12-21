local function resultHandler(p1, p2, ...)
    if not p2 then
        local v1 = ...

        error(debug.traceback(p1, v1), 2)
    end

    if coroutine.status(p1) ~= "dead" then
        error(debug.traceback(p1, "Attempted to yield inside changed event!"), 2)
    end

    return ...
end

local function NoYield(p3, ...)
    local v2 = coroutine.create(p3)

    return resultHandler(v2, coroutine.resume(v2, ...))
end

return NoYield
