local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Paint = require(ReplicatedStorage.Game.Garage.Paint)
local HyperChromeConsts = require(ReplicatedStorage.HyperChrome.HyperChromeConsts)
local HyperChromeUtils = require(ReplicatedStorage.HyperChrome.HyperChromeUtils)

return function(p1, p2)
    local BodykitPart = p2.Model:FindFirstChild("BodykitPart")

    if not BodykitPart or p1 == nil then
        return
    end

    local t1 = {
        DefaultReflectance = 0,
        DefaultMaterial = Enum.Material.SmoothPlastic
    }

    Paint.Part(BodykitPart, p1.Name, t1)

    if not CollectionService:HasTag(BodykitPart, "VehicleColorPart") then
        CollectionService:AddTag(BodykitPart, "VehicleColorPart")
    end

    if HyperChromeUtils.isHyperChromeName(p1.Name) then
        BodykitPart:SetAttribute(HyperChromeConsts.HYPERCHROME_NAME_ATTRIBUTE_NAME, p1.Name)
    else
        BodykitPart:SetAttribute(HyperChromeConsts.HYPERCHROME_NAME_ATTRIBUTE_NAME, nil)
    end
end
