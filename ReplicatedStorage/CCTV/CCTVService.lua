local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Binder = require(ReplicatedStorage.Std.Binder)
local Maid = require(ReplicatedStorage.Std.Maid)
local Signal = require(ReplicatedStorage.Std.Signal)
local CircleAction = require(ReplicatedStorage.Module.UI).CircleAction
local CameraBinder = require(script.Parent.CameraBinder)
local CCTVService = {}

CCTVService.onRequestPrompt = Signal.new()

function CCTVService.init()
    CameraBinder:Start()
    Binder.new("CCTVPrompt", function(part)
        local maid = Maid.new()
        local t1 = {
            Name = "Open Security Cameras",
            Timed = false,
            Dist = 8,
            Part = part,
            Callback = function(_, p2)
                if p2 then
                    CCTVService.onRequestPrompt:Fire()
                end

                return true
            end
        }

        CircleAction.Add(t1, part)
        maid:GiveTask(function()
            CircleAction.Remove(part)
        end)

        return maid
    end):Start()
end

return CCTVService
