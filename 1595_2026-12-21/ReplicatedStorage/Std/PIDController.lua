local PIDController = {}

PIDController.__index = PIDController

function PIDController.new(target, p1: number, p2: number, p3: number)
    target = target or 0

    local self = setmetatable({}, PIDController)

    self.target = target
    self.kP = p1 or 1
    self.kI = p2 or 0
    self.kD = p3 or 0
    self._lastErr = target * 0
    self._integralErr = target * 0

    return self
end

function PIDController:Update(p5, p6: number)
    local lastErr = self.target - p5

    self._integralErr += lastErr * p6

    local v1 = (lastErr - self._lastErr) / p6

    self._lastErr = lastErr

    local v2 = self.kP * lastErr
    local v3 = self.kI * self._integralErr
    local v4 = self.kD * v1

    return v2 + v3 + v4
end

function PIDController:SetTarget(target)
    self.target = target
end

function PIDController:Reset()
    self._lastErr *= 0
    self._integralErr *= 0
end

return PIDController
