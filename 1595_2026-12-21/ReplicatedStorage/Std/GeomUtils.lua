local GeomUtils = {}

function GeomUtils.doesLineIntersectLine(p1: number, p2: number, p3: number, p4: number, p5: number, p6: number, p7: number, p8: number)
    if p1 == p3 and p2 == p4 or p5 == p7 and p6 == p8 then
        return false
    end

    local v1 = (p8 - p6) * (p3 - p1) - (p7 - p5) * (p4 - p2)

    if v1 == 0 then
        return false
    end

    local v2 = ((p7 - p5) * (p2 - p6) - (p8 - p6) * (p1 - p5)) / v1
    local v3 = ((p3 - p1) * (p2 - p6) - (p4 - p2) * (p1 - p5)) / v1

    if v2 < 0 or v2 > 1 or v3 < 0 or v3 > 1 then
        return false
    end

    return true
end

function GeomUtils.fasterComputeAABB(instance)
    local n1 = (1/0)
    local n2 = (1/0)
    local n3 = (1/0)
    local n4 = (-1/0)
    local n5 = (-1/0)
    local n6 = (-1/0)

    for _, descendant in pairs(instance:GetDescendants()) do
        if descendant:IsA("BasePart") then
            local CFrame = descendant.CFrame
            local Size = descendant.Size
            local X = Size.X
            local Y = Size.Y
            local Z = Size.Z
            local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = CFrame:GetComponents()
            local v4 = 0.5 * (math.abs(r00) * X + math.abs(r01) * Y + math.abs(r02) * Z)
            local v5 = 0.5 * (math.abs(r10) * X + math.abs(r11) * Y + math.abs(r12) * Z)
            local v6 = 0.5 * (math.abs(r20) * X + math.abs(r21) * Y + math.abs(r22) * Z)

            if x - v4 < n1 then
                n1 = x - v4
            end

            if y - v5 < n2 then
                n2 = y - v5
            end

            if z - v6 < n3 then
                n3 = z - v6
            end

            if n4 < x + v4 then
                n4 = x + v4
            end

            if n5 < y + v5 then
                n5 = y + v5
            end

            if n6 < z + v6 then
                n6 = z + v6
            end
        end
    end

    return Vector3.new(n1, n2, n3), (Vector3.new(n4, n5, n6))
end

function GeomUtils.fasterComputeAABBPart(part)
    return GeomUtils.fasterComputeAABBCFSize(part.CFrame, part.Size)
end

function GeomUtils.fasterComputeAABBCFSize(cframe: CFrame, size: vector)
    local n7 = (1/0)
    local n8 = (1/0)
    local n9 = (1/0)
    local n10 = (-1/0)
    local n11 = (-1/0)
    local n12 = (-1/0)
    local X = size.X
    local Y = size.Y
    local Z = size.Z
    local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cframe:GetComponents()
    local v7 = (math.abs(r00) * X + math.abs(r01) * Y + math.abs(r02) * Z) * 0.5
    local v8 = (math.abs(r10) * X + math.abs(r11) * Y + math.abs(r12) * Z) * 0.5
    local v9 = (math.abs(r20) * X + math.abs(r21) * Y + math.abs(r22) * Z) * 0.5

    if x - v7 < n7 then
        n7 = x - v7
    end

    if y - v8 < n8 then
        n8 = y - v8
    end

    if z - v9 < n9 then
        n9 = z - v9
    end

    if n10 < x + v7 then
        n10 = x + v7
    end

    if n11 < y + v8 then
        n11 = y + v8
    end

    if n12 < z + v9 then
        n12 = z + v9
    end

    return Vector3.new(n7, n8, n9), (Vector3.new(n10, n11, n12))
end

