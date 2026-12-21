local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Interval = require(ReplicatedStorage.Std.Interval)
local Tracer = require(ReplicatedStorage.Game.Tracer)
local GeomUtils = require(ReplicatedStorage.Std.GeomUtils)

local function computePosition(p1, p2)
    return CFrame.fromAxisAngle(p1.axis, p2 + p1.angle0) * p1.origin
end

local ShootingStars = {}

ShootingStars.list = {}

function ShootingStars.init()
    Interval.every(10):Connect(function()
        local v1 = GeomUtils.randomPointOnCircle()
        local v2 = Vector3.new(v1.x, 0, v1.y) * 5000
        local cross = v2:Cross(Vector3.new(0, 1, 0))
        local v3 = math.random() * 0.5 + 1

        for _ = 1, 4 do
            ShootingStars.create(v2 + GeomUtils.randomPointOnSphere() * 50, cross, v3 + math.random() * 0.2)
            task.wait()
        end
    end)
    RunService.Heartbeat:Connect(function()
        local now = os.clock()

        for i = #ShootingStars.list, 1, -1 do
            local v4 = ShootingStars.list[i]
            local elapsed = now - v4.bornAt
            local lastPosition = v4.lastPosition or CFrame.fromAxisAngle(v4.axis, 0 + v4.angle0) * v4.origin
            local v5 = CFrame.fromAxisAngle(v4.axis, elapsed + v4.angle0) * v4.origin

            v4.lastPosition = v5
            v4.tracer:Draw(lastPosition, v5)

            if v4.lifetime < elapsed then
                table.remove(ShootingStars.list, i)
                v4.tracer:Destroy()
            end
        end
    end)
end

function ShootingStars.create(origin, axis, lifetime)
    local tracer = Tracer.new()

    tracer:SetColor(Color3.new(1, 1, 1))
    tracer:SetThickness(1)
    table.insert(ShootingStars.list, {
        bornAt = os.clock(),
        tracer = tracer,
        origin = origin,
        axis = axis,
        lifetime = lifetime,
        angle0 = math.random() * 3.141592653589793
    })
end

return ShootingStars
