local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Resource.Settings)
local HyperChromeConsts = require(ReplicatedStorage.HyperChrome.HyperChromeConsts)
local HyperChromeUtils = require(ReplicatedStorage.HyperChrome.HyperChromeUtils)
local Paint = require(ReplicatedStorage.Game.Garage.Paint)
local PaintUtils = require(ReplicatedStorage.Game.Garage.PaintUtils)

return function(p1, vehicle)
    local Model = vehicle.Model
    local Make = vehicle.Make

    if Make == "MCL36FREE" then
        Make = "MCL36"
    end

    local v1 = p1 and p1.Name
    local t1 = {}

    for _, descendant in ipairs(Model:GetDescendants()) do
        if descendant.Name == "SecondBody" then
            table.insert(t1, descendant)
        end
    end

    if Make == "Tank" then
        table.insert(t1, Model:FindFirstChild("Top"):FindFirstChild("Turret"))
        table.insert(t1, Model:FindFirstChild("Top"):FindFirstChild("Hatch"))
        table.insert(t1, Model:FindFirstChild("Top"):FindFirstChild("Gun"):FindFirstChild("Barrel"))
    elseif Make == "TheRattler" then
        table.insert(t1, Model.Model:FindFirstChild("GoldTrim"))
        table.insert(t1, Model:FindFirstChild("Preset"):FindFirstChild("RattlerEngine"):FindFirstChild("EngineFlaps"))
        table.insert(t1, Model:FindFirstChild("Preset"):FindFirstChild("RattlerEngine"):FindFirstChild("EngineGold"))
    elseif Make == "MCL36" then
        table.insert(t1, Model.Model:FindFirstChild("FrontWing"))
        table.insert(t1, Model.Model:FindFirstChild("Wing"))
    elseif Make == "Stunt" then
        table.insert(t1, Model.Physics:FindFirstChild("Propeller"))
    elseif Make == "Sloop" then
        table.insert(t1, Model.Physics:FindFirstChild("SteeringWheel"):FindFirstChild("Stump"))
        table.insert(t1, Model.Physics:FindFirstChild("SteeringWheel"):FindFirstChild("Wheel"))
        table.insert(t1, Model.Visual:FindFirstChild("Floorboards"))
    end

    for _, value in ipairs(t1) do
        local DefaultVehiclePart = PaintUtils.GetDefaultVehiclePart(value)
        local t2 = {}

        t2.DefaultReflectance = DefaultVehiclePart.Reflectance
        t2.DefaultMaterial = DefaultVehiclePart.Material

        if v1 then
            Paint.Part(value, v1, t2)
        else
            value.Color = DefaultVehiclePart.Color
            value.Material = DefaultVehiclePart.Material
            value.Reflectance = DefaultVehiclePart.Reflectance
        end

        if not CollectionService:HasTag(value, "VehicleColorPart") then
            CollectionService:AddTag(value, "VehicleColorPart")
        end

        if HyperChromeUtils.isHyperChromeName(v1) then
            value:SetAttribute(HyperChromeConsts.HYPERCHROME_NAME_ATTRIBUTE_NAME, v1)
        else
            value:SetAttribute(HyperChromeConsts.HYPERCHROME_NAME_ATTRIBUTE_NAME, nil)
        end
    end
end
