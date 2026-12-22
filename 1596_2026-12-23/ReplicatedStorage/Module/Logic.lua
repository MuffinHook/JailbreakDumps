local Logic = {}
local exp = math.exp
local cos = math.cos
local sin = math.sin

local function SpringUpdate(p1)
    local elapsed = tick() - p1.t
    local Freq = p1.Freq
    local Damp = p1.Damp
    local p = p1.p
    local v = p1.v
    local Target = p1.Target
    local v1 = p - Target

    if Damp > 1 then
        local v8 = -Freq * Damp
        local v9 = Freq * (Damp * Damp - 1) ^ 0.5
        local v10 = v8 - v9
        local v11 = v8 + v9
        local v12 = exp(v10 * elapsed)
        local v13 = exp(v11 * elapsed)
        local v14 = (v - v1 * v11) / (-2 * v9)
        local v15 = v1 - v14

        return Target + v14 * v12 + v15 * v13, v14 * v10 * v12 + v15 * v11 * v13
    end

    if Damp == 1 then
        local v16 = exp(-Freq * elapsed)
        local v17 = v + Freq * v1
        local v18 = (v17 * elapsed + v1) * v16

        return Target + v18, v17 * v16 - v18 * Freq
    end

    local v2 = Freq * Damp
    local v3 = Freq * (1 - Damp * Damp) ^ 0.5
    local v4 = exp(-v2 * elapsed)
    local v5 = cos(v3 * elapsed)
    local v6 = sin(v3 * elapsed)
    local v7 = (v + v2 * v1) / v3

    return Target + v4 * (v1 * v5 + v7 * v6), -v4 * ((v1 * v2 - v7 * v3) * v5 + (v1 * v3 + v7 * v2) * v6)
end

local function SpringSetTarget(p2, target)
    local p, v = SpringUpdate(p2)

    p2.p = p
    p2.v = v
    p2.Target = target
    p2.t = tick()

    return p, v
end

local function SpringAccelerate(p3, p4)
    local p, v19 = SpringUpdate(p3)

    p3.t = tick()

    local v = v19 + p4

    p3.p = p
    p3.v = v
end

function Logic.MakeSpring()
    return {
        p = nil,
        v = nil,
        Target = nil,
        Damp = nil,
        Freq = nil,
        t = tick(),
        Update = SpringUpdate,
        SetTarget = SpringSetTarget,
        Accelerate = SpringAccelerate
    }
end

Logic.SpringUpdate = SpringUpdate

local new = CFrame.new
local cframe = new()
local cos2 = math.cos
local sin2 = math.sin
local pointToObjectSpace = cframe.pointToObjectSpace

local function FromAxisAngle(axisAngle)
    local x = axisAngle.x
    local y = axisAngle.y
    local z = axisAngle.z
    local v20 = (x * x + y * y + z * z) ^ 0.5

    if v20 > 1e-5 then
        local v21 = sin2(v20 * 0.5) / v20

        return new(0, 0, 0, v21 * x, v21 * y, v21 * z, (cos2(v20 * 0.5)))
    end

    return cframe
end

local function SolveIK(p5, p6, p7, p8, p9)
    local localPoint = pointToObjectSpace(p7, p8)
    local x = localPoint.x
    local y = localPoint.y
    local z = localPoint.z
    local v22 = (x * x + y * y + z * z) ^ 0.5
    local v23 = x / v22
    local v24 = y / v22
    local v25 = z / v22
    local v26 = p5 + p6 < v22 and p5 + p6 or v22
    local v27 = (p6 * p6 - p5 * p5 - v26 * v26) / (2 * p5 * v26)
    local v28 = (1 - v27 * v27) ^ 0.5
    local v29 = (2 * (1 + v28 * v24 + v27 * v25)) ^ 0.5
    local v30 = v29 * 0.5
    local v31 = (v28 * v25 - v27 * v24) / v29
    local v32 = v27 * v23 / v29
    local v33 = -v28 * v23 / v29

    if p9 then
        local v37 = cos2(p9 / 2)
        local v38 = sin2(p9 / 2)
        local v39 = v37 * v30 - v38 * (v23 * v31 + v24 * v32 + v25 * v33)
        local v40 = v37 * v31 + v38 * (v23 * v30 - v25 * v32 + v24 * v33)
        local v41 = v37 * v32 + v38 * (v24 * v30 + v25 * v31 - v23 * v33)

        v33 = v37 * v33 + v38 * (v25 * v30 - v24 * v31 + v23 * v32)
        v30 = v39
        v31 = v40
        v32 = v41
    end

    local v34 = (v26 * v27 + p5) / (v26 * v26 + 2 * v26 * v27 * p5 + p5 * p5) ^ 0.5
    local v35 = ((1 - v34) * 0.5) ^ 0.5
    local v36 = ((1 + v34) * 0.5) ^ 0.5

    return p7 * new(
        -p5 * 2 * (v31 * v33 + v32 * v30),
        p5 * 2 * (v31 * v30 - v32 * v33),
        p5 * (2 * (v31 * v31 + v32 * v32) - 1),
        v35 * v31 + v36 * v30,
        v35 * v32 + v36 * v33,
        v35 * v33 - v36 * v32,
        v35 * v30 - v36 * v31
    ), p7 * new(0, 0, 0, v31, v32, v33, v30)
