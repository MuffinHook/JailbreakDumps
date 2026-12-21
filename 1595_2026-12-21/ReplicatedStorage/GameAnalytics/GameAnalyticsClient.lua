local GameAnalyticsClient = {}
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ScriptContext = game:GetService("ScriptContext")

function GameAnalyticsClient.initClient()
    local Postie = require(script.Parent.GameAnalytics.Postie)

    ScriptContext.Error:Connect(function(p1, p2, instance)
        if not instance then
            return
        end

        local v1

        if pcall(function()
            v1 = instance:GetFullName()
        end) then
            ReplicatedStorage.GameAnalyticsError:FireServer(p1, p2, v1)
        end
    end)

    local function getPlatform()
        if GuiService:IsTenFootInterface() then
            return "Console"
        end

        if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
            return "Mobile"
        end

        return "Desktop"
    end

    Postie.setCallback("getPlatform", getPlatform)
end

return GameAnalyticsClient