function GeomUtils.calcRayIntersectSphere(p9: vector, p10: vector, p11: vector, p12: number)
    local direction: vector = (p10 - p9).Unit
    local v10 = p11 - p9
    local dot = v10:Dot(direction)

    if dot < 0 then
        return nil, nil
    end

    local v11 = math.sqrt(v10:Dot(v10) - dot ^ 2)

    if v11 < 0 then
        return nil, nil
    end

    local v12 = math.sqrt(p12 ^ 2 - v11 ^ 2)
    local v13 = dot - v12
    local v14 = dot + v12
    local distance = (p10 - p9).Magnitude

    if v14 <= distance then
        return p9 + direction * v13, p9 + direction * v14
    end

    if v13 <= distance then
        return p9 + direction * v13, nil
    end

    return nil, nil
end

function GeomUtils.intersectRayPlane(p13: vector, p14: vector, p15: vector, p16: vector)
    local dot = p16:Dot(p14)

    if math.abs(dot) < 1e-6 then
        return
    end

    local v15 = p16:Dot(p15 - p13) / dot

    if v15 < 0 then
        return
    end

    return p13 + p14 * v15
end

function GeomUtils.isPointInCylinder(cylinder: vector, p17: vector, p18: vector, p19: number, p20: number)
    local direction = p18.Unit
    local v16 = cylinder - p17
    local dot = v16:Dot(direction)

    if dot < 0 or p19 < dot or p20 < (v16 - direction * dot).Magnitude then
        return false
    end

    return true
end

function GeomUtils.randomPointInCircle()
    local v17 = math.sqrt((math.random()))
    local v18 = math.random() * 2 * 3.141592653589793

    return Vector2.new(v17 * math.cos(v18), v17 * math.sin(v18))
end

function GeomUtils.randomPointOnCircle()
    local v19 = math.random() * 2 * 3.141592653589793

    return Vector2.new(math.cos(v19), (math.sin(v19)))
end

function GeomUtils.randomPointInRing(p21: number)
    local v20 = math.sqrt(math.random() * (1 - p21 ^ 2) + p21 ^ 2)
    local v21 = math.random() * 2 * 3.141592653589793

    return Vector2.new(v20 * math.cos(v21), v20 * math.sin(v21))
end

function GeomUtils.randomPointOnSphere()
    local v22 = math.random() * 3.141592653589793 * 2
    local z = math.random() * 2 - 1
    local x = math.sqrt(1 - z ^ 2) * math.cos(v22)
    local y = math.sqrt(1 - z ^ 2) * math.sin(v22)

    return (Vector3.new(x, y, z))
end

function GeomUtils.randomPointInSphere()
    local v23 = math.random()
    local v24 = math.random()
    local v25 = v23 * 2 * 3.141592653589793
    local angle = math.acos(2 * v24 - 1)
    local v26 = math.random() ^ 0.3333333333333333
    local v27 = math.sin(v25)
    local v28 = math.cos(v25)
    local v29 = math.sin(angle)
    local v30 = math.cos(angle)
    local x = v26 * v29 * v28
    local y = v26 * v29 * v27
    local z = v26 * v30

    return (Vector3.new(x, y, z))
end

function GeomUtils.shortAngleDist(p22: number, p23: number)
    local v31 = math.sign(p23 - p22)
    local v32 = v31 * (math.abs(p23 - p22) % 6.283185307179586)

    return v31 * (math.abs(v32) * 2 % 6.283185307179586) - v32
end

function GeomUtils.waveTriangle(p24: number, p25: number?, p26: number?)
    p25 = p25 or 1
    assert(p25)
    p26 = p26 or 1
    assert(p26)

    return 4 * p25 / p26 * math.abs(p24 % p26 - p26 / 2) - p25
end

function GeomUtils.closestPointInPart(part, point: vector)
    local CFrame = part.CFrame
    local localPoint = CFrame:PointToObjectSpace(point)
    local v33 = part.Size.X * 0.5
    local v34 = part.Size.Y * 0.5
    local v35 = part.Size.Z * 0.5
    local x = math.clamp(localPoint.X, -v33, v33)
    local y = math.clamp(localPoint.Y, -v34, v34)
    local z = math.clamp(localPoint.Z, -v35, v35)

    return CFrame * Vector3.new(x, y, z)
end

