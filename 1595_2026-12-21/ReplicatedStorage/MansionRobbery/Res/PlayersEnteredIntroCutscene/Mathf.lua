local Mathf = {}

function Mathf.FrameDelta(p1, p2)
    return 1 - (1 - p1) ^ (p2 * 60)
end

function Mathf.SafeLerp(start, goal, alpha)
    if start == nil or alpha >= 1 then
        return goal
    end

    if goal == nil or alpha <= 0 then
        return start
    end

    if typeof(start) == "Color3" then
        local v1 = 1 - alpha

        return Color3.new(
            (start.R ^ 2 * v1 + goal.R ^ 2 * alpha) ^ 0.5,
            (start.G ^ 2 * v1 + goal.G ^ 2 * alpha) ^ 0.5,
            (start.B ^ 2 * v1 + goal.B ^ 2 * alpha) ^ 0.5
        )
    end

    return start * (1 - alpha) + goal * alpha
end

function Mathf.PercentBetween(value, min, max)
    if max - min == 0 then
        return 1
    end

    return math.clamp((value - min) / (max - min), 0, 1)
end

function Mathf.Round(p3, p4, p5)
    return math.floor(p3 / p4 + (p5 or 0.5)) * p4
end

function Mathf.RoundNumber(p6)
    return p6 >= 0 and math.floor(p6 + 0.5) or math.ceil(p6 - 0.5)
end

function Mathf.Lerp(start, goal, alpha)
    return start * (1 - alpha) + goal * alpha
end

function Mathf.SmoothLerp(start, goal, p7, p8)
    local alpha = 1 - math.pow(1 - p7, p8)

    if type(start) == "number" then
        return (1 - alpha) * start + goal * alpha
    end

    return start:Lerp(goal, alpha)
end

function Mathf.LerpTowards(p9, p10, p11)
    if p9 < p10 then
        return (math.clamp(p9 + p11, p9, p10))
    end

    return math.clamp(p9 - p11, p10, p9)
end

function Mathf.Wrap(value, min, max)
    return min + (value - min) % (max - min)
end

function Mathf.Cubic_Interpolate(p12, p13, p14, p15, p16)
    local v2 = p15 - p14 - (p12 - p13)
    local v3 = p12 - p13 - v2
    local v4 = p14 - p12

    return v2 * p16 ^ 3 + v3 * p16 ^ 2 + v4 * p16 + p13
end

function Mathf.SlerpVector(p17, p18, alpha)
    return CFrame.new(Vector3.new(0, 0, 0), p17):Lerp(CFrame.new(Vector3.new(0, 0, 0), p18), alpha).LookVector
end

function Mathf.RandomizeVector(random, p19, p20)
    return (CFrame.new(Vector3.new(), p19) * CFrame.Angles(0, 0, random:NextNumber(0, 6.283185307179586)) * CFrame.Angles(
        math.acos((random:NextNumber(math.cos(p20), 1))),
        0,
        0
    )).LookVector * p19.Magnitude
end

function Mathf.LerpColor3(color, color2, p21)
    local v5 = 1 - p21

    return Color3.new(
        (color.R ^ 2 * v5 + color2.R ^ 2 * p21) ^ 0.5,
        (color.G ^ 2 * v5 + color2.G ^ 2 * p21) ^ 0.5,
        (color.B ^ 2 * v5 + color2.B ^ 2 * p21) ^ 0.5
    )
end

function Mathf.InPart(part, point, p22)
    local localPoint = part.CFrame:PointToObjectSpace(point)
    local v6 = part.Size * (p22 or 1)

    if math.abs(localPoint.x) <= v6.x / 2 and math.abs(localPoint.y) <= v6.y / 2 and math.abs(localPoint.z) <= v6.z / 2 then
        return true
    end

    return false
end

function Mathf.IK(p23, p24, p25, p26)
    if (p23 - p24).magnitude >= p25 + p26 then
        return CFrame.new(p23, p24), 0, 0
    end

    if (p23 - p24).magnitude < math.max(p25, p26) - math.min(p25, p26) then
        return CFrame.new(p23, p24), 0, 3.141592653589793
    end

    local cframe = CFrame.new(p23, p24)
    local localPoint = cframe:pointToObjectSpace(p24)
    local v7 = (localPoint.z ^ 2 - p26 ^ 2 + p25 ^ 2) / (2 * localPoint.z)
    local v8 = math.sqrt(1 - (v7 / p25) ^ 2) * p25
    local v9 = -math.asin(v8 / (v7 ^ 2 + v8 ^ 2) ^ 0.5)

    return cframe, v9, (v7 < localPoint.z
        and -3.141592653589793 + math.asin(-v8 / ((localPoint.z - v7) ^ 2 + v8 ^ 2) ^ 0.5) or -math.asin(-v8 / ((localPoint.z - v7) ^ 2 + v8 ^ 2) ^ 0.5)) - v9
end

function Mathf.Vector3ToPixel(p27, camera, gui)
    local X = gui.AbsoluteSize.X
    local Y = gui.AbsoluteSize.Y
    local v10 = (camera.CoordinateFrame * CFrame.Angles(0, 0, -camera:GetRoll())):inverse() * p27
    local v11 = 1 / math.tan(math.rad(camera.FieldOfView) / 2)
    local v12 = X / 2 * (1 + v10.x / -v10.z * v11 * Y / X)
    local v13 = Y / 2 * (1 + v10.y / -v10.z * v11)

    if v10.z > 0 then
        v12 = 20000
        v13 = 20000
    end

    return v12, Y - v13 - 36
end

function Mathf.LerpAngle(start, goal, alpha)
    return ((if start - goal < 180 then start + (goal - start) * alpha else start + (360 + goal - start) * alpha) - 180) % 360 - 180
end

function Mathf.LerpTowardsAngle(p28, p29, p30)
    if math.abs(p29 - p28) > 180 then
        if p29 < p28 then
            p28 += 360
        else
            p29 += 360
        end
    end

    return Mathf.LerpTowards(p28, p29, p30)
end

function Mathf.LerpAngle2(start, goal, alpha)
    start += 180
    goal += 180
    difference = math.abs(goal - start)

    if difference > 180 then
        if start < goal then
            goal -= 360
        else
            start -= 360
        end
    end

    start -= 180
    goal -= 180

    return Mathf.Wrap(Mathf.Lerp(start, goal, alpha), -180, 180)
end

function Mathf.AngleDistance(p31, p32)
    p31 = math.deg(p31)
    p32 = math.deg(p32)
    difference = math.abs(p32 - p31)

    if difference > 180 then
        if p32 < p31 then
            p32 += 360
        else
            p31 += 360
        end
    end

    return (math.rad(p31 - p32))
end

function Mathf.InterpolateCFrame(start, goal, alpha)
    return alpha < 0.001 and start or alpha > 0.999 and goal or start:lerp(goal, alpha)
end

return Mathf
