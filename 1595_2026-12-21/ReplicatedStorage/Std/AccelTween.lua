local AccelTween = {}

function AccelTween.new(p1: number?)
    return (setmetatable({
        _t0 = 0,
        _y0 = 0,
        _a0 = 0,
        _t1 = 0,
        _y1 = 0,
        _a1 = 0,
        _accel = p1 or 1
    }, AccelTween))
end

function AccelTween.__index(self, key)
    if AccelTween[key] then
        return AccelTween[key]
    end

    if key == "p" then
        return (self:_getstate(os.clock()))
    end

    if key == "v" then
        local _, v1 = self:_getstate(os.clock())

        return v1
    end

    if key == "a" then
        return self._accel
    end

    if key == "t" then
        return self._y1
    end

    if key == "rtime" then
        local now = os.clock()

        return now < self._t1 and self._t1 - now or 0
    end

    error(("Bad index %q"):format((tostring(key))))
end

function AccelTween.__newindex(self, key, value)
    if key == "p" then
        self:_setstate(value, nil, nil, nil)
    elseif key == "v" then
        self:_setstate(nil, value, nil, nil)
    elseif key == "a" then
        self:_setstate(nil, nil, value, nil)
    elseif key == "t" then
        self:_setstate(nil, nil, nil, value)
    elseif key == "pt" then
        self:_setstate(value, 0, nil, value)
    else
        error(("Bad index %q"):format((tostring(key))))
    end
end

function AccelTween._getstate(self, p5)
    if p5 < (self._t0 + self._t1) / 2 then
        local v2 = p5 - self._t0

        return self._y0 + v2 * v2 / 2 * self._a0, v2 * self._a0
    end

    if p5 < self._t1 then
        local v3 = p5 - self._t1

        return self._y1 + v3 * v3 / 2 * self._a1, v3 * self._a1
    end

    return self._y1, 0
end

function AccelTween._setstate(self, value, p7, p8, p9)
    local now = os.clock()
    local y0, v4 = self:_getstate(now)

    y0 = value or y0
    v4 = p7 or v4
    self._accel = p8 or self._accel

    local y1 = p9 or self._y1

    if self._accel * self._accel < 1e-8 then
        self._t0 = 0
        self._y0 = y0
        self._a0 = 0
        self._t1 = (1/0)
        self._y1 = y1
        self._a1 = 0
    else
        local v5 = y1 < y0
        local v6 = v4 < 0
        local v7 = y0 - v4 * v4 / (2 * self._accel) < y1
        local v8 = y0 + v4 * v4 / (2 * self._accel) < y1

        if v5 and v6 and v7 or not v5 and (v6 or v8) then
            self._a0 = self._accel
            self._t1 = now + ((2 * v4 * v4 + 4 * self._accel * (y1 - y0)) ^ 0.5 - v4) / self._accel
        else
            self._a0 = -self._accel
            self._t1 = now + ((2 * v4 * v4 - 4 * self._accel * (y1 - y0)) ^ 0.5 + v4) / self._accel
        end

        self._t0 = now - v4 / self._a0
        self._y0 = y0 - v4 * v4 / (2 * self._a0)
        self._y1 = y1
        self._a1 = -self._a0
    end
end

return AccelTween
