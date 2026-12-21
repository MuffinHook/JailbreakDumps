return function(vehicle)
    local Model = vehicle.Model

    if not Model then
        return
    end

    return Model:FindFirstChild("Body", true) or vehicle.Make == "Sloop"
end
