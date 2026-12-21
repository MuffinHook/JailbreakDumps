local ReplicatedStorage = game:GetService("ReplicatedStorage")
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local AirDropConsts = require(ReplicatedStorage.AirDrop.AirDropConsts)
local AirDropService = {}

function AirDropService.init(p1)
    local em = p1.em

    waitForChild(ReplicatedStorage, AirDropConsts.FIREWORK_FX_REMOTE_NAME):andThen(function(remote)
        remote.OnClientEvent:Connect(function()
            em.o31f829u(10)
        end)
    end)
end

return AirDropService
