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
