local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Paint = require(ReplicatedStorage.Game.Garage.Paint)
local PaintUtils = require(ReplicatedStorage.Game.Garage.PaintUtils)
local t1 = {}

return function(p1, vehicle)
    local Model = vehicle.Model
    local t2 = {}

    if vehicle.Make == "Sloop" then
        table.insert(t2, Model.Visual.SailFront)
        table.insert(t2, Model.Physics.SailBack.Sail)
    else
        for _, descendant in ipairs(Model:GetDescendants()) do
            if descendant.Name == "Interior" then
                table.insert(t2, descendant)
            end
        end
    end

    for _, value in ipairs(t2) do
        local DefaultVehiclePart = PaintUtils.GetDefaultVehiclePart(value)

        t1.DefaultMaterial = DefaultVehiclePart.Material
        t1.DefaultReflectance = DefaultVehiclePart.Reflectance

        if p1 then
            Paint.Part(value, p1.Name, t1)
        else
            value.Color = DefaultVehiclePart.Color
            value.Material = DefaultVehiclePart.Material
            value.Reflectance = DefaultVehiclePart.Reflectance
        end
    end
end
