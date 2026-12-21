local Logging = require(script.Parent.Logging)
local _ = {
    Disabled = "Disabled",
    Suspended = "Suspended",
    Enabled = "Enabled"
}
local SingleEventManager = {}

SingleEventManager.__index = SingleEventManager

function SingleEventManager.new(instance)
    return (setmetatable({
        _status = "Disabled",
        _isResuming = false,
        _suspendedEventQueue = {},
        _connections = {},
        _listeners = {},
        _instance = instance
    }, SingleEventManager))
end

function SingleEventManager.connectEvent(self, p3, listener)
    self:_connect(p3, self._instance[p3], listener)
end

function SingleEventManager.connectPropertyChange(self, property, listener)
    local ok, result = pcall(function()
        return self._instance:GetPropertyChangedSignal(property)
    end)

    if not ok then
        error(("Cannot get changed signal on property %q: %s"):format(tostring(property), result), 0)
    end

    self:_connect("Change." .. property, result, listener)
end

function SingleEventManager._connect(self, p6, p7, listener)
    if listener == nil then
        if self._connections[p6] ~= nil then
            self._connections[p6]:Disconnect()
            self._connections[p6] = nil
        end

        self._listeners[p6] = nil
    else
        if self._connections[p6] == nil then
            self._connections[p6] = p7:Connect(function(...)
                if self._status == "Enabled" then
                    self._listeners[p6](self._instance, ...)
                elseif self._status == "Suspended" then
                    local v1 = select("#", ...)

                    table.insert(self._suspendedEventQueue, { p6, v1, ... })
                end
            end)
        end

        self._listeners[p6] = listener
    end
end

function SingleEventManager.suspend(self)
    self._status = "Suspended"
end

function SingleEventManager.resume(self)
    if self._isResuming then
        return
    end

    self._isResuming = true

    local n1 = 1

    while n1 <= #self._suspendedEventQueue do
        local v2 = self._suspendedEventQueue[n1]
        local listener = self._listeners[v2[1]]
        local v3 = v2[2]

        if listener ~= nil then
            local v4 = coroutine.create(listener)
            local v5, v6 = coroutine.resume(v4, self._instance, unpack(v2, 3, 2 + v3))

            if not v5 then
                Logging.warn("%s", v6)
            end
        end

        n1 += 1
    end

    self._isResuming = false
    self._status = "Enabled"
    self._suspendedEventQueue = {}
end

return SingleEventManager
