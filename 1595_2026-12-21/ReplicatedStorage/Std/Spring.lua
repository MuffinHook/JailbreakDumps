local exp = math.exp
local cos = math.cos
local sin = math.sin
local Spring = {}

Spring.__index = Spring

function Spring.new(p, v, damp, freq)
    assert(p)
    assert(v)
    assert(damp)
    assert(freq)

    local self = setmetatable({}, Spring)

    self.p = p
    self.v = v
    self.Target = self.p
    self.Freq = freq
    self.Damp = damp
    self.t = tick()

    return self
end

function Spring:Update()
    local elapsed = tick() - self.t
    local Freq = self.Freq
    local Damp = self.Damp
    local p = self.p
    local v = self.v
    local Target = self.Target
    local v1 = p - Target

    if Damp > 1 then
        local v8 = -Freq * Damp
        local v9 = Freq * (Damp * Damp - 1) ^ 0.5
        local v10 = v8 - v9
        local v11 = v8 + v9
        local v12 = exp(v10 * elapsed)
        local v13 = exp(v11 * elapsed)
        local v14 = (v - v1 * v11) / (-2 * v9)
        local v15 = v1 - v14

        return Target + v14 * v12 + v15 * v13, v14 * v10 * v12 + v15 * v11 * v13
    end

    if Damp == 1 then
        local v16 = exp(-Freq * elapsed)
        local v17 = v + Freq * v1
        local v18 = (v17 * elapsed + v1) * v16

        return Target + v18, v17 * v16 - v18 * Freq
    end

    local v2 = Freq * Damp
    local v3 = Freq * (1 - Damp * Damp) ^ 0.5
    local v4 = exp(-v2 * elapsed)
    local v5 = cos(v3 * elapsed)
    local v6 = sin(v3 * elapsed)
    local v7 = (v + v2 * v1) / v3

    return Target + v4 * (v1 * v5 + v7 * v6), -v4 * ((v1 * v2 - v7 * v3) * v5 + (v1 * v3 + v7 * v2) * v6)
end

function Spring:SetTarget(target)
    local p, v = self:Update()

    self.p = p
    self.v = v
    self.Target = target
    self.t = tick()

    return p, v
end

function Spring:Accelerate(p4)
    local p, v19 = self:Update()

    self.t = tick()

    local v = v19 + p4

    self.p = p
    self.v = v
end

function Spring:ForceTarget(p)
    local v = p * 0

    self.p = p
    self.v = v
    self.Target = self.p
    self.t = tick()
end

function Spring:SetConsts(damp, freq)
    local p, v = self:Update()

    self.p = p
    self.v = v
    self.Damp = damp
    self.Freq = freq
    self.t = tick()

    return p, v
end

return Spring
