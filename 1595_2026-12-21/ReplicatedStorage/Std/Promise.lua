local t1 = {
    __mode = "k"
}

local function isCallable(p1)
    if type(p1) == "function" then
        return true
    end

    if type(p1) == "table" then
        local mt = getmetatable(p1)

        if mt and type((rawget(mt, "__call"))) == "function" then
            return true
        end
    end

    return false
end

local function makeEnum(p2, list)
    local t3 = {}

    for _, value in ipairs(list) do
        t3[value] = value
    end

    return (setmetatable(t3, {
        __index = function(_, key)
            error(string.format("%s is not in %s!", key, p2), 2)
        end,
        __newindex = function()
            error(string.format("Creating new members in %s is not allowed!", p2), 2)
        end
    }))
end

local t2 = {
    Kind = makeEnum("Promise.Error.Kind", { "ExecutionError", "AlreadyCancelled", "NotResolvedInTime", "TimedOut" })
}

t2.__index = t2

function t2.new(p4, parent)
    p4 = p4 or {}

    return (setmetatable({
        error = tostring(p4.error) or "[This error has no error text.]",
        trace = p4.trace,
        context = p4.context,
        kind = p4.kind,
        parent = parent,
        createdTick = os.clock(),
        createdTrace = debug.traceback()
    }, t2))
end

function t2.is(p5)
    if type(p5) == "table" then
        local mt = getmetatable(p5)

        if type(mt) == "table" then
            return rawget(p5, "error") ~= nil and type((rawget(mt, "extend"))) == "function"
        end
    end

    return false
end

function t2.isKind(self, kind)
    assert(kind ~= nil, "Argument #2 to Promise.Error.isKind must not be nil")

    return t2.is(self) and self.kind == kind
end

function t2.extend(self, p8)
    p8 = p8 or {}
    p8.kind = p8.kind or self.kind

    return t2.new(p8, self)
end

