return function(p1)
    local Model = p1.Model

    if not Model then
        return false
    end

    local Preset = Model:FindFirstChild("Preset")

    if not Preset then
        return false
    end

    return Preset:FindFirstChild("Drift") ~= nil
end
