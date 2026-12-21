return function(p1)
    return if p1.Type == "Chassis" then p1.Make ~= "Volt4x4" or p1.Type == "DuneBuggy" or p1.Type == "Motorcycle" else p1.Type == "DuneBuggy" or p1.Type == "Motorcycle"
end
