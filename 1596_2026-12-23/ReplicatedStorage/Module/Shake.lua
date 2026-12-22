local RunService = game:GetService("RunService")
local Trove = require(script.Trove)
local random = Random.new()
local n1 = 0
local Shake = {}

Shake.__index = Shake

function Shake.new()
    local self = setmetatable({}, Shake)

    self.Amplitude = 1
    self.Frequency = 1
    self.FadeInTime = 1
    self.FadeOutTime = 1
    self.SustainTime = 0
    self.Sustain = false
    self.PositionInfluence = Vector3.new(1, 1, 1)
    self.RotationInfluence = Vector3.new(1, 1, 1)
    self.TimeFunction = if RunService:IsRunning() then time else os.clock
    self._timeOffset = random:NextNumber(-1000000000, 1000000000)
    self._startTime = 0
    self._trove = Trove.new()
    self._running = false

    return self
end

function Shake.InverseSquare(p1: vector, p2: number)
    if p2 < 1 then
        p2 = 1
    end

    return p1 * (1 / (p2 * p2))
end

function Shake.NextRenderName()
    n1 += 1

    return ("__shake_%.4i__"):format(n1)
end

function Shake:Start()
    self._startTime = self.TimeFunction()
    self._running = true
    self._trove:Add(function()
        self._running = false
    end)
end

function Shake:Stop()
    self._trove:Clean()
end

function Shake:IsShaking()
    return self._running
end

function Shake:StopSustain()
    local v1 = self.TimeFunction()

    self.Sustain = false
    self.SustainTime = v1 - self._startTime - self.FadeInTime
end

function Shake:Update()
    local v2 = false
    local now = self.TimeFunction()
    local elapsed = now - self._startTime
    local v3 = (now + self._timeOffset) / self.Frequency % 1000000
    local n2 = 1
    local v4 = if elapsed < self.FadeInTime then elapsed / self.FadeInTime else 1

    if not self.Sustain and self.FadeInTime + self.SustainTime < elapsed then
        if self.FadeOutTime == 0 then
            v2 = true
        else
            n2 = 1 - (elapsed - self.FadeInTime - self.SustainTime) / self.FadeOutTime

            if not self.Sustain and self.FadeInTime + self.SustainTime + self.FadeOutTime <= elapsed then
                v2 = true
            end
        end
    end

    local v5 = Vector3.new(math.noise(v3, 0) / 2, math.noise(0, v3) / 2, math.noise(v3, v3) / 2) * self.Amplitude * math.min(v4, n2)

    if v2 then
        self:Stop()
    end

    return self.PositionInfluence * v5, self.RotationInfluence * v5, v2
end

function Shake:OnSignal(p9, callback: (...any) -> ...any)
    return self._trove:Connect(p9, function()
        callback(self:Update())
    end)
end

function Shake:BindToRenderStep(name: string, priority: number, callback: (...any) -> ...any)
    self._trove:BindToRenderStep(name, priority, function()
        callback(self:Update())
    end)
end

function Shake:Clone()
    local shake = Shake.new()

    for _, v6 in {
        "Amplitude",
        "Frequency",
        "FadeInTime",
        "FadeOutTime",
        "SustainTime",
        "Sustain",
        "PositionInfluence",
        "RotationInfluence",
        "TimeFunction"
    } do
        shake[v6] = self[v6]
    end

    return shake
end

function Shake:Destroy()
    self:Stop()
end

return Shake