function GeomUtils.closestPointOnPart(p27, p28: vector)
    return p27:GetClosestPointOnSurface(p28)
end

function GeomUtils.closestPointOnLine(p29: vector, p30: vector, p31: vector)
    local direction = p30.Unit
    local v36 = p31 - p29
    local v37 = p29 + direction * math.clamp(direction:Dot(v36), 0, p30.Magnitude)

    return v37, (p31 - v37).Magnitude
end

function GeomUtils.getSunflowerSeedArrangementGenerator(p32: number, p33: number, p34: number)
    local v38 = math.floor(p33 * math.sqrt(p32) + 0.5)
    local n13 = 0

    return function()
        if not (n13 < p32) then
            return nil, nil
        end

        n13 += 1

        local v39 = p34

        if n13 <= p32 - v38 then
            v39 = p34 * math.sqrt((1 - n13 * 2) / (v38 - p32 * 2 + 1))
        end

        return Vector3.new(math.cos(2.399963229728653 * n13), 0, (math.sin(2.399963229728653 * n13))) * v39, v39
    end
end

function GeomUtils.getTrajectoryInterceptTime(p35: vector, p36: number, p37: vector, p38: number, p39: vector)
    local X = p37.X
    local Y = p37.Y
    local Z = p37.Z
    local X2 = p39.X
    local Y2 = p39.Y
    local Z2 = p39.Z
    local X3 = p35.X
    local Y3 = p35.Y
    local Z3 = p35.Z
    local v40 = p36 * p36 - (X2 * X2 + Y2 * Y2 + Z2 * Z2) * p38 * p38
    local v41 = p38 * 4 * p38 * (X2 * (X3 - X) + Y2 * (Y3 - Y) + Z2 * (Z3 - Z)) ^ 2 - ((X2 * X2 + Y2 * Y2 + Z2 * Z2) * p38 * p38 - p36 * p36) * 4 * ((X3 - X) ^ 2 + (Y3 - Y) ^ 2 + (Z3 - Z) ^ 2)
    local v42 = math.sqrt(v41) * 0.5
    local v43 = X2 * X * p38 + Y2 * Y * p38 + Z2 * Z * p38 - X2 * X3 * p38 - Y2 * Y3 * p38 - Z2 * Z3 * p38
    local v44 = (v43 + v42) / v40
    local v45 = (v43 - v42) / v40

    if v44 ~= v44 or v44 <= 0 then
        v44 = nil
    end

    if v45 ~= v45 or v45 <= 0 then
        v45 = nil
    end

    if v44 and v45 then
        return (math.min(v44, v45))
    end

    return v44 or v45
end

function GeomUtils.offsetLookAtTarget(p40: number, p41: number, _, p43: number, p44: number, p45: number)
    if p45 == 0 then
        return 0, 0
    end

    local v46 = p43 * p43 + p45 * p45
    local v47 = (p45 < 0 and math.atan(p43 / p45) or 3.141592653589793 - math.atan(-p43 / p45)) + (p40 * p40 < v46
        and math.asin(p40 / v46 ^ 0.5) or math.asin(v46 ^ 0.5 / p40))
    local v48 = math.cos(v47)
    local v49 = math.sin(v47)
    local v50 = p43 * v48 - p45 * v49

    p45 = p45 * v48 + p43 * v49
    p43 = v50

    local v51 = p44 * p44 + p45 * p45

    return v47, (p45 < 0 and math.atan(-p44 / p45) or math.atan(p44 / p45)) - (p41 * p41 < v51
        and math.asin(p41 / v51 ^ 0.5) or math.asin(v51 ^ 0.5 / p41))
end

