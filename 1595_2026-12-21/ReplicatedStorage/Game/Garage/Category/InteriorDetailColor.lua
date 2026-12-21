return function(vehicle)
    local Model = vehicle.Model

    if not Model then
        return
    end

    return Model:FindFirstChild("SecondInterior", true) or vehicle.Make == "Sloop"
end
