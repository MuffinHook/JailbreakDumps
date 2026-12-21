local MinimapUtils = {}

function MinimapUtils.computeOffsetXY(p1, p2, p3, p4, p5, p6, p7, p8, p9)
    if not p2 then
        p2 = Vector2.new(512, 512)
    end

    local v1 = p9 * p2.Y / p7
    local v2 = p2.X * v1
    local v3 = p2.Y * v1
    local v4 = p1.X - p5
    local v5 = p1.Z - p6
    local v6 = p7 * v1 - v2 - (1 - v1) * p2.X
    local v7 = p8 * v1 - v3 - (1 - v1) * p2.Y
    local v8 = p7 * v1 * (0.5 + v4 / p3) - v2 * 0.5
    local v9 = p8 * v1 * (0.5 + v5 / p4) - v3 * 0.5
    local v10 = v8 - 0.5 * (1 - v1) * p2.X
    local v11 = v9 - 0.5 * (1 - v1) * p2.Y

    if v6 < v10 then
        v10 = v6
    end

    if v10 < 0 then
        v10 = 0
    end

    if v7 < v11 then
        v11 = v7
    end

    if v11 < 0 then
        v11 = 0
    end

    return v10 < 0 or v11 < 0 or v6 < v10 or v7 < v11, v10, v11, v1
end

function MinimapUtils.computeWorldXY(p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20)
    local _, v12, v13, v14 = MinimapUtils.computeOffsetXY(p12, p13, p14, p15, p16, p17, p18, p19, p20)

    return ((p10 + v12) / p18 / v14 - 0.5) * p14 + p16, ((p11 + v13) / p19 / v14 - 0.5) * p15 + p17
end

function MinimapUtils.worldToScale(p21, p22, p23, p24, p25, p26)
    return UDim2.fromScale(0.5 + (p21 - p23) / p25, 0.5 + (p22 - p24) / p26)
end

function MinimapUtils.relativeWorldToScale(p27, p28, p29, p30)
    return UDim2.fromScale(p27 / p29, p28 / p30)
end

return MinimapUtils
