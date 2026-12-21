local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Paint = require(ReplicatedStorage.Game.Garage.Paint)

local function GetLight(instance)
    local Step = instance:FindFirstChild("Step")

    if Step then
        return (Step:FindFirstChild("Glow"))
    end

    return nil
end

return function(p1, vehicle)
    local Model = vehicle.Model
    local Type = vehicle.Type
    local Make = vehicle.Make
    local Step = Model:FindFirstChild("Step")
    local Glow = if Step then Step:FindFirstChild("Glow") else nil

    if Glow then
        if p1 then
            Glow.Color = Paint.GetColor(p1.Name)
            Glow.Enabled = true
        else
            Glow.Enabled = false
        end
    elseif p1 and Type == "Heli" and Make == "Bionic" and Model:FindFirstChild("Model") then
        local Color = Paint.GetColor(p1.Name)

        Model.Model.Vents.Color = Color
        Model.Model.Vents.Glow.Color = Color

        for _, child in Model.Model.Body:GetChildren() do
            if child:IsA("Beam") and child.Name == "Bend" then
                child.Color = ColorSequence.new(Color)
            end
        end
    end
end
