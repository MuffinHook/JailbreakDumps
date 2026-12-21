local TurretUtils = {}

function TurretUtils.computeHorizontalAngle(instance, joint, point: vector)
    assert(point)
    assert(joint)
    assert(joint.Part1)

    local Base = instance:FindFirstChild("Base")

    assert(Base)

    local Arm = instance:FindFirstChild("Arm")

    assert(Arm)

    local localPoint = (joint.Part1.CFrame * joint.C0:Inverse()):PointToObjectSpace(point)
    local localPoint2 = Base.Root.CFrame:PointToObjectSpace(Arm.Tip.Position)
    local magnitude = math.sqrt(localPoint.x * localPoint.x + localPoint.z * localPoint.z)

    return math.atan2(-localPoint.z, localPoint.x) + (localPoint2.x < magnitude and math.asin(localPoint2.x / magnitude) or math.asin(magnitude / localPoint2.x))
end

function TurretUtils.computeVerticalAngle(instance, joint, point: vector)
    assert(point)
    assert((instance:FindFirstChild("Arm")))
    assert(joint.Part1)

    local localPoint = (joint.Part1.CFrame * joint.C0:Inverse()):PointToObjectSpace(point)

    return (math.atan2(localPoint.y, -localPoint.z))
end

function TurretUtils.updateModel(joint, joint2, p1: number, p2: number)
    joint.C1 = joint.C0:Inverse() * CFrame.Angles(0, p1 - 1.5707963267948966, 0) * joint.C0
    joint2.C1 = joint2.C0:Inverse() * CFrame.Angles(p2, 0, 0) * joint2.C0
end

return TurretUtils
