local Expectation = {}
local t1 = {
    to = true,
    be = true,
    been = true,
    have = true,
    was = true,
    at = true
}
local t2 = {
    never = true
}

local function assertLevel(p1, p2, p3)
    p2 = p2 or "Assertion failed!"
    p3 = p3 or 1

    if not p1 then
        error(p2, p3 + 1)
    end
end

local function bindSelf(p4, callback)
    return function(p5, ...)
        if p5 == p4 then
            return callback(p4, ...)
        end

        return callback(p4, p5, ...)
    end
end

local function formatMessage(p6, p7, p8)
    if p6 then
        return p7
    end

    return p8
end

function Expectation.new(value)
    local self = {
        successCondition = true,
        condition = false,
        value = value,
        matchers = {},
        _boundMatchers = {}
    }

    setmetatable(self, Expectation)

    local a = self.a

    function self.a(p5, ...)
        if p5 == self then
            return a(self, ...)
        end

        return a(self, p5, ...)
    end

    self.an = self.a

    local ok = self.ok

    function self.ok(p5, ...)
        if p5 == self then
            return ok(self, ...)
        end

        return ok(self, p5, ...)
    end

    local equal = self.equal

    function self.equal(p5, ...)
        if p5 == self then
            return equal(self, ...)
        end

        return equal(self, p5, ...)
    end

    local throw = self.throw

    function self.throw(p5, ...)
        if p5 == self then
            return throw(self, ...)
        end

        return throw(self, p5, ...)
    end

    local near = self.near

    function self.near(p5, ...)
        if p5 == self then
            return near(self, ...)
        end

        return near(self, p5, ...)
    end

    return self
end

function Expectation.checkMatcherNameCollisions(p9)
    if t1[p9] or t2[p9] or Expectation[p9] then
        return false
    end

    return true
end

function Expectation.extend(self, matchers)
    self.matchers = matchers or {}

    for key, matcher in pairs(self.matchers) do
        local _boundMatchers = self._boundMatchers

        local function v1(_, ...)
            local v2 = matcher(self.value, ...)
            local v3 = v2.pass == self.successCondition
            local message = v2.message or "Assertion failed!"
            local v4 = 3 or 1

            if not v3 then
                error(message, v4 + 1)
            end

            self:_resetModifiers()

            return self
        end

        _boundMatchers[key] = function(p5, ...)
            if p5 == self then
                return v1(self, ...)
            end

            return v1(self, p5, ...)
        end
    end

    return self
end

function Expectation.__index(self, key)
    if t1[key] then
        return self
    end

    if t2[key] then
        local v5 = Expectation.new(self.value):extend(self.matchers)

        v5.successCondition = not self.successCondition

        return v5
    end

    if self._boundMatchers[key] then
        return self._boundMatchers[key]
    end

    return Expectation[key]
end

function Expectation._resetModifiers(self)
    self.successCondition = true
end

function Expectation.a(self, p15)
    local v6 = type(self.value) == p15 == self.successCondition
    local successCondition = self.successCondition
    local v7 = ("Expected value of type %q, got value %q of type %s"):format(
        p15,
        tostring(self.value),
        (type(self.value))
    )
    local v8 = ("Expected value not of type %q, got value %q of type %s"):format(
        p15,
        tostring(self.value),
        (type(self.value))
    )
    local v9 = (if successCondition then v7 else v8) or "Assertion failed!"
    local v10 = 3 or 1

    if not v6 then
        error(v9, v10 + 1)
    end

    self:_resetModifiers()

    return self
end

Expectation.an = Expectation.a

function Expectation.ok(self)
    local v11 = self.value ~= nil == self.successCondition
    local successCondition = self.successCondition
    local v12 = ("Expected value %q to be non-nil"):format((tostring(self.value)))
    local v13 = ("Expected value %q to be nil"):format((tostring(self.value)))
    local v14 = (if successCondition then v12 else v13) or "Assertion failed!"
    local v15 = 3 or 1

    if not v11 then
        error(v14, v15 + 1)
    end

    self:_resetModifiers()

    return self
end

function Expectation.equal(self, value)
    local v16 = self.value == value == self.successCondition
    local successCondition = self.successCondition
    local v17 = ("Expected value %q (%s), got %q (%s) instead"):format(
        tostring(value),
        type(value),
        tostring(self.value),
        (type(self.value))
    )
    local v18 = ("Expected anything but value %q (%s)"):format(tostring(value), (type(value)))
    local v19 = (if successCondition then v17 else v18) or "Assertion failed!"
    local v20 = 3 or 1

    if not v16 then
        error(v19, v20 + 1)
    end

    self:_resetModifiers()

    return self
end

function Expectation.near(self, otherValue, limit)
    assert(type(self.value) == "number", "Expectation value must be a number to use 'near'")
    assert(type(otherValue) == "number", "otherValue must be a number")
    assert(type(limit) == "number" or limit == nil, "limit must be a number or nil")
    limit = limit or 1e-7

    local v21 = math.abs(self.value - otherValue) <= limit == self.successCondition
    local successCondition = self.successCondition
    local v22 = ("Expected value to be near %f (within %f) but got %f instead"):format(otherValue, limit, self.value)
    local v23 = ("Expected value to not be near %f (within %f) but got %f instead"):format(otherValue, limit, self.value)
    local v24 = (if successCondition then v22 else v23) or "Assertion failed!"
    local v25 = 3 or 1

    if not v21 then
        error(v24, v25 + 1)
    end

    self:_resetModifiers()

    return self
end

function Expectation.throw(self, p20)
    local value = self.value
    local ok, result = pcall(value)
    local v26 = ok ~= self.successCondition

    if p20 and not ok then
        if self.successCondition then
            v26 = if result:find(p20, 1, true) == nil then false else true
        else
            v26 = if result:find(p20, 1, true) ~= nil then false else true
        end
    end

    local v27

    if p20 then
        local successCondition = self.successCondition
        local v30 = ("Expected function to throw an error containing %q, but it %s"):format(
            p20,
            result and ("threw: %s"):format(result) or "did not throw."
        )
        local v31 = ("Expected function to never throw an error containing %q, but it threw: %s"):format(p20, (tostring(result)))

        v27 = if successCondition then v30 else v31
    else
        local successCondition = self.successCondition
        local v32 = ("Expected function to succeed, but it threw an error: %s"):format((tostring(result)))

        v27 = if successCondition then "Expected function to throw an error, but it did not throw." else v32
    end

    local v28 = v27 or "Assertion failed!"
    local v29 = 3 or 1

    if not v26 then
        error(v28, v29 + 1)
    end

    self:_resetModifiers()

    return self
end

return Expectation