end

Logic.FromAxisAngle = FromAxisAngle
Logic.SolveIK = SolveIK

local Dot = Vector3.new().Dot
local min = math.min
local max = math.max
local components = CFrame.new().components
local abs = math.abs

local function SingleAABBRaw(p10, p11, p12, p13, p14)
    local x, y, z

    if p12 then
        x = p12.x
        y = p12.y
        z = p12.z
    else
        x = 1
        y = 0
        z = 0
    end

    local x2, y2, z2

    if p13 then
        x2 = p13.x
        y2 = p13.y
        z2 = p13.z
    else
        x2 = 0
        y2 = 1
        z2 = 0
    end

    local x3, y3, z3

    if p14 then
        x3 = p14.x
        y3 = p14.y
        z3 = p14.z
    else
        x3 = 0
        y3 = 0
        z3 = 1
    end

    local v42, v94, v95, v96, v97, v98, v99, v100, v101, v102, v103, v104 = components(p10)
    local v43 = 0.5 * p11.x
    local v44 = 0.5 * p11.y
    local v45 = 0.5 * p11.z
    local v46 = v42 - v96 * v43 - v97 * v44 - v98 * v45
    local v47 = v94 - v99 * v43 - v100 * v44 - v101 * v45
    local v48 = v95 - v102 * v43 - v103 * v44 - v104 * v45
    local v49 = v42 - v96 * v43 - v97 * v44 + v98 * v45
    local v50 = v94 - v99 * v43 - v100 * v44 + v101 * v45
    local v51 = v95 - v102 * v43 - v103 * v44 + v104 * v45
    local v52 = v42 - v96 * v43 + v97 * v44 - v98 * v45
    local v53 = v94 - v99 * v43 + v100 * v44 - v101 * v45
    local v54 = v95 - v102 * v43 + v103 * v44 - v104 * v45
    local v55 = v42 - v96 * v43 + v97 * v44 + v98 * v45
    local v56 = v94 - v99 * v43 + v100 * v44 + v101 * v45
    local v57 = v95 - v102 * v43 + v103 * v44 + v104 * v45
    local v58 = v42 + v96 * v43 - v97 * v44 - v98 * v45
    local v59 = v94 + v99 * v43 - v100 * v44 - v101 * v45
    local v60 = v95 + v102 * v43 - v103 * v44 - v104 * v45
    local v61 = v42 + v96 * v43 - v97 * v44 + v98 * v45
    local v62 = v94 + v99 * v43 - v100 * v44 + v101 * v45
    local v63 = v95 + v102 * v43 - v103 * v44 + v104 * v45
    local v64 = v42 + v96 * v43 + v97 * v44 - v98 * v45
    local v65 = v94 + v99 * v43 + v100 * v44 - v101 * v45
    local v66 = v95 + v102 * v43 + v103 * v44 - v104 * v45
    local v67 = v42 + v96 * v43 + v97 * v44 + v98 * v45
    local v68 = v94 + v99 * v43 + v100 * v44 + v101 * v45
    local v69 = v95 + v102 * v43 + v103 * v44 + v104 * v45
    local v70 = x * v46 + y * v47 + z * v48
    local v71 = x * v49 + y * v50 + z * v51
    local v72 = x * v52 + y * v53 + z * v54
    local v73 = x * v55 + y * v56 + z * v57
    local v74 = x * v58 + y * v59 + z * v60
    local v75 = x * v61 + y * v62 + z * v63
    local v76 = x * v64 + y * v65 + z * v66
    local v77 = x * v67 + y * v68 + z * v69
    local v78 = x2 * v46 + y2 * v47 + z2 * v48
    local v79 = x2 * v49 + y2 * v50 + z2 * v51
    local v80 = x2 * v52 + y2 * v53 + z2 * v54
    local v81 = x2 * v55 + y2 * v56 + z2 * v57
    local v82 = x2 * v58 + y2 * v59 + z2 * v60
    local v83 = x2 * v61 + y2 * v62 + z2 * v63
    local v84 = x2 * v64 + y2 * v65 + z2 * v66
    local v85 = x2 * v67 + y2 * v68 + z2 * v69
    local v86 = x3 * v46 + y3 * v47 + z3 * v48
    local v87 = x3 * v49 + y3 * v50 + z3 * v51
    local v88 = x3 * v52 + y3 * v53 + z3 * v54
    local v89 = x3 * v55 + y3 * v56 + z3 * v57
    local v90 = x3 * v58 + y3 * v59 + z3 * v60
    local v91 = x3 * v61 + y3 * v62 + z3 * v63
    local v92 = x3 * v64 + y3 * v65 + z3 * v66
    local v93 = x3 * v67 + y3 * v68 + z3 * v69

    return min(v70, v71, v72, v73, v74, v75, v76, v77), max(v70, v71, v72, v73, v74, v75, v76, v77), min(v78, v79, v80, v81, v82, v83, v84, v85), max(v78, v79, v80, v81, v82, v83, v84, v85), min(v86, v87, v88, v89, v90, v91, v92, v93), (max(v86, v87, v88, v89, v90, v91, v92, v93))
