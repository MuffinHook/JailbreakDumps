local RunService = game:GetService("RunService")
local n1 = 0.016666666666666666

RunService.Stepped:Connect(function(_, dt)
    n1 += (dt - n1) * 0.1
end)

local PhysicsLagService = {}

function PhysicsLagService.getEstimatedPhysicsStepsMult()
    return n1 / 0.016666666666666666
end

return PhysicsLagService
