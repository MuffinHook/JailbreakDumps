local PhysicsUtils = {}

function PhysicsUtils.calculateVelocityForDesiredDistance(p1: number, p2: number, p3: number)
    assert(typeof(p1) == "number")
    assert(typeof(p2) == "number")
    assert(typeof(p3) == "number")

    if p2 / p3 < 0 then
        local v1 = p2 ^ 2 / (-p3 * 2) + p1

        return -p2 + math.sqrt(-p3 * 2 * v1)
    end

    return -p2 + math.sqrt(-p3 * 2 * p1)
end

function PhysicsUtils.calculateVelocityForDesiredHeight(p4: number, p5: number)
    return PhysicsUtils.calculateVelocityForDesiredDistance(p4, p5, -workspace.Gravity)
end

function PhysicsUtils.calculateTimeForDesiredHeight(desiredHeight: number)
    return (math.sqrt(desiredHeight * 2 / workspace.Gravity))
end

return PhysicsUtils