end

local function SingleAABB(p15, p16)
    local v105, v106, v107, v108, v109, v110 = SingleAABBRaw(
        p15,
        p16,
        Vector3.new(1, 0, 0),
        Vector3.new(0, 1, 0),
        Vector3.new(0, 0, 1)
    )

    return CFrame.new(0.5 * (v105 + v106), 0.5 * (v107 + v108), 0.5 * (v109 + v110), 1, 0, 0, 0, 1, 0, 0, 0, 1), (Vector3.new(v106 - v105, v108 - v107, v110 - v109))
end

local function MultiAABBRaw(p17, p18, p19, p20)
    local v111, v112, v113, v114, v115, v116

    for _, value in next, p17 do
        local CFrame = value.CFrame
        local Size = value.Size
        local v117, v118, v119, v120, v121, v122 = SingleAABBRaw(CFrame, Size, p18, p19, p20)

        if not v111 or v117 < v111 then
            v111 = v117
        end

        if not v112 or v112 < v118 then
            v112 = v118
        end

        if not v113 or v119 < v113 then
            v113 = v119
        end

        if not v114 or v114 < v120 then
            v114 = v120
        end

        if not v115 or v121 < v115 then
            v115 = v121
        end

        if not v116 or v116 < v122 then
            v116 = v122
        end
    end

    return v111, v112, v113, v114, v115, v116
end

local function MultiAABB(p21)
    local v123, v124, v125, v126, v127, v128 = MultiAABBRaw(
        p21,
        Vector3.new(1, 0, 0),
        Vector3.new(0, 1, 0),
        Vector3.new(0, 0, 1)
    )

    return CFrame.new(0.5 * (v123 + v124), 0.5 * (v125 + v126), 0.5 * (v127 + v128), 1, 0, 0, 0, 1, 0, 0, 0, 1), (Vector3.new(v124 - v123, v126 - v125, v128 - v127))
end

local function IntersectAABB(p22, p23, p24, p25, p26, p27, p28, p29, p30, p31, p32, p33)
    return p22 <= p29 and p28 <= p23 and p24 <= p31 and p30 <= p25 and p26 <= p33 and p32 <= p27
end

local function IntersectPrism(p34, p35, p36, p37)
    local v129, v131, v132, v133, v134, v135 = SingleAABBRaw(p34, p35)
    local v130, v136, v137, v138, v139, v140 = SingleAABBRaw(p36, p37)

    return v129 <= v136 and v130 <= v131 and v132 <= v138 and v137 <= v133 and v134 <= v140 and v139 <= v135
end

local function IntersectMultiPrism(list)
    for i = 1, #list do
        local part = list[i]
        local CFrame = part.CFrame
        local Size = part.Size
        local v141, v142, v143, v144, v145, v146 = SingleAABBRaw(
            CFrame,
            Size,
            Vector3.new(1, 0, 0),
            Vector3.new(0, 1, 0),
            Vector3.new(0, 0, 1)
        )

        for j = i + 1, #list do
            local v147 = list[j]
            local CFrame = v147.CFrame
            local Size = v147.Size
            local v148, v149, v150, v151, v152, v153 = SingleAABBRaw(
                CFrame,
                Size,
                Vector3.new(1, 0, 0),
                Vector3.new(0, 1, 0),
                Vector3.new(0, 0, 1)
            )

            if v141 <= v149 and v148 <= v142 and v143 <= v151 and v150 <= v144 and v145 <= v153 and v152 <= v146 then
                return true
            end
        end
    end

    return false
end

local function IntersectRectangleRaw(p38, p39, p40, p41, p42, p43, p44, p45)
    return p38 <= p43 and p42 <= p39 and p40 <= p45 and p44 <= p41
end

