local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Paint = require(ReplicatedStorage.Game.Garage.Paint)
local CollectionService = game:GetService("CollectionService")
local HyperChromeConsts = require(ReplicatedStorage.HyperChrome.HyperChromeConsts)
local HyperChromeUtils = require(ReplicatedStorage.HyperChrome.HyperChromeUtils)

return function(p1, p2, p3)
    local SpoilerPart = p2.Model:FindFirstChild("SpoilerPart")
    local name = if SpoilerPart then SpoilerPart:GetAttribute("SpoilerName") or p3.Spoiler or "Classic" else p3.Spoiler or "Classic"
    local t1 = {
        DefaultReflectance = 0,
        DefaultMaterial = Enum.Material.SmoothPlastic
    }

    if name then
        local child = ReplicatedStorage.Resource.Spoiler:FindFirstChild(name)

        t1.DefaultReflectance = child.Reflectance
        t1.DefaultMaterial = child.Material
    end

    if SpoilerPart then
        if p1 ~= nil then
            Paint.Part(SpoilerPart, p1.Name, t1)
        else
            Paint.Part(SpoilerPart, "White", t1)
        end

        if name == "Skyline" then
            SpoilerPart.Material = Enum.Material.Neon
        end

        if name == "GuitarRiff" or name == "Stacked Cyberwing" then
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
