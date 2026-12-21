local RunService = game:GetService("RunService")
local Parent = script.Parent
local n1 = 0

RunService.Heartbeat:Connect(function(dt)
    n1 += dt

    local v1 = dt * 360

    Parent.CFrame *= CFrame.Angles(0, 0, -math.rad(v1))
end)
