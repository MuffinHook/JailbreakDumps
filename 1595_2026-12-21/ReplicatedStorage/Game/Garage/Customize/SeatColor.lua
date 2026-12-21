local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PaintUtils = require(ReplicatedStorage.Game.Garage.PaintUtils)
local Paint = require(ReplicatedStorage.Game.Garage.Paint)

return function(p1, vehicle)
    local Model = vehicle.Model
    local Make = vehicle.Make

    if p1 then
        local t1 = {}

        table.insert(t1, Model.Model:FindFirstChild("Seats"))

        if Make == "Carbonara" then
            table.insert(t1, Model.Model.SteeringWheel)
        end

        for _, value in t1 do
            local DefaultVehiclePart = PaintUtils.GetDefaultVehiclePart(value)
            local t2 = {}

            if DefaultVehiclePart then
                t2.DefaultReflectance = DefaultVehiclePart.Reflectance
                t2.DefaultMaterial = DefaultVehiclePart.Material
            else
                t2.DefaultReflectance = 0.1
                t2.DefaultMaterial = Enum.Material.Plastic
            end

            Paint.Part(value, p1.Name, t2)
        end
    end
end
