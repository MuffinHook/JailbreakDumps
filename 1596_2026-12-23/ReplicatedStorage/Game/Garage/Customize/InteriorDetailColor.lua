local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Paint = require(ReplicatedStorage.Game.Garage.Paint)
local PaintUtils = require(ReplicatedStorage.Game.Garage.PaintUtils)
local t1 = {}

return function(p1, vehicle)
    local Model = vehicle.Model
    local t2 = {}

    for _, descendant in ipairs(Model:GetDescendants()) do
        if descendant.Name == "SecondInterior" then
            table.insert(t2, descendant)
        end
    end

    local Make = vehicle.Make

    if Make == "Chiron" or Make == "Wedge" or Make == "Maverick" or Make == "Venom" or Make == "Cobra" then
        table.insert(t2, Model.Model:FindFirstChild("SteeringWheel"))
    elseif Make == "Sloop" then
        table.insert(t2, Model.Visual.Flag)
    elseif Make == "Stardust" and p1 then
        local Color = Paint.GetColor(p1.Name)
        local Preset = Model:FindFirstChild("Preset")
        local instance = Preset and Preset:FindFirstChild("HUD")

        if Color and instance then
            local color = Color3.new(math.min(Color.R, 1), math.min(Color.G, 1), (math.min(Color.B, 1)))
            local _ = { "HUD1", "HUD2" }

            for _, name in {} do
                local child = instance:FindFirstChild(name)
                local v1 = child and child:FindFirstChild("Visual")

                if v1 and v1:IsA("Beam") then
                    v1.Color = ColorSequence.new(color)
                end
            end
        end
    end

    for _, value in ipairs(t2) do
        local DefaultVehiclePart = PaintUtils.GetDefaultVehiclePart(value)

        if DefaultVehiclePart then
            t1.DefaultMaterial = DefaultVehiclePart.Material
            t1.DefaultReflectance = DefaultVehiclePart.Reflectance
        else
            t1.DefaultMaterial = Enum.Material.SmoothPlastic
            t1.DefaultReflectance = 0
        end

        if p1 then
            Paint.Part(value, p1.Name, t1)
        end
    end
end
