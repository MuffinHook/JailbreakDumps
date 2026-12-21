return function(vehicle)
    local Model = vehicle.Model

    if not Model then
        return
    end

    return Model:FindFirstChild("SecondBody", true)
        or vehicle.Make == "Tank"
        or vehicle.Make == "TheRattler"
        or vehicle.Make == "MCL36"
        or vehicle.Make == "MCL36FREE"
        or vehicle.Make == "Sloop"
end
