game:GetService("Players")
game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local connection

return {
    Name = "fps",
    Description = "test fps",
    Group = "DefaultAdmin",
    Args = {
        {
            Type = "integer",
            Name = "target fps",
            Description = "target fps"
        }
    },
    ClientRun = function(_, p2)
        local lastTime = os.clock()

        if connection then
            connection:Disconnect()
            connection = nil
        end

        if p2 <= 0 then
            return "Disabled"
        end

        connection = RunService.RenderStepped:Connect(function()
            while lastTime + 1 / p2 > os.clock() do
            end

            lastTime = os.clock()
        end)

        return "Enabled"
    end
}
