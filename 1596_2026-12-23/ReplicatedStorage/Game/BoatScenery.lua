local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BoatScenery = {}

function BoatScenery.Init()
    local BoatScenery = ReplicatedStorage.Resource.BoatScenery

    BoatScenery.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
    BoatScenery.Parent = workspace

    local t1 = {}

    for _, child in ipairs(BoatScenery:GetChildren()) do
        local speed = if child.Name:find("Ship") then -20 elseif child.Name:find("Sailboat") then 45 + math.random() * 20 else nil

        assert(speed)
        table.insert(t1, {
            Part = child,
            Speed = speed,
            Angle = math.random() * 3.141592653589793 * 2 * 0.1,
            Radius = 6489.6 + (math.random() * 2 - 1) * 50
        })
    end

    RunService.Heartbeat:Connect(function(dt)
        for _, value in ipairs(t1) do
            value.Angle += value.Speed * dt / value.Radius
            value.Part.CFrame = CFrame.Angles(0, value.Angle, 0) * CFrame.new(value.Radius, 0, 0) + Vector3.new(169, 0, -1550) + Vector3.new(0, value.Part.Size.Y * 0.5, 0)
        end
    end)
end

return BoatScenery
