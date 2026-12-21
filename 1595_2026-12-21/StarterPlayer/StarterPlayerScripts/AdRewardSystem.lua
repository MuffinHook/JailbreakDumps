local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local AdRewardsController = require(script:WaitForChild("AdRewardsController"))
local WatchAdButtonController = require(script:WaitForChild("WatchAdButtonController"))
local t1 = { "VIPLifetime", "VIPSubscription", "VIPSubscriptionRenewing" }

repeat
    task.wait()
until Players.LocalPlayer

repeat
    task.wait()
until Players.LocalPlayer.Character

local function isVIP()
    local LocalPlayer = Players.LocalPlayer

    task.wait(10)

    for _, attribute in pairs(t1) do
        if LocalPlayer:GetAttribute(attribute) then
            print("VIP User: No Ad Service")

            return true
        end
    end

    return false
end

if script:WaitForChild("ServiceActive").Value == true and RunUtils.isMainWorld() and not isVIP() then
    task.wait(20)
    AdRewardsController.Init(WatchAdButtonController)
end
