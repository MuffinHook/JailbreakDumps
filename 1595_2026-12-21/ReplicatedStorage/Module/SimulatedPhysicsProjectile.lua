local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RayCast = require(ReplicatedStorage.Module.RayCast)
local SimulatedPhysicsProjectile = {}

SimulatedPhysicsProjectile.__index = SimulatedPhysicsProjectile

function SimulatedPhysicsProjectile.new(origin)
    local self = setmetatable({}, SimulatedPhysicsProjectile)

    self.Origin = origin
    self.Target = nil
    self.Velocity = nil
    self._PrevUpdatePosition = self.Origin
    self._GetNow = os.clock
    self.Birthdate = self:_GetNow()
    self.Gravity = workspace.Gravity
    self.CollidableFunc = nil
    self._GravityVector = Vector3.new(0, -self.Gravity, 0)
    self.IgnoreList = {}

    return self
end

function SimulatedPhysicsProjectile.CalculateVelocityToHitTargetWithSpeed(origin, target, p1, gravity, p2)
    local v1 = target - origin
    local v2 = (v1.x * v1.x + v1.z * v1.z) ^ 0.5
    local y = v1.y
    local v3 = p1 * p1 * p1 * p1 - gravity * (gravity * v2 * v2 + 2 * y * p1 * p1)
    local n1 = 0.7853981633974483

    if v3 >= 0 then
        local v4 = v3 ^ 0.5
        local angle = math.atan((p1 * p1 + v4) / (gravity * v2))
        local angle2 = math.atan((p1 * p1 - v4) / (gravity * v2))

        n1 = if p2 then math.max(angle, angle2) else math.min(angle, angle2)
    end

    return Vector3.new(p1 * v1.x / v2 * math.cos(n1), p1 * math.sin(n1), p1 * v1.z / v2 * math.cos(n1)), v2 / (p1 * math.cos(n1))
end

function SimulatedPhysicsProjectile:HitTargetWithSpeed(target, p4, p5)
    self.Target = target
    self.Velocity, self.Duration = SimulatedPhysicsProjectile.CalculateVelocityToHitTargetWithSpeed(
        self.Origin,
        target,
        p4,
        self.Gravity,
        p5
    )

    return true
end

function SimulatedPhysicsProjectile:CalculateElapsedPosition(p7)
    assert(p7 ~= nil)

    return self.Origin + self.Velocity * p7 + 0.5 * self._GravityVector * p7 * p7
end

function SimulatedPhysicsProjectile:Step(p9, p10)
    assert(p9)

    local v5 = p9 - self.Birthdate

    assert(self.Velocity)

    local ElapsedPosition = self:CalculateElapsedPosition(v5)
    local v6 = ElapsedPosition - p10
    local hit, position = RayCast.RayIgnoreNonCollideWithIgnoreList(
        p10,
        v6.Unit,
        v6.Magnitude,
        self.IgnoreList,
        nil,
        nil,
        self.CollidableFunc
    )

    if hit then
        return position, true, hit
    end

    return ElapsedPosition, false
end

function SimulatedPhysicsProjectile:Update()
    local prevUpdatePosition, v7 = self:Step(self:_GetNow(), self._PrevUpdatePosition)

    self._PrevUpdatePosition = prevUpdatePosition

    return prevUpdatePosition, v7
end

function SimulatedPhysicsProjectile:CalculateNextInstantCollision(p13)
    local v8, v10 = self:Update()

    if v10 then
        return v8, 0
    end

    local FallenPartsDestroyHeight = workspace.FallenPartsDestroyHeight
    local Now = self:_GetNow()
    local v9 = Now

    repeat
        Now += p13

        local v11

        v8, v11 = self:Step(Now, v8)
    until v11 or v8.y <= FallenPartsDestroyHeight

    return v8, Now - v9
end

function SimulatedPhysicsProjectile:GetElapsed()
    return self:_GetNow() - self.Birthdate
end

return SimulatedPhysicsProjectile
