local ColorUtils = {}

function ColorUtils.clamp01(h, s, p1)
    return math.clamp(h, 0, 1), math.clamp(s, 0, 1), (math.clamp(p1, 0, 1))
end

function ColorUtils.saturateBy(color, p2)
    local h, s, v = color:ToHSV()

    s *= 1 + p2

    local v1, v2, v3 = ColorUtils.clamp01(h, s, v)

    return Color3.fromHSV(v1, v2, v3)
end

function ColorUtils.saturateTo(color, p3)
    local h, _, v = color:ToHSV()
    local v4, v5, v6 = ColorUtils.clamp01(h, p3, v)

    p3 = v5

    return Color3.fromHSV(v4, p3, v6)
end

function ColorUtils.brightenBy(color, p4)
    local h, s, v = color:ToHSV()

    v *= 1 + p4

    local v7, v8, v9 = ColorUtils.clamp01(h, s, v)

    return Color3.fromHSV(v7, v8, v9)
end

function ColorUtils.brightenTo(color, p5)
    local h, s, _ = color:ToHSV()
    local v10, v11, v12 = ColorUtils.clamp01(h, s, p5)

    p5 = v12

    return Color3.fromHSV(v10, v11, p5)
end

function ColorUtils.hueBy(color, p6)
    local h, s, v = color:ToHSV()
    local v13 = (h + p6) % 1
    local v14, v15, v16 = ColorUtils.clamp01(v13, s, v)

    return Color3.fromHSV(v14, v15, v16)
end

function ColorUtils.hueTo(color, p7)
    local _, s, v = color:ToHSV()
    local v17, v18, v19 = ColorUtils.clamp01(p7, s, v)

    p7 = v17

    return Color3.fromHSV(p7, v18, v19)
end

function ColorUtils.adjustBy(color, p8, p9, p10)
    local h, s, v = color:ToHSV()
    local v20 = (h + p8) % 1

    s *= 1 + p9
    v *= 1 + p10

    local v21, v22, v23 = ColorUtils.clamp01(v20, s, v)

    return Color3.fromHSV(v21, v22, v23)
end

return ColorUtils
