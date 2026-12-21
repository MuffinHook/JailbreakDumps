local v1

local function acquireRunnerThreadAndCallEventHandler(callback, ...)
    v1 = nil
    callback(...)
end

local function runEventHandlerInFreeThread()
    while true do
        acquireRunnerThreadAndCallEventHandler(coroutine.yield())
    end
end

local t1 = {}

t1.__index = t1

function t1.new(signal, fn)
    return (setmetatable({
        _connected = true,
        _next = false,
        _signal = signal,
        _fn = fn
    }, t1))
end

function t1.Disconnect(next)
    next._connected = false

    if next._signal._handlerListHead == next then
        next._signal._handlerListHead = next._next
    else
        local _handlerListHead = next._signal._handlerListHead

        while _handlerListHead and _handlerListHead._next ~= next do
            _handlerListHead = _handlerListHead._next
        end

        if _handlerListHead then
            _handlerListHead._next = next._next
        end
    end
end

t1.Destroy = t1.Disconnect
setmetatable(t1, {
    __index = function(_, key)
        error(("Attempt to get Connection::%s (not a valid member)"):format((tostring(key))), 2)
    end,
    __newindex = function(_, key, _)
        error(("Attempt to set Connection::%s (not a valid member)"):format((tostring(key))), 2)
    end
})

local Signal = {}

Signal.__index = Signal

function Signal.new()
    return (setmetatable({
        _handlerListHead = false
    }, Signal))
end

function Signal.Connect(self, p5)
    local handlerListHead = t1.new(self, p5)

    if self._handlerListHead then
        handlerListHead._next = self._handlerListHead
    end

    self._handlerListHead = handlerListHead

    return handlerListHead
end

function Signal.DisconnectAll(self)
    self._handlerListHead = false
end

function Signal.Fire(self, ...)
    local _handlerListHead = self._handlerListHead

    while _handlerListHead do
        if _handlerListHead._connected then
            if not v1 then
                v1 = coroutine.create(runEventHandlerInFreeThread)
                coroutine.resume(v1)
            end

            local _fn = _handlerListHead._fn

            task.spawn(v1, _fn, ...)
        end

        _handlerListHead = _handlerListHead._next
    end
end

function Signal.Wait(self)
    local thread = coroutine.running()
    local connection

    connection = self:Connect(function(...)
        connection:Disconnect()
        task.spawn(thread, ...)
    end)

    return coroutine.yield()
end

function Signal.Once(self, callback)
    local connection

    connection = self:Connect(function(...)
        if connection._connected then
            connection:Disconnect()
        end

        callback(...)
    end)

    return connection
end

Signal.Destroy = Signal.DisconnectAll
setmetatable(Signal, {
    __index = function(_, key)
        error(("Attempt to get Signal::%s (not a valid member)"):format((tostring(key))), 2)
    end,
    __newindex = function(_, key, _)
        error(("Attempt to set Signal::%s (not a valid member)"):format((tostring(key))), 2)
    end
})

return Signal
