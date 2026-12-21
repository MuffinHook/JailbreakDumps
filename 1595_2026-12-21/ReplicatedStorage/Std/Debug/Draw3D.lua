local Draw3D = {}

Draw3D._parent = nil

function Draw3D.setParent(parent)
    Draw3D._parent = parent
end

function Draw3D.point(p1: vector, p2: number, Part)
    p2 = p2 or 0.5
    Part = Part or Instance.new("Part")
    assert(Part)
    Part.Anchored = true
    Part.CanTouch = false
    Part.CanQuery = false
    Part.CanCollide = false
    Part.Size = Vector3.new(1, 1, 1) * p2 * 2
    Part.Shape = Enum.PartType.Ball
    Part.CFrame = CFrame.new(p1)
    Part.Parent = Draw3D._parent

    return Part
end

function Draw3D.line(p3: vector, p4: vector, Part)
    Part = Part or Instance.new("Part")
    assert(Part)

    local distance = (p4 - p3).Magnitude

    Part.Color = Color3.new(1, 0, 0)
    Part.Anchored = true
    Part.CanTouch = false
    Part.CanQuery = false
    Part.CanCollide = false
    Part.Size = Vector3.new(0.1, 0.1, distance)
    Part.CFrame = CFrame.new(p3, p4) * CFrame.new(0, 0, -distance * 0.5)
    Part.Parent = Draw3D._parent

    return Part
end

return Draw3D
