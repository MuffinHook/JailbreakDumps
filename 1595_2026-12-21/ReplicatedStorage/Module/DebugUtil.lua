return {
    DrawPoint = function(p1, p2)
        p2 = p2 or 0.5

        local Part = Instance.new("Part")

        Part.Anchored = true
        Part.Size = Vector3.new(p2 * 2, p2 * 2, p2 * 2)
        Part.CFrame = CFrame.new(p1)
        Part.Parent = workspace

        return Part
    end,
    DrawLine = function(p3, p4)
        local distance = (p4 - p3).Magnitude
        local Part = Instance.new("Part")

        Part.Anchored = true
        Part.Size = Vector3.new(1, 1, distance)
        Part.CFrame = CFrame.new(p3, p4) * CFrame.new(0, 0, -distance * 0.5)
        Part.Parent = workspace

        return Part
    end
}