function GeomUtils.generate2DPointClockwiseComparisonFunction(p46: Vector2?)
    local optionalCenter = p46 or Vector2.zero

    assert(typeof(optionalCenter) == "Vector2", "optionalCenter must be a Vector2")

    return function(a: Vector2, b: Vector2)
        local v52 = a - optionalCenter
        local v53 = b - optionalCenter

        if v52.X >= 0 and v53.X < 0 then
            return true
        end

        if v52.X < 0 and v53.X >= 0 then
            return false
        end

        if math.abs(v52.X) <= 0.001 and math.abs(v53.X) <= 0.001 then
            if not (v52.Y >= 0 or v53.Y >= 0) then
                return b.Y > a.Y
            end

            return a.Y > b.Y
        end

        local cross = v52:Cross(v53)

        if cross < 0 then
            return true
        end

        if cross > 0 then
            return false
        end

        return v52.Magnitude > v53.Magnitude
    end
end

function GeomUtils.yieldNPointsOnSphere(p47: number)
    local v54 = 2 / p47
    local n14 = 1

    return function()
        n14 += 1

        if n14 <= p47 then
            local v55 = n14 * v54 - 1 + v54 / 2

            if v55 > 1 then
                v55 = 1
            end

            local v56 = math.sqrt(1 - v55 * v55)
            local v57 = n14 % p47 * 2.399963229728653

            return math.cos(v57) * v56, v55, math.sin(v57) * v56, n14
        end
    end
end

function GeomUtils.catmullRomSplinePoint(p48: vector, p49: vector, p50: vector, p51: vector, p52: number)
    local v58 = p52 * p52
    local v59 = v58 * p52
    local v60 = (-v59 + v58 * 2 - p52) * 0.5
    local v61 = (v59 * 3 - v58 * 5 + 2) * 0.5
    local v62 = (v59 * -3 + v58 * 4 + p52) * 0.5
    local v63 = (v59 - v58) * 0.5
    local x = v60 * p48.X + v61 * p49.X + v62 * p50.X + v63 * p51.X
    local y = v60 * p48.Y + v61 * p49.Y + v62 * p50.Y + v63 * p51.Y
    local z = v60 * p48.Z + v61 * p49.Z + v62 * p50.Z + v63 * p51.Z

    return (Vector3.new(x, y, z))
end

function GeomUtils.getNCatmullRomSplinePoints(p53: vector, p54: vector, p55: vector, p56: vector, count: number?)
    count = count or 100
    assert(count)

    local nCatmullRomSplinePoints = {}

    for i = 1, count do
        local v64 = (i - 1) / (count - 1)

        table.insert(nCatmullRomSplinePoints, (GeomUtils.catmullRomSplinePoint(p53, p54, p55, p56, v64)))
    end

    return nCatmullRomSplinePoints
end

function GeomUtils.yieldNCatmullRomSplinePoints(p57: vector, p58: vector, p59: vector, p60: vector, p61: number?)
    p61 = p61 or 100
    assert(p61)

    local n15 = 1

    return function()
        if n15 <= p61 then
            local v65 = (n15 - 1) / (p61 - 1)
            local v66 = GeomUtils.catmullRomSplinePoint(p57, p58, p59, p60, v65)

            n15 += 1

            return v66, n15
        end
    end
end

function GeomUtils.stepAlongPath(p62: table, p63: number, alpha: number, p64: number)
    while p64 > 0 do
        local v67: vector = p62[p63]:Lerp(p62[(p63 + 1 - 1) % #p62 + 1], alpha)
        local v68 = p63 + 1 <= #p62 and p63 + 1 or 1
        local distance = (v67 - p62[v68]).Magnitude

        if p64 < distance then
            alpha += p64 / distance * (1 - alpha)
            p64 = 0
        else
            p64 -= distance
            p63 = v68
            alpha = 0
        end
    end

    return p63, alpha
end

function GeomUtils.getDepthForWidth(p65: number, p66: number, camera)
    local ViewportSize = camera.ViewportSize
    local v69 = ViewportSize.X / ViewportSize.Y * math.tan(math.rad(camera.FieldOfView) / 2)

    return 0.5 * ViewportSize.X * p65 / (p66 * v69)
end

function GeomUtils.transformRange(p67: number, p68: number, p69: number, p70: number, p71: number)
    return p70 + (p67 - p68) * (p71 - p70) / (p69 - p68)
end

return GeomUtils
