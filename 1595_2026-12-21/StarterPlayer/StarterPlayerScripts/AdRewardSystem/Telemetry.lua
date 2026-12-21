local Telemetry = {}
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local v1 = false
local AdRewardSystem, AdRewardEvents, LogEvent

task.spawn(function()
    AdRewardSystem = ReplicatedStorage:FindFirstChild("AdRewardSystem")

    if not AdRewardSystem then
        warn("Custom telemetry failed: No Service")

        return
    end

    AdRewardEvents = AdRewardSystem:FindFirstChild("AdRewardEvents")

    if not AdRewardEvents then
        warn("Custom telemetry failed: No Service")
    else
        LogEvent = AdRewardEvents:WaitForChild("LogEvent")
        v1 = true
        print("Roblox Ad Services Team: Custom Telemetry Connected")
    end
end)

function Telemetry.send(eventName: string, p1: number?, p2: table?)
    if v1 then
        LogEvent:FireServer({
            eventName = eventName,
            value = p1 or 0,
            fields = p2 or {}
        })
    end
end

return Telemetry
