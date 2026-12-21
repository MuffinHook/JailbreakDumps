local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RobberyBonusConsts = require(script.Parent.RobberyBonusConsts)
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local RobberyBonusService = {}

function RobberyBonusService.init(p1)
    local em = p1.em

    waitForChild(ReplicatedStorage, RobberyBonusConsts.FIREWORK_FX_REMOTE_NAME):andThen(function(remote)
        remote.OnClientEvent:Connect(function()
            em.o31f829u(10)
        end)
    end)
end

return RobberyBonusService
