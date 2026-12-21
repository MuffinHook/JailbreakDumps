local RunService = game:GetService("RunService")
local Signal = require(script.Parent.Signal)
local NoYield = require(script.Parent.NoYield)
local t1 = {
    reportReducerError = function(_, _, p3)
        error(string.format("Received error: %s\n\n%s", p3.message, p3.thrownValue))
    end,
    reportUpdateError = function(_, _, _, p7)
        error(string.format("Received error: %s\n\n%s", p7.message, p7.thrownValue))
    end
}

local function tracebackReporter(p8)
    return debug.traceback((tostring(p8)))
end

local Store = {}

Store._flushEvent = RunService.Heartbeat
Store.__index = Store

function Store.new(reducer, state, list, p9)
    assert(typeof(reducer) == "function", "Bad argument #1 to Store.new, expected function.")
    assert(list == nil or typeof(list) == "table", "Bad argument #3 to Store.new, expected nil or table.")

    if list ~= nil then
        local v2

        for i = 1, #list do
            if typeof(list[i]) ~= "function" then
            end

            assert(v2, ("Expected the middleware ('%s') at index %d to be a function."):format(tostring(list[i]), i))
        end
    end

    local self = {}

    self._errorReporter = p9 or t1
    self._isDispatching = false
    self._reducer = reducer

    local t2 = {
        type = "@@INIT"
    }

    self._actionLog = { t2 }

    local v1, thrownValue = xpcall(function()
        self._state = reducer(state, t2)
    end, tracebackReporter)

    if not v1 then
        self._errorReporter.reportReducerError(state, t2, {
            message = "Caught error in reducer with init",
            thrownValue = thrownValue
        })
        self._state = state
    end

    self._lastState = self._state
    self._mutatedSinceFlush = false
    self._connections = {}
    self.changed = Signal.new(self)
    setmetatable(self, Store)

    local connection = self._flushEvent:Connect(function()
        self:flush()
    end)

    table.insert(self._connections, connection)

    if list then
        local dispatch = self.dispatch

        local function v3(...)
            return dispatch(self, ...)
        end

        for i = #list, 1, -1 do
            v3 = list[i](v3, self)
        end

        self.dispatch = function(_, ...)
            return v3(...)
        end
    end

    return self
end

function Store.getState(self)
    if self._isDispatching then
        error(("You may not call store:getState() while the reducer is executing. The reducer (%s) has already received the state as an argument. Pass it down from the top reducer instead of reading it from the store."):format((tostring(self._reducer))))
    end

    return self._state
end

function Store.dispatch(self, p13)
    if typeof(p13) ~= "table" then
        error(("Actions must be tables. Use custom middleware for %q actions."):format((typeof(p13))), 2)
    end

    if p13.type == nil then
        error(
            "Actions may not have an undefined 'type' property. " .. "Have you misspelled a constant? \n" .. tostring(p13),
            2
        )
    end

    if self._isDispatching then
        error("Reducers may not dispatch actions.")
    end

    local ok, result = pcall(function()
        self._isDispatching = true
        self._state = self._reducer(self._state, p13)
        self._mutatedSinceFlush = true
    end)

    self._isDispatching = false

    if not ok then
        self._errorReporter.reportReducerError(self._state, p13, {
            message = "Caught error in reducer",
            thrownValue = result
        })
    end

    if #self._actionLog == 3 then
        table.remove(self._actionLog, 1)
    end

    table.insert(self._actionLog, p13)
end

function Store.destruct(self)
    for _, connection in ipairs(self._connections) do
        connection:Disconnect()
    end

    self._connections = nil
end

function Store.flush(self)
    if not self._mutatedSinceFlush then
        return
    end

    self._mutatedSinceFlush = false

    local _state = self._state
    local v4, thrownValue = xpcall(function()
        NoYield(function()
            self.changed:fire(_state, self._lastState)
        end)
    end, tracebackReporter)

    if not v4 then
        self._errorReporter.reportUpdateError(self._lastState, _state, self._actionLog, {
            message = "Caught error flushing store updates",
            thrownValue = thrownValue
        })
    end

    self._lastState = _state
end

return Store
