return function(p1)
    local Model = p1.Model

    if not Model then
        return false
    end

    local Model2 = Model:FindFirstChild("Model")

    if not Model2 then
        return false
    end

    local Windows = Model:FindFirstChild("Windows", true)
    local v1 = Model2:FindFirstChild("Interior") or Model2:FindFirstChild("SecondInterior")

    if p1.Type == "Chassis" and not v1 then
        Windows = false
    end

    return Windows
end
