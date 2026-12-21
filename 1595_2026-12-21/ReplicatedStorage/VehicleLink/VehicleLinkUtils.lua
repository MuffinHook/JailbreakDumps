local VehicleLinkUtils = {}

function VehicleLinkUtils.getPrimaryPart(model)
    return model:FindFirstChild("BoundingBox") or model.PrimaryPart
end

function VehicleLinkUtils.setMaxLinkLength(vehicleLink, maxLinkLength)
    vehicleLink:SetAttribute("MaxLinkLength", maxLinkLength)
end

function VehicleLinkUtils.getMaxLinkLength(vehicleLink)
    return vehicleLink:GetAttribute("MaxLinkLength")
end

function VehicleLinkUtils.setIsLinked(vehicleLink, isLinked)
    vehicleLink:SetAttribute("IsLinked", isLinked)
end

function VehicleLinkUtils.getIsLinked(vehicleLink)
    return vehicleLink:GetAttribute("IsLinked")
end

function VehicleLinkUtils.getIsLinkedChangedSignal(vehicleLink)
    return vehicleLink:GetAttributeChangedSignal("IsLinked")
end

function VehicleLinkUtils.setDisabled(vehicleLink, linkDisabled)
    vehicleLink:SetAttribute("LinkDisabled", linkDisabled)
end

function VehicleLinkUtils.getDisabled(vehicleLink)
    return vehicleLink:GetAttribute("LinkDisabled")
end

function VehicleLinkUtils.getDisabledChangedSignal(vehicleLink)
    return vehicleLink:GetAttributeChangedSignal("LinkDisabled")
end

return VehicleLinkUtils