local function ContainRectangleRaw(p46, p47, p48, p49, p50, p51, p52, p53)
    return p50 <= p46 and p47 <= p51 and p52 <= p48 and p49 <= p53
end

local function IsPointInRectangleRaw(p54, p55, p56, p57, p58, p59)
    return p56 <= p54 and p54 <= p57 and p58 <= p55 and p55 <= p59
end

local function IntersectRayPlane(p60, p61, p62, p63)
    local v154 = Dot(p61, p63)

    if abs(v154) <= 1e-6 then
        return false
    end

    local v155 = Dot(p62 - p60, p63)

    if v155 > 0 then
        return false
    end

    return true, p60 + p61 * (v155 / v154)
end

local function IntersectSegSeg(p64, p65, p66, p67, p68, p69, p70, p71)
    local v156 = (p71 - p69) * (p66 - p64) - (p70 - p68) * (p67 - p65)
    local v157 = (p70 - p68) * (p65 - p69) - (p71 - p69) * (p64 - p68)
    local v158 = (p66 - p64) * (p65 - p69) - (p67 - p65) * (p64 - p68)

    if abs(v157) < 0.001 and abs(v158) < 0.001 and abs(v156) < 0.001 then
        return true
    end

    if abs(v156) < 0.001 then
        return false
    end

    local v159 = v157 / v156
    local v160 = v158 / v156

    if v159 <= 0 or v159 > 1 or v160 <= 0 or v160 > 1 then
        return false
    end

    return true
end

Logic.SingleAABB = SingleAABB
Logic.SingleAABBRaw = SingleAABBRaw
Logic.MultiAABB = MultiAABB
Logic.MultiAABBRaw = MultiAABBRaw
Logic.IntersectAABB = IntersectAABB
Logic.IntersectPrism = IntersectPrism
Logic.IntersectMultiPrism = IntersectMultiPrism
Logic.IntersectRectangleRaw = IntersectRectangleRaw
Logic.ContainRectangleRaw = ContainRectangleRaw
Logic.IsPointInRectangleRaw = IsPointInRectangleRaw
Logic.IntersectRayPlane = IntersectRayPlane

local cos3 = math.cos
local tan = math.tan

function Logic.DoesFixedConeIntersectSphere(p72, p73, p74, p75, p76, p77)
    local v161 = p76 - p72

    if p74 <= p73:Dot(v161) then
        return false
    end

    local dot = v161:Dot(p73)
    local v162 = dot * tan(p75)

    return ((v161:Dot(v161) - dot * dot) ^ 0.5 - v162) * cos3(p75) <= p77
end

local asin = math.asin
local atan = math.atan
local cos4 = math.cos
local sin3 = math.sin

function Logic.OffsetLookAtTarget(p78, p79, _, p81, p82, p83)
    if p81 == 0 or p82 == 0 or p83 == 0 then
        return 0, 0
    end

    local v163 = p81 * p81 + p83 * p83
    local v164 = (p83 < 0 and atan(p81 / p83) or 3.141592653589793 - atan(-p81 / p83)) + (p78 * p78 < v163
        and asin(p78 / v163 ^ 0.5) or asin(v163 ^ 0.5 / p78))
    local v165 = cos4(v164)
    local v166 = sin3(v164)
    local v167 = p81 * v165 - p83 * v166

    p83 = p83 * v165 + p81 * v166
    p81 = v167

    local v168 = p82 * p82 + p83 * p83

    return v164, (p83 < 0 and atan(-p82 / p83) or atan(p82 / p83)) - (p79 * p79 < v168 and asin(p79 / v168 ^ 0.5) or asin(v168 ^ 0.5 / p79))
end

local function TraceBounceRay(origin, p84, p85, p86)
    local n1 = 0

    repeat
        n1 += 1

        local hit, position, normal = workspace:FindPartOnRayWithIgnoreList(Ray.new(origin, p84 * p85), p86)
        local distance = (position - origin).Magnitude

        p85 -= distance
        origin = position

        if hit and hit.CanCollide then
            p84 -= 2 * p84:Dot(normal) * normal
        end
    until p85 <= 0 or distance < 0.001 or n1 > 10

    return origin, p84
end

function Logic.SinkRay(origin, p87, p88, list)
    local n2 = 0

    repeat
        n2 += 1

        local hit, position = workspace:FindPartOnRayWithIgnoreList(Ray.new(origin, p87 * p88), list)
        local distance = (position - origin).Magnitude

        p88 -= distance
        origin = position

        if hit then
            if hit.CanCollide then
                return origin, p87, hit
            end

            table.insert(list, hit)
        end
    until p88 <= 0 or distance < 0.001 or n2 > 10

    return origin, p87
end

Logic.TraceBounceRay = TraceBounceRay

return Logic
