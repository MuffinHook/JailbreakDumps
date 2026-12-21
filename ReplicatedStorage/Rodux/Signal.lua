local function immutableAppend(listeners, ...)
    local t1 = {}
    local count = #listeners

    for i = 1, count do
        t1[i] = listeners[i]
    end

    for i = 1, select("#", ...) do
        t1[count + i] = select(i, ...)
    end

    return t1
end

local function immutableRemoveValue(listeners, value)
    local allListeners = {}

    for i = 1, #listeners do
        if listeners[i] ~= value then
            table.insert(allListeners, listeners[i])
        end
    end

    return allListeners
end

local Signal = {}

Signal.__index = Signal

function Signal.new(store)
    local self = {
        _listeners = {},
        _store = store
    }

    setmetatable(self, Signal)

    return self
end

function Signal.connect(self, callback)
    if typeof(callback) ~= "function" then
        error("Expected the listener to be a function.")
    end

    if self._store and self._store._isDispatching then
        error("You may not call store.changed:connect() while the reducer is executing. If you would like to be notified after the store has been updated, subscribe from a component and invoke store:getState() in the callback to access the latest state. ")
    end

    local value = {
        disconnected = false,
        disconnectTraceback = nil,
        callback = callback,
        connectTraceback = debug.traceback()
    }

    self._listeners = immutableAppend(self._listeners, value)

    return {
        disconnect = function()
            if value.disconnected then
                error(("Listener connected at: \n%s\nwas already disconnected at: \n%s\n"):format(
                    tostring(value.connectTraceback),
                    (tostring(value.disconnectTraceback))
                ))
            end

            if self._store and self._store._isDispatching then
                error("You may not unsubscribe from a store listener while the reducer is executing.")
            end

            value.disconnected = true
            value.disconnectTraceback = debug.traceback()
            self._listeners = immutableRemoveValue(self._listeners, value)
        end
    }
end

function Signal.fire(self, ...)
    for _, listener in ipairs(self._listeners) do
        if not listener.disconnected then
            listener.callback(...)
        end
    end
end

return Signal
