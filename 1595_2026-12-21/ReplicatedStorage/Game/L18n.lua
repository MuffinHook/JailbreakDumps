local ReplicatedStorage = game:GetService("ReplicatedStorage")
local _ = game:GetService("Players").LocalPlayer
local Localization = require(ReplicatedStorage.Module.Localization)

return function(p1)
    local L18n = workspace:FindFirstChild("L18n")

    if L18n then
        for _, child in ipairs(L18n:GetChildren()) do
            local SurfaceGui = child:FindFirstChild("SurfaceGui")

            if SurfaceGui ~= nil then
                local TextLabel = SurfaceGui:FindFirstChild("TextLabel")

                if TextLabel ~= nil then
                    TextLabel.Text = Localization:FormatByKey(("world.%s"):format(child.Name))
                end
            end
        end
    end
end
