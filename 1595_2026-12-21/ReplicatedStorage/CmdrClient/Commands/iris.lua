local Players = game:GetService("Players")
local v1 = false
local IrisClient

return {
    Name = "iris",
    Description = "Open iris debug menu",
    Group = "DefaultAdmin",
    Args = {},
    ClientRun = function(context)
        if v1 then
            IrisClient()

            return "Iris is already enabled"
        end

        v1 = true
        context:Reply("Requesting Iris from server")
        task.spawn(function()
            IrisClient = require(Players.LocalPlayer.PlayerGui:WaitForChild("IrisClient"))
            IrisClient()
            task.wait(0.2)
            context:Reply("Loaded Iris")
        end)
    end
}
