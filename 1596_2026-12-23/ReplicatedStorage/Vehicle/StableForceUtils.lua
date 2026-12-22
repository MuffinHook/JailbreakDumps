local StableForceUtils = {}

function StableForceUtils.getExtraHoldTime(p1: number)
    return (math.clamp(p1 - 0.016666666666666666, 0, 0.25))
end

function StableForceUtils.solveSpringDamper(p2: number, p3: number, p4: number, p5: number, p6: number, p7: number, p8: number)
    local v1 = p4 + p3 * p8
    local v2 = v1 * p8

    return (p2 + v1 * p5 + v2 * p7) / (v2 / p6 + 1)
end

function StableForceUtils.getDamperScale(p9: number, p10: number, p11: number)
    return 1 / (p9 * p11 / p10 + 1)
end

return StableForceUtils
