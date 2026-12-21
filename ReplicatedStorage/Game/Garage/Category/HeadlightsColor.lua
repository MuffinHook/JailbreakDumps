return function(p1)
    local Model = p1.Model

    if not Model then
        return
    end

    local Model2 = Model:FindFirstChild("Model")

    if not Model2 then
        return
    end

    return Model2:FindFirstChild("Headlights")
end
