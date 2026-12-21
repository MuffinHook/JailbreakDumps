local RunService = game:GetService("RunService")
local Signal = require(script.Parent.Signal)
local Interval = {}

Interval.__index = Interval

local v1

local function _getCallerName(str: string)
    local n1 = 0

    for match in str:gmatch("[^\n]+") do
        n1 += 1

        if n1 == 2 then
            local v2 = match:match("%.?([%w_]+):%d+")
            local v3 = match:match("function (%w+)")

            if v2 and v3 then
                return v2 .. "." .. v3
            end

            return v3 or v2 or "Unknown"
        end
    end

    return "Unknown"
end

local function _insert(p1)
    if v1 == nil then
        v1 = p1
    elseif v1.endTime < p1.endTime then
        local previous = v1
        local next = previous.next

        while next ~= nil and next.endTime < p1.endTime do
            previous = next
            next = previous.next
        end

        previous.next = p1
        p1.previous = previous

        if next ~= nil then
            p1.next = next
            next.previous = p1
        end
    else
        p1.next = v1
        v1.previous = p1
        v1 = p1
    end
end

RunService.Heartbeat:Connect(function()
    local now = os.clock()

    while v1 ~= nil and v1.endTime <= now do
        local v4 = v1

        v1 = v4.next

        if v1 then
            v1.previous = nil
        end

        local v5 = v4.endTime - v4.duration

        v4.endTime += v4.duration
        v4.next = nil
        _insert(v4)
        debug.profilebegin("Interval::" .. v4.name)
        v4.signal:Fire(now - v5)
        debug.profileend()
    end
end)

function Interval.every(duration)
    assert(type(duration) == "number", "Bad argument #1 to Interval.every, must be a number.")
    assert(duration == duration, "Bad argument #1 to Interval.every, must not be NaN.")
    assert(duration < (1/0), "Bad argument #1 to Interval.every, must not be infinity.")

    if not (duration >= 0.016666666666666666) then
        warn("Interval.every: duration is less than 1/60, changing to 1/60")
        duration = 0.016666666666666666
    end

    local self = {}

    setmetatable(self, Interval)
    self._signal = Signal.new()

    local node = {
        name = _getCallerName((debug.traceback())),
        signal = self._signal,
        endTime = os.clock() + duration,
        duration = duration
    }

    _insert(node)
    self._node = node

    return self
end

local function _remove(p2)
    local next = p2.next

    if v1 == p2 then
        if next ~= nil then
            next.previous = nil
        end

        v1 = next
    else
        local previous = p2.previous

        previous.next = next

        if next ~= nil then
            next.previous = previous
        end
    end
end

function Interval.Connect(self, callback)
    local v6 = "Interval::" .. self._node.name

    self._signal:Connect(function(...)
        debug.setmemorycategory(v6)
        callback(...)
        debug.resetmemorycategory()
    end)

    return self
end

function Interval.Destroy(self)
    local _node = self._node
    local next = _node.next

    if v1 == _node then
        if next ~= nil then
            next.previous = nil
        end

        v1 = next
    else
        local previous = _node.previous

        previous.next = next

        if next ~= nil then
            next.previous = previous
        end
    end

    self._signal:Destroy()
    self._signal = nil
end

Interval.Disconnect = Interval.Destroy

return Interval
