local RateLimiter = {}

RateLimiter.__index = RateLimiter
RateLimiter.__ClassName = "RateLimiter"

function RateLimiter.new(budgetPerWindow: number, budgetWindowDuration: number?)
    assert(budgetPerWindow ~= nil, "missing budgetPerWindow limit")
    budgetWindowDuration = budgetWindowDuration or 1

    local self = {}

    setmetatable(self, RateLimiter)
    self._lastUpdate = os.clock()
    self._budgetPerWindow = budgetPerWindow
    self._budgetWindowDuration = budgetWindowDuration
    self._data = {}

    return self
end

function RateLimiter.CanUseBudget(self: table, key, p2: number)
    assert(key ~= nil, "missing key")
    p2 = p2 or 1
    self:Update()

    return (if self._data[key] then self._data[key].amount else 0) + p2 <= self._budgetPerWindow
end

function RateLimiter.UseBudget(self: table, key, p4: number?, p5: boolean?)
    p4 = p4 or 1
    assert(p4)
    assert(key ~= nil, "missing key")

    if not p5 and not self:CanUseBudget(key, p4) then
        return false
    end

    local t1 = self._data[key]

    if not t1 then
        t1 = {
            amount = 0,
            lastUpdate = os.clock()
        }
        self._data[key] = t1
    end

    t1.amount += p4

    return true
end

RateLimiter.Increment = RateLimiter.UseBudget

function RateLimiter.Update(self)
    local now = os.clock()

    for key, value in self._data do
        if now - value.lastUpdate >= self._budgetWindowDuration then
            value.amount -= self._budgetPerWindow

            if value.amount <= 0 then
                self._data[key] = nil
            end

            value.lastUpdate = now
        end
    end
end

function RateLimiter.Destroy(self)
    local _data = self._data

    table.clear(_data)
    setmetatable(self, nil)
end

return RateLimiter