function t2.getErrorChain(self)
    local errorChain = { self }

    while errorChain[#errorChain].parent do
        table.insert(errorChain, errorChain[#errorChain].parent)
    end

    return errorChain
end

function t2.__tostring(self)
    local t4 = { string.format("-- Promise.Error(%s) --", self.kind or "?") }

    for _, value in ipairs(self:getErrorChain()) do
        local trace = value.trace or value.error

        table.insert(t4, table.concat({ trace, value.context }, "\n"))
    end

    return table.concat(t4, "\n")
end

local function pack(...)
    return select("#", ...), { ... }
end

local function packResult(p11, ...)
    return p11, select("#", ...), { ... }
end

local function makeErrorHandler(traceback)
    assert(traceback ~= nil, "traceback is nil")

    return function(p12)
        if type(p12) == "table" then
            return p12
        end

        return t2.new({
            error = p12,
            kind = t2.Kind.ExecutionError,
            trace = debug.traceback(tostring(p12), 2),
            context = "Promise created at:\n\n" .. traceback
        })
    end
end

local function runExecutor(traceback, p13, ...)
    assert(traceback ~= nil, "traceback is nil")

    return packResult(xpcall(p13, function(p12)
        if type(p12) == "table" then
            return p12
        end

        return t2.new({
            error = p12,
            kind = t2.Kind.ExecutionError,
            trace = debug.traceback(tostring(p12), 2),
            context = "Promise created at:\n\n" .. traceback
        })
    end, ...))
end

local function createAdvancer(traceback, p14, callback, p15)
    return function(...)
        local v2, v3, v4 = runExecutor(traceback, p14, ...)

        if v2 then
            callback(unpack(v4, 1, v3))
        else
            p15(v4[1])
        end
    end
end

local function isEmpty(p16)
    return next(p16) == nil
end

local Promise = {
    Error = t2,
    Status = makeEnum("Promise.Status", { "Started", "Resolved", "Rejected", "Cancelled" }),
    _getTime = os.clock,
    _timeEvent = game:GetService("RunService").Heartbeat,
    _unhandledRejectionCallbacks = {},
    prototype = {}
}

Promise.__index = Promise.prototype

function Promise._new(source, p17, parent)
    if parent ~= nil and not Promise.is(parent) then
        error("Argument #2 to Promise.new must be a promise or nil", 2)
    end

    local self = {
        _thread = nil,
        _values = nil,
        _valuesLength = -1,
        _unhandledRejection = true,
        _cancellationHook = nil,
        _source = source,
        _status = Promise.Status.Started,
        _queuedResolve = {},
        _queuedReject = {},
        _queuedFinally = {},
        _parent = parent,
        _consumers = setmetatable({}, t1)
    }

    if parent and parent._status == Promise.Status.Started then
        parent._consumers[self] = true
    end

    setmetatable(self, Promise)

    local function resolve(...)
        self:_resolve(...)
    end

    local function reject(...)
        self:_reject(...)
    end

    local function onCancel(cancellationHook)
        if cancellationHook then
            if self._status == Promise.Status.Cancelled then
                cancellationHook()
            else
                self._cancellationHook = cancellationHook
            end
        end

        return self._status == Promise.Status.Cancelled
    end

    self._thread = coroutine.create(function()
        local v5, _, v6 = runExecutor(self._source, p17, resolve, reject, onCancel)

        if not v5 then
            reject(v6[1])
        end
    end)
    task.spawn(self._thread)

    return self
end

function Promise.new(p18)
    return Promise._new(debug.traceback(nil, 2), p18)
end

function Promise.__tostring(self)
    return string.format("Promise(%s)", self._status)
end

function Promise.defer(p20)
    local traceback = debug.traceback(nil, 2)

    return (Promise._new(traceback, function(p21, p22, p23)
        local connection

        connection = Promise._timeEvent:Connect(function()
            connection:Disconnect()

            local v7, _, v8 = runExecutor(traceback, p20, p21, p22, p23)

            if not v7 then
                p22(v8[1])
            end
        end)
    end))
end

Promise.async = Promise.defer

function Promise.resolve(...)
    local v9, v10 = pack(...)

    return Promise._new(debug.traceback(nil, 2), function(callback)
        callback(unpack(v10, 1, v9))
    end)
end

function Promise.reject(...)
    local v11, v12 = pack(...)

    return Promise._new(debug.traceback(nil, 2), function(_, callback)
        callback(unpack(v12, 1, v11))
    end)
end

function Promise._try(self, callback, ...)
    local v13, v14 = pack(...)

    return Promise._new(self, function(callback2)
        callback2(callback(unpack(v14, 1, v13)))
    end)
end

function Promise.try(callback, ...)
    return Promise._try(debug.traceback(nil, 2), callback, ...)
end

function Promise._all(self, p27, p28)
    if type(p27) ~= "table" then
        error(string.format("Please pass a list of promises to %s", "Promise.all"), 3)
    end

    for key, value in pairs(p27) do
        if not Promise.is(value) then
            error(string.format("Non-promise value passed into %s at index %s", "Promise.all", (tostring(key))), 3)
        end
    end

    if #p27 == 0 or p28 == 0 then
        return Promise.resolve({})
    end

    return Promise._new(self, function(callback, p29, p30)
        local t5 = {}
        local t6 = {}
        local n1 = 0
        local n2 = 0
        local v15 = false

        local function cancel()
            for _, value in ipairs(t6) do
                value:cancel()
            end
        end

        local function resolveOne(p31, ...)
            if v15 then
                return
            end

            n1 += 1

            if p28 == nil then
                t5[p31] = ...
            else
                t5[n1] = ...
            end

            if (p28 or #p27) <= n1 then
                v15 = true
                callback(t5)

                for _, value in ipairs(t6) do
                    value:cancel()
                end
            end
        end

        p30(cancel)

        for i, value in ipairs(p27) do
            t6[i] = value:andThen(function(...)
                resolveOne(i, ...)
            end, function(...)
                n2 += 1

                if p28 == nil or #p27 - n2 < p28 then
                    for _, value in ipairs(t6) do
                        value:cancel()
                    end

                    v15 = true
                    p29(...)
                end
            end)
        end

        if v15 then
            for _, value2 in ipairs(t6) do
                value2:cancel()
            end
        end
    end)
end

function Promise.all(p32)
    return Promise._all(debug.traceback(nil, 2), p32)
end

function Promise.fold(self, p34, p35)
    assert(type(self) == "table", "Bad argument #1 to Promise.fold: must be a table")

    local v16 = type(p34)
    local v17

    if v16 == "function" then
        v17 = true
    elseif type(p34) == "table" then
        local mt = getmetatable(p34)

        v17 = if mt and type((rawget(mt, "__call"))) == "function" then true else false
    else
        v17 = false
    end

    assert(v17, "Bad argument #2 to Promise.fold: must be a function")

    local promise = Promise.resolve(p35)

    return Promise.each(self, function(p36, p37)
        promise = promise:andThen(function(p38)
            return p34(p38, p36, p37)
        end)
    end):andThen(function()
        return promise
    end)
end

function Promise.some(p39, p40)
    assert(type(p40) == "number", "Bad argument #2 to Promise.some: must be a number")

    return Promise._all(debug.traceback(nil, 2), p39, p40)
end

function Promise.any(p41)
    return Promise._all(debug.traceback(nil, 2), p41, 1):andThen(function(p42)
        return p42[1]
    end)
end

function Promise.allSettled(p43)
    if type(p43) ~= "table" then
        error(string.format("Please pass a list of promises to %s", "Promise.allSettled"), 2)
    end

    for key, value in pairs(p43) do
        if not Promise.is(value) then
            error(
                string.format("Non-promise value passed into %s at index %s", "Promise.allSettled", (tostring(key))),
                2
            )
        end
    end

    if #p43 == 0 then
        return Promise.resolve({})
    end

    return Promise._new(debug.traceback(nil, 2), function(callback, _, p45)
        local t7 = {}
        local t8 = {}
        local n3 = 0

        local function resolveOne(p46, ...)
            n3 += 1
            t7[p46] = ...

            if #p43 <= n3 then
                callback(t7)
            end
        end

        p45(function()
            for _, value in ipairs(t8) do
                value:cancel()
            end
        end)

        for i, value in ipairs(p43) do
            t8[i] = value:finally(function(...)
                resolveOne(i, ...)
            end)
        end
    end)
end

function Promise.race(p47)
    if type(p47) ~= "table" then
    end

    local v18

    assert(v18, string.format("Please pass a list of promises to %s", "Promise.race"))

    for key, value in pairs(p47) do
        assert(
            Promise.is(value),
            string.format("Non-promise value passed into %s at index %s", "Promise.race", (tostring(key)))
        )
    end

    return Promise._new(debug.traceback(nil, 2), function(callback, p48, p49)
        local t9 = {}
        local v19 = false

        local function cancel()
            for _, value in ipairs(t9) do
                value:cancel()
            end
        end

        local function finalize(callback)
            return function(...)
                for _, value in ipairs(t9) do
                    value:cancel()
                end

                v19 = true

                return callback(...)
            end
        end

        if not p49(function(...)
            for _, value in ipairs(t9) do
                value:cancel()
            end

            v19 = true

            return p48(...)
        end) then
            for i, value in ipairs(p47) do
                t9[i] = value:andThen(function(...)
                    for _, value in ipairs(t9) do
                        value:cancel()
                    end

                    v19 = true

                    return callback(...)
                end, function(...)
                    for _, value in ipairs(t9) do
                        value:cancel()
                    end

                    v19 = true

                    return p48(...)
                end)
            end

            if v19 then
                for _, value2 in ipairs(t9) do
                    value2:cancel()
                end
            end
        end
    end)
end

function Promise.each(p50, p51)
    if type(p50) ~= "table" then
    end

    assert(v20, string.format("Please pass a list of promises to %s", "Promise.each"))

    if type(p51) ~= "function" and type(p51) == "table" then
        local mt = getmetatable(p51)

        if mt and type((rawget(mt, "__call"))) == "function" then
        end
    end

    assert(v20, string.format("Please pass a handler function to %s!", "Promise.each"))

    return Promise._new(debug.traceback(nil, 2), function(callback, p52, p53)
        local t10 = {}
        local t11 = {}
        local v21 = false

        local function cancel()
            for _, value in ipairs(t11) do
                value:cancel()
            end
        end

        p53(function()
            v21 = true

            for _, value in ipairs(t11) do
                value:cancel()
            end
        end)

        local t12 = {}

        for i, value in ipairs(p50) do
            if Promise.is(value) then
                if value:getStatus() == Promise.Status.Cancelled then
                    for _, v23 in ipairs(t11) do
                        v23:cancel()
                    end

                    return p52(t2.new({
                        error = "Promise is cancelled",
                        kind = t2.Kind.AlreadyCancelled,
                        context = string.format(
                            "The Promise that was part of the array at index %d passed into Promise.each was already cancelled when Promise.each began.\n\nThat Promise was created at:\n\n%s",
                            i,
                            value._source
                        )
                    }))
                end

                if value:getStatus() == Promise.Status.Rejected then
                    for _, v24 in ipairs(t11) do
                        v24:cancel()
                    end

                    return p52(select(2, value:await()))
                end

                local v22 = value:andThen(function(...)
                    return ...
                end)

                table.insert(t11, v22)
                t12[i] = v22
            else
                t12[i] = value
            end
        end

        for i, value2 in ipairs(t12) do
            if Promise.is(value2) then
                local v26, v27 = value2:await()

                value2 = v27

                if not v26 then
                    for _, value2 in ipairs(t11) do
                        value2:cancel()
                    end

                    return p52(value2)
                end
            end

            if v21 then
                return
            end

            local promise = Promise.resolve(p51(value2, i))

            table.insert(t11, promise)

            local v25, v28 = promise:await()

            if not v25 then
                for _, value2 in ipairs(t11) do
                    value2:cancel()
                end

                return p52(v28)
            end

            t10[i] = v28
        end

        callback(t10)
    end)
end

function Promise.is(self)
    if type(self) ~= "table" then
        return false
    end

    local mt = getmetatable(self)

    if mt == Promise then
        return true
    end

    if mt == nil then
        local andThen = self.andThen

        if type(andThen) == "function" then
            return true
        end

        if type(andThen) == "table" then
            local mt = getmetatable(andThen)

            if mt and type((rawget(mt, "__call"))) == "function" then
                return true
            end
        end
    elseif type(mt) == "table" and type((rawget(mt, "__index"))) == "table" then
        local andThen = rawget(rawget(mt, "__index"), "andThen")
        local v29 = type(andThen)
        local v30

        if v29 == "function" then
            v30 = true
        elseif type(andThen) == "table" then
            local mt = getmetatable(andThen)

            v30 = if mt and type((rawget(mt, "__call"))) == "function" then true else false
        else
            v30 = false
        end

        if v30 then
            return true
        end
    end

    return false
end

function Promise.promisify(callback)
    return function(...)
        return Promise._try(debug.traceback(nil, 2), callback, ...)
    end
end

local v1, connection

function Promise.delay(p55)
    assert(type(p55) == "number", "Bad argument #1 to Promise.delay, must be a number.")

    if not (p55 >= 0.016666666666666666) or p55 == (1/0) then
        p55 = 0.016666666666666666
    end

    return Promise._new(debug.traceback(nil, 2), function(resolve, _, callback)
        local time = Promise._getTime()
        local endTime = time + p55
        local t13 = {
            resolve = resolve,
            startTime = time,
            endTime = endTime
        }

        if connection == nil then
            v1 = t13
            connection = Promise._timeEvent:Connect(function()
                local time = Promise._getTime()

                while v1 ~= nil and v1.endTime < time do
                    local v31 = v1

                    v1 = v31.next

                    if v1 == nil then
                        connection:Disconnect()
                        connection = nil
                    else
                        v1.previous = nil
                    end

                    v31.resolve(Promise._getTime() - v31.startTime)
                end
            end)
        elseif v1.endTime < endTime then
            local previous = v1
            local next = previous.next

            while next ~= nil and next.endTime < endTime do
                previous = next
                next = previous.next
            end

            previous.next = t13
            t13.previous = previous

            if next ~= nil then
                t13.next = next
                next.previous = t13
            end
        else
            t13.next = v1
            v1.previous = t13
            v1 = t13
        end

        callback(function()
            local next = t13.next

            if v1 == t13 then
                if next == nil then
                    connection:Disconnect()
                    connection = nil
                else
                    next.previous = nil
                end

                v1 = next
            else
                local previous = t13.previous

                previous.next = next

                if next ~= nil then
                    next.previous = previous
                end
            end
        end)
    end)
end

function Promise.prototype.timeout(p57, p58, p59)
    local traceback = debug.traceback(nil, 2)

    return Promise.race({
        Promise.delay(p58):andThen(function()
            return Promise.reject(p59 == nil and t2.new({
                error = "Timed out",
                kind = t2.Kind.TimedOut,
                context = string.format("Timeout of %d seconds exceeded.\n:timeout() called at:\n\n%s", p58, traceback)
            }) or p59)
        end),
        p57
    })
end

function Promise.prototype.getStatus(p60)
    return p60._status
end

function Promise.prototype._andThen(self, source, p62, p63)
    self._unhandledRejection = false

    if self._status ~= Promise.Status.Cancelled then
        return Promise._new(source, function(p64, p65, callback)
            local v32 = p64

            if p62 then
                local traceback = source
                local v34 = p62

                local function v35(...)
                    local v2, v3, v4 = runExecutor(traceback, v34, ...)

                    if v2 then
                        p64(unpack(v4, 1, v3))
                    else
                        p65(v4[1])
                    end
                end

                v32 = v35
            end

            local v33 = p65

            if p63 then
                local traceback = source
                local v36 = p63

                local function v37(...)
                    local v2, v3, v4 = runExecutor(traceback, v36, ...)

                    if v2 then
                        p64(unpack(v4, 1, v3))
                    else
                        p65(v4[1])
                    end
                end

                v33 = v37
            end

            if self._status == Promise.Status.Started then
                table.insert(self._queuedResolve, v32)
                table.insert(self._queuedReject, v33)
                callback(function()
                    if self._status == Promise.Status.Started then
                        table.remove(self._queuedResolve, table.find(self._queuedResolve, v32))
                        table.remove(self._queuedReject, table.find(self._queuedReject, v33))
                    end
                end)
            elseif self._status == Promise.Status.Resolved then
                v32(unpack(self._values, 1, self._valuesLength))
            elseif self._status == Promise.Status.Rejected then
                v33(unpack(self._values, 1, self._valuesLength))
            end
        end, self)
    end

    local promise = Promise.new(function()
    end)

    promise:cancel()

    return promise
end

function Promise.prototype.andThen(p66, p67, p68)
    if p67 == nil or type(p67) == "function" then
    elseif type(p67) == "table" then
        local mt = getmetatable(p67)

        if mt and type((rawget(mt, "__call"))) == "function" then
        end
    end

    assert(true, string.format("Please pass a handler function to %s!", "Promise:andThen"))

    if p68 == nil or type(p68) == "function" then
    elseif type(p68) == "table" then
        local mt = getmetatable(p68)

        if mt and type((rawget(mt, "__call"))) == "function" then
        end
    end

    assert(true, string.format("Please pass a handler function to %s!", "Promise:andThen"))

    return p66:_andThen(debug.traceback(nil, 2), p67, p68)
end

function Promise.prototype.catch(p69, p70)
    if p70 == nil or type(p70) == "function" then
    elseif type(p70) == "table" then
        local mt = getmetatable(p70)

        if mt and type((rawget(mt, "__call"))) == "function" then
        end
    end

    assert(true, string.format("Please pass a handler function to %s!", "Promise:catch"))

    return p69:_andThen(debug.traceback(nil, 2), nil, p70)
end

function Promise.prototype.tap(p71, p72)
    if type(p72) ~= "function" and type(p72) == "table" then
        local mt = getmetatable(p72)

        if mt and type((rawget(mt, "__call"))) == "function" then
        end
    end

    assert(v38, string.format("Please pass a handler function to %s!", "Promise:tap"))

    return p71:_andThen(debug.traceback(nil, 2), function(...)
        local promise = p72(...)

        if Promise.is(promise) then
            local v39, v40 = pack(...)

            return promise:andThen(function()
                return unpack(v40, 1, v39)
            end)
        end

        return ...
    end)
end

function Promise.prototype.andThenCall(p73, p74, ...)
    if type(p74) ~= "function" and type(p74) == "table" then
        local mt = getmetatable(p74)

        if mt and type((rawget(mt, "__call"))) == "function" then
        end
    end

    assert(v42, string.format("Please pass a handler function to %s!", "Promise:andThenCall"))

    local v41, v43 = pack(...)

    return p73:_andThen(debug.traceback(nil, 2), function()
        return p74(unpack(v43, 1, v41))
    end)
end

function Promise.prototype.andThenReturn(p75, ...)
    local v44, v45 = pack(...)

    return p75:_andThen(debug.traceback(nil, 2), function()
        return unpack(v45, 1, v44)
    end)
end

function Promise.prototype.cancel(self)
    if self._status ~= Promise.Status.Started then
        return
    end

    self._status = Promise.Status.Cancelled

    if self._cancellationHook then
        self._cancellationHook()
    end

    coroutine.close(self._thread)

    if self._parent then
        self._parent:_consumerCancelled(self)
    end

    for key in pairs(self._consumers) do
        key:cancel()
    end

    self:_finalize()
end

function Promise.prototype._consumerCancelled(p77, p78)
    if p77._status ~= Promise.Status.Started then
        return
    end

    p77._consumers[p78] = nil

    if next(p77._consumers) == nil then
        p77:cancel()
    end
end

function Promise.prototype._finally(self, source, p80)
    self._unhandledRejection = false

    return (Promise._new(source, function(p81, callback, p82)
        local v46

        p82(function()
            self:_consumerCancelled(self)

            if v46 then
                v46:cancel()
            end
        end)

        local v47 = p81

        if p80 then
            v47 = function(...)
                local v48 = p80(...)

                if Promise.is(v48) then
                    v46 = v48
                    v48:finally(function(p83)
                        if p83 ~= Promise.Status.Rejected then
                            p81(self)
                        end
                    end):catch(function(...)
                        callback(...)
                    end)
                else
                    p81(self)
                end
            end
        end

        if self._status == Promise.Status.Started then
            table.insert(self._queuedFinally, v47)
        else
            v47(self._status)
        end
    end))
end

function Promise.prototype.finally(self, p85)
    if p85 == nil or type(p85) == "function" then
    elseif type(p85) == "table" then
        local mt = getmetatable(p85)

        if mt and type((rawget(mt, "__call"))) == "function" then
        end
    end

    assert(true, string.format("Please pass a handler function to %s!", "Promise:finally"))

    return self:_finally(debug.traceback(nil, 2), p85)
end

function Promise.prototype.finallyCall(p86, p87, ...)
    if type(p87) ~= "function" and type(p87) == "table" then
        local mt = getmetatable(p87)

        if mt and type((rawget(mt, "__call"))) == "function" then
        end
    end

    assert(v50, string.format("Please pass a handler function to %s!", "Promise:finallyCall"))

    local v49, v51 = pack(...)

    return p86:_finally(debug.traceback(nil, 2), function()
        return p87(unpack(v51, 1, v49))
    end)
end

function Promise.prototype.finallyReturn(p88, ...)
    local v52, v53 = pack(...)

    return p88:_finally(debug.traceback(nil, 2), function()
        return unpack(v53, 1, v52)
    end)
end

function Promise.prototype.awaitStatus(self)
    self._unhandledRejection = false

    if self._status == Promise.Status.Started then
        local thread = coroutine.running()

        self:finally(function()
            task.spawn(thread)
        end):catch(function()
        end)
        coroutine.yield()
    end

    if self._status == Promise.Status.Resolved or self._status == Promise.Status.Rejected then
        return self._status, unpack(self._values, 1, self._valuesLength)
    end

    return self._status
end

local function awaitHelper(p90, ...)
    return p90 == Promise.Status.Resolved, ...
end

function Promise.prototype.await(p91)
    return awaitHelper(p91:awaitStatus())
end

local function expectHelper(p92, ...)
    if p92 ~= Promise.Status.Resolved then
        local v54 = if ... == nil then "Expected Promise rejected with no value." else ...

        error(v54, 3)
    end

    return ...
end

function Promise.prototype.expect(p93)
    return expectHelper(p93:awaitStatus())
end

Promise.prototype.awaitValue = Promise.prototype.expect

function Promise.prototype._unwrap(p94)
    if p94._status == Promise.Status.Started then
        error("Promise has not resolved or rejected.", 2)
    end

    return p94._status == Promise.Status.Resolved, unpack(p94._values, 1, p94._valuesLength)
end

function Promise.prototype._resolve(p95, ...)
    if p95._status ~= Promise.Status.Started then
        if Promise.is((...)) then
            local v55 = ...

            v55:_consumerCancelled(p95)
        end
    elseif Promise.is((...)) then
        if select("#", ...) > 1 then
            local v57 = string.format(
                "When returning a Promise from andThen, extra arguments are discarded! See:\n\n%s",
                p95._source
            )

            warn(v57)
        end

        local v56 = ...
        local parent = v56:andThen(function(...)
            p95:_resolve(...)
        end, function(...)
            local value = v56._values[1]

            if v56._error then
                value = t2.new({
                    context = "[No stack trace available as this Promise originated from an older version of the Promise library (< v2)]",
                    error = v56._error,
                    kind = t2.Kind.ExecutionError
                })
            end

            if t2.isKind(value, t2.Kind.ExecutionError) then
                return p95:_reject(value:extend({
                    error = "This Promise was chained to a Promise that errored.",
                    trace = "",
                    context = string.format(
                        "The Promise at:\n\n%s\n...Rejected because it was chained to the following Promise, which encountered an error:\n",
                        p95._source
                    )
                }))
            end

            p95:_reject(...)
        end)

        if parent._status == Promise.Status.Cancelled then
            p95:cancel()
        elseif parent._status == Promise.Status.Started then
            p95._parent = parent
            parent._consumers[p95] = true
        end
    else
        p95._status = Promise.Status.Resolved
        p95._valuesLength, p95._values = pack(...)

        for _, value in ipairs(p95._queuedResolve) do
            coroutine.wrap(value)(...)
        end

        p95:_finalize()
    end
end

function Promise.prototype._reject(p96, ...)
    if p96._status ~= Promise.Status.Started then
        return
    end

    p96._status = Promise.Status.Rejected
    p96._valuesLength, p96._values = pack(...)

    local _queuedReject = p96._queuedReject

    if next(_queuedReject) ~= nil then
        for _, value in ipairs(p96._queuedReject) do
            coroutine.wrap(value)(...)
        end
    else
        local str = tostring((...))

        coroutine.wrap(function()
            Promise._timeEvent:Wait()

            if not p96._unhandledRejection then
                return
            end

            local v58 = string.format("Unhandled Promise rejection:\n\n%s\n\n%s", str, p96._source)

            for _, unhandledRejectionCallback in ipairs(Promise._unhandledRejectionCallbacks) do
                task.spawn(unhandledRejectionCallback, p96, unpack(p96._values, 1, p96._valuesLength))
            end

            if not Promise.TEST then
                warn(v58)
            end
        end)()
    end

    p96:_finalize()
end

function Promise.prototype._finalize(self)
    for _, value in ipairs(self._queuedFinally) do
        coroutine.wrap(value)(self._status)
    end

    self._queuedFinally = nil
    self._queuedReject = nil
    self._queuedResolve = nil

    if not Promise.TEST then
        self._parent = nil
        self._consumers = nil
    end

    task.defer(coroutine.close, self._thread)
end

function Promise.prototype.now(p98, p99)
    local traceback = debug.traceback(nil, 2)

    if p98._status == Promise.Status.Resolved then
        return p98:_andThen(traceback, function(...)
            return ...
        end)
    end

    return Promise.reject(p99 == nil and t2.new({
        error = "This Promise was not resolved in time for :now()",
        kind = t2.Kind.NotResolvedInTime,
        context = ":now() was called at:\n\n" .. traceback
    }) or p99)
end

function Promise.retry(p100, p101, ...)
    local v59 = type(p100)
    local v60

    if v59 == "function" then
        v60 = true
    elseif type(p100) == "table" then
        local mt = getmetatable(p100)

        v60 = if mt and type((rawget(mt, "__call"))) == "function" then true else false
    else
        v60 = false
    end

    assert(v60, "Parameter #1 to Promise.retry must be a function")
    assert(type(p101) == "number", "Parameter #2 to Promise.retry must be a number")

    local args = { ... }
    local v61 = select("#", ...)

    return Promise.resolve(p100(...)):catch(function(...)
        if p101 > 0 then
            return Promise.retry(p100, p101 - 1, unpack(args, 1, v61))
        end

        return Promise.reject(...)
    end)
end

function Promise.retryWithDelay(p102, p103, duration, ...)
    local v62 = type(p102)
    local v63

    if v62 == "function" then
        v63 = true
    elseif type(p102) == "table" then
        local mt = getmetatable(p102)

        v63 = if mt and type((rawget(mt, "__call"))) == "function" then true else false
    else
        v63 = false
    end

    assert(v63, "Parameter #1 to Promise.retry must be a function")
    assert(type(p103) == "number", "Parameter #2 (times) to Promise.retry must be a number")
    assert(type(duration) == "number", "Parameter #3 (seconds) to Promise.retry must be a number")

    local args = { ... }
    local v64 = select("#", ...)

    return Promise.resolve(p102(...)):catch(function(...)
        if p103 > 0 then
            Promise.delay(duration):await()

            return Promise.retryWithDelay(p102, p103 - 1, duration, unpack(args, 1, v64))
        end

        return Promise.reject(...)
    end)
end

function Promise.fromEvent(p104, p105)
    p105 = p105 or function()
        return true
    end

    return Promise._new(debug.traceback(nil, 2), function(callback, _, p107)
        local connection
        local v65 = false

        local function disconnect()
            connection:Disconnect()
            connection = nil
        end

        connection = p104:Connect(function(...)
            local v66 = p105(...)

            if v66 == true then
                callback(...)

                if connection then
                    connection:Disconnect()
                    connection = nil
                else
                    v65 = true
                end
            elseif type(v66) ~= "boolean" then
                error("Promise.fromEvent predicate should always return a boolean")
            end
        end)

        if v65 and connection then
            return disconnect()
        end

        p107(disconnect)
    end)
end

function Promise.onUnhandledRejection(unhandledRejectionCallback)
    table.insert(Promise._unhandledRejectionCallbacks, unhandledRejectionCallback)

    return function()
        local index = table.find(Promise._unhandledRejectionCallbacks, unhandledRejectionCallback)

        if index then
            table.remove(Promise._unhandledRejectionCallbacks, index)
        end
    end
end

return Promise
