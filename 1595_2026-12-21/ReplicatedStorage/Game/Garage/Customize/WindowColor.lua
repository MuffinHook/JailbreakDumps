local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Paint = require(ReplicatedStorage.Game.Garage.Paint)
local PaintUtils = require(ReplicatedStorage.Game.Garage.PaintUtils)

local function getPaintConfig(p1)
    local DefaultVehiclePart = PaintUtils.GetDefaultVehiclePart(p1)

    return {
        DefaultReflectance = DefaultVehiclePart.Reflectance,
        DefaultMaterial = DefaultVehiclePart.Material
    }
end

return function(p2, vehicle)
    local Model = vehicle.Model
    local Make = vehicle.Make

    if p2 then
        local Name = p2.Name
        local descendants = {}

        for _, descendant in ipairs(Model:GetDescendants()) do
            if descendant.Name == "Windows" then
                table.insert(descendants, descendant)
            end
        end

        for _, descendant in ipairs(descendants) do
            local DefaultVehiclePart = PaintUtils.GetDefaultVehiclePart(descendant)
            local t1 = {
                DefaultReflectance = DefaultVehiclePart.Reflectance,
                DefaultMaterial = DefaultVehiclePart.Material
            }

            if Make == "Concept" then
                t1.OverrideMaterial = Enum.Material.ForceField
            end

            Paint.Part(descendant, Name, t1)

            if Make == "Heli" or Make == "BlackHawk" or Make == "LittleBird" then
                local Color = descendant.Color

                descendant.Color = Color3.new(
                    math.clamp(Color.r * 1.4, 0, 1),
                    math.clamp(Color.g * 1.4, 0, 1),
                    (math.clamp(Color.b * 1.4, 0, 1))
                )
            end
        end

        local Preset = Model:FindFirstChild("Preset")

        if Preset then
            local DoorLeft = Preset:FindFirstChild("DoorLeft")

            if DoorLeft then
                local Window = DoorLeft:FindFirstChild("Window")

                if Window then
                    local Part = Paint.Part
                    local DefaultVehiclePart = PaintUtils.GetDefaultVehiclePart(Window)

                    Part(Window, Name, {
                        DefaultReflectance = DefaultVehiclePart.Reflectance,
                        DefaultMaterial = DefaultVehiclePart.Material
                    })
                end
            end

            local DoorRight = Preset:FindFirstChild("DoorRight")

            if DoorRight then
                local Window = DoorRight:FindFirstChild("Window")

                if Window then
                    local Part = Paint.Part
                    local DefaultVehiclePart = PaintUtils.GetDefaultVehiclePart(Window)

                    Part(Window, Name, {
                        DefaultReflectance = DefaultVehiclePart.Reflectance,
                        DefaultMaterial = DefaultVehiclePart.Material
                    })
                end
            end
        end
    end
end
