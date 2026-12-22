return function(p1)
    local Model = p1.Model

    if not Model then
        return
    end

    return Model:FindFirstChild("Glow", true) ~= nil
end
