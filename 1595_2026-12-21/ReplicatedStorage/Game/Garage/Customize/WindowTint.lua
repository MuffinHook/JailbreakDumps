local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PaintUtils = require(ReplicatedStorage.Game.Garage.PaintUtils)

local function setTransparency(p1, transparency)
    if transparency == nil then
        transparency = PaintUtils.GetDefaultVehiclePart(p1).Transparency
    end

    p1.Transparency = transparency
end

return function(p2, p3)
    local Model = p3.Model
    local v1 = p2 and p2.Value

    if Model:FindFirstChild("Model") then
        for _, descendant in ipairs(Model:GetDescendants()) do
            if descendant.Name == "Windows" then
                local transparency = v1

                if transparency == nil then
                    transparency = PaintUtils.GetDefaultVehiclePart(descendant).Transparency
                end

                descendant.Transparency = transparency
            end
        end

        local Preset = Model:FindFirstChild("Preset")

        if Preset then
            local DoorLeft = Preset:FindFirstChild("DoorLeft")

            if DoorLeft then
                local Window = DoorLeft:FindFirstChild("Window")

                if Window then
                    local transparency = v1

                    if transparency == nil then
                        transparency = PaintUtils.GetDefaultVehiclePart(Window).Transparency
                    end

                    Window.Transparency = transparency
                end
            end

            local DoorRight = Preset:FindFirstChild("DoorRight")

            if DoorRight then
                local Window = DoorRight:FindFirstChild("Window")

                if Window then
                    local transparency = v1

                    if transparency == nil then
                        transparency = PaintUtils.GetDefaultVehiclePart(Window).Transparency
                    end

                    Window.Transparency = transparency
                end
            end
        end
    end
end
