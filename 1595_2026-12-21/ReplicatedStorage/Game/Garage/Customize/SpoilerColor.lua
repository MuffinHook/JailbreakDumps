local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Paint = require(ReplicatedStorage.Game.Garage.Paint)
local CollectionService = game:GetService("CollectionService")
local HyperChromeConsts = require(ReplicatedStorage.HyperChrome.HyperChromeConsts)
local HyperChromeUtils = require(ReplicatedStorage.HyperChrome.HyperChromeUtils)

return function(p1, p2, p3)
    local Model = p2.Model
    local Spoiler = p3.Spoiler or "Classic"
    local t1 = {
        DefaultReflectance = 0,
        DefaultMaterial = Enum.Material.SmoothPlastic
    }

    if Spoiler then
        local child = ReplicatedStorage.Resource.Spoiler:FindFirstChild(Spoiler)

        t1.DefaultReflectance = child.Reflectance
        t1.DefaultMaterial = child.Material
    end

    local SpoilerPart = Model:FindFirstChild("SpoilerPart")

    if SpoilerPart then
        if p1 ~= nil then
            Paint.Part(SpoilerPart, p1.Name, t1)
        else
            Paint.Part(SpoilerPart, "White", t1)
        end

        if Spoiler == "Skyline" then
            SpoilerPart.Material = Enum.Material.Neon
        end

        if Spoiler == "GuitarRiff" or Spoiler == "Stacked Cyberwing" then
            for _, child in ipairs(SpoilerPart:GetChildren()) do
                if child:IsA("Trail") then
                    child.Color = ColorSequence.new(SpoilerPart.Color)
                end
            end
        end

        if not CollectionService:HasTag(SpoilerPart, "VehicleColorPart") then
            CollectionService:AddTag(SpoilerPart, "VehicleColorPart")
        end

        if p1 and HyperChromeUtils.isHyperChromeName(p1.Name) then
            SpoilerPart:SetAttribute(HyperChromeConsts.HYPERCHROME_NAME_ATTRIBUTE_NAME, p1.Name)
        else
            SpoilerPart:SetAttribute(HyperChromeConsts.HYPERCHROME_NAME_ATTRIBUTE_NAME, nil)
        end
    end
end
