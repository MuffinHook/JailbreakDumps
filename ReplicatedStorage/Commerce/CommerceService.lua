local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CircleAction = require(ReplicatedStorage.Module.UI).CircleAction
local Binder = require(ReplicatedStorage.Std.Binder)
local Maid = require(ReplicatedStorage.Std.Maid)
local CommerceService = {}

function CommerceService.init()
    Binder.new("CommerceNode", function(part)
        local maid = Maid.new()
        local t1 = {
            Name = "Buy",
            NoRay = true,
            Timed = false,
            Dist = 12,
            Part = part,
            Callback = function(_, p2)
                if p2 then
                    local AttemptBuyRemote = part:FindFirstChild("AttemptBuyRemote")

                    if AttemptBuyRemote then
                        AttemptBuyRemote:FireServer()
                    end
                end
            end
        }

        maid:GiveTask(CircleAction.Add(t1, part))

        return maid
    end):Start()
end

return CommerceService
