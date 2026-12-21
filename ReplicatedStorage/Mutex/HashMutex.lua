local HashMutex = {}

HashMutex.__index = HashMutex

function HashMutex.new()
    local self = {}

    setmetatable(self, HashMutex)
    self._data = {}
    self._observe = {}

    return self
end

function HashMutex.AcquireFor(self, p3, duration)
    if self._data[p3] then
        return false
    end

    self._data[p3] = {
        thread = task.delay(duration, function()
            self._data[p3] = nil
            self:_fireKeyChangedCallbacks(p3)
        end)
    }
    self:_fireKeyChangedCallbacks(p3)

    return true
end

function HashMutex.ReleaseFor(self, key)
    local v1 = self._data[key]

    if v1 then
        task.cancel(v1.thread)
        self._data[key] = nil
        self:_fireKeyChangedCallbacks(key)
    end

    return v1 ~= nil
end

function HashMutex._fireKeyChangedCallbacks(self, p6)
    local v2 = self._data[p6] ~= nil

    if self._observe[p6] then
        for _, value in self._observe[p6] do
            value(v2)
        end
    end
end

function HashMutex.AddKeyChangedCallback(self, p8, p9)
    if not self._observe[p8] then
        self._observe[p8] = {}
    end

    table.insert(self._observe[p8], p9)

    return function()
        if not self._observe[p8] then
            return false
        end

        local index = table.find(self._observe[p8], p9)

        if not index then
            return false
        end

        table.remove(self._observe[p8], index)

        if #self._observe[p8] == 0 then
            self._observe[p8] = nil
        end

        return true
    end
end

function HashMutex.ObserveKey(self, p11, p12)
    local v3 = self._data[p11] ~= nil

    p12(v3)

    return self:AddKeyChangedCallback(p11, p12)
end

function HashMutex.Destroy(self)
    for key in self._data do
        self:ReleaseFor(key)
    end

    setmetatable(self, nil)
end

return HashMutex
