local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Paint = require(ReplicatedStorage.Game.Garage.Paint)
local PaintUtils = require(ReplicatedStorage.Game.Garage.PaintUtils)
local t1 = {
    DefaultReflectance = 0,
    DisableMaterial = true
}

return function(p1, vehicle)
    local Make = vehicle.Make
    local Model = vehicle.Model
    local v1 = if p1 ~= nil then p1.Name else "White"
    local Color = Paint.GetColor(v1)
    local t2 = {}

    for _, descendant in ipairs(Model:GetDescendants()) do
        if descendant.Name == "Headlights" then
            table.insert(t2, descendant)
        end
    end

    if Make == "Tank" then
        table.insert(t2, Model:FindFirstChild("Top"):FindFirstChild("Screens"))
    end

    for _, value in ipairs(t2) do
        t1.DefaultReflectance = PaintUtils.GetDefaultVehiclePart(value).Reflectance
        Paint.Part(value, v1, t1)
    end

    local Model2 = Model:FindFirstChild("Model")

    if Model2 then
        local Body = Model2:FindFirstChild("Body")

        for _, child in ipairs(Body:GetChildren()) do
            if child.Name == "Headlight" then
                local Light = child:FindFirstChildWhichIsA("Light")

                if Light then
                    Light.Color = Color
                end
            end
        end

        if Make == "WYNDR" then
            Model2:FindFirstChild("Barrier").Color = Color
        end
    end
end
