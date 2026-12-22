local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Paint = require(ReplicatedStorage.Game.Garage.Paint)
local HyperChromeConsts = require(ReplicatedStorage.HyperChrome.HyperChromeConsts)
local HyperChromeUtils = require(ReplicatedStorage.HyperChrome.HyperChromeUtils)

return function(p1, vehicle, p2)
    local Type = vehicle.Type
    local Make = vehicle.Make
    local Model = vehicle.Model
    local Name = if p1 then p1.Name else "Grey"
    local Rim = p2 and p2.Rim or "Blade"

    local function UpdateRim(instance)
        local name = instance:GetAttribute("RimName") or Rim
        local part = ReplicatedStorage.Resource.Rims:FindFirstChild(name)
            or ReplicatedStorage.Resource.Rims:FindFirstChild(Rim)
        local t1 = {
            DefaultReflectance = part.Reflectance,
            DefaultMaterial = part.Material
        }

        Paint.Part(instance, Name, t1)

        if name == "Storm" or name == "HatchVoids" or name == "INF1N1TY" or name == "Beating Heart" then
            for _, descendant in instance:GetDescendants() do
                if descendant:IsA("ParticleEmitter") then
                    descendant.Color = ColorSequence.new(instance.Color)
                end
            end
        end

        if (Make == "Katana" or Make == "JBX0031") and instance.Parent.Name:find("Back") then
            instance.Color = Color3.fromRGB(0, 0, 0)
        end

        if not CollectionService:HasTag(instance, "VehicleColorPart") then
            CollectionService:AddTag(instance, "VehicleColorPart")
        end

        if HyperChromeUtils.isHyperChromeName(Name) then
            instance:SetAttribute(HyperChromeConsts.HYPERCHROME_NAME_ATTRIBUTE_NAME, Name)
        else
            instance:SetAttribute(HyperChromeConsts.HYPERCHROME_NAME_ATTRIBUTE_NAME, nil)
        end
    end

    if Type == "Chassis" then
        for _, descendant in Model:GetDescendants() do
            if descendant:IsA("Model") and descendant.Name:sub(1, 5) == "Wheel" then
                local Rim2 = descendant:FindFirstChild("Rim")

                if Rim2 then
                    UpdateRim(Rim2)
                end
            end
        end

        local WheelExtra = Model.Model:FindFirstChild("WheelExtra")

        if WheelExtra then
            local Rim2 = WheelExtra:FindFirstChild("Rim")

            if Rim2 then
                UpdateRim(Rim2)
            end
        end
    elseif Type == "DuneBuggy" then
        local t2 = { "FrontLeft", "FrontRight", "BackLeft", "BackRight" }

        for _, name in next, t2 do
            local child = Model.WheelModels:FindFirstChild(name)

            for _, child in next, child:GetChildren() do
                if child.Name == "Rim" then
                    UpdateRim(child)
                end
            end
        end
    elseif Type == "Motorcycle" then
        local t3 = { "Back", "Front" }

        for _, name2 in next, t3 do
            local child = Model.WheelModels:FindFirstChild(name2)

            for _, child in next, child:GetChildren() do
                if child.Name == "RimLeft" or child.Name == "RimRight" then
                    UpdateRim(child)
                end
            end
        end
    elseif Make == "Tank" then
        for _, child in ipairs(Model:GetChildren()) do
            if child.Name == "WheelVisual" then
                UpdateRim(child)
            end
        end
    end
end
