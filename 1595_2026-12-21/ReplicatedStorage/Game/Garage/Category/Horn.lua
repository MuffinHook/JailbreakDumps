return function(p1)
    return p1.Model:GetAttribute("VehicleHornId") ~= nil and not p1.Model:GetAttribute("VehicleHornCustom")
end
