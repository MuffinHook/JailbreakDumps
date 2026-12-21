local new = Vector3.new
local new2 = CFrame.new
local v1 = Vector3.new(0, 0, 0)
local cframe = new2()
local Cross = v1.Cross
local Dot = v1.Dot
local cos = math.cos
local sin = math.sin
local tan = math.tan
local acos = math.acos
local asin = math.asin
local atan2 = math.atan2
local components = cframe.components
local inverse = cframe.inverse
local fromAxisAngle = CFrame.fromAxisAngle
local abs = math.abs
local floor = math.floor
local random = math.random
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local String = require(ReplicatedStorage.Std.String)
local Math = {}

function Math.ContinuousSpring1(p1, p2, p3, p4, p5, p6)
    return p2 + p3 * p6 * p4, p3 + (p1 - p2 - p3) * p6 * p5
end

Math.ContinuousSpring3 = Math.ContinuousSpring1

function Math.ContinuousSpring3F(p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18)
    return p10 + p13 * p18 * p16, p12 + p15 * p18 * p16, p12 + p15 * p18 * p16, p13 + (p7 - p10 - p13) * p18 * p17, p14 + (p8 - p11 - p14) * p18 * p17, p15 + (p9 - p12 - p15) * p18 * p17
end

function Math.MakeSpring(p19, p20, p21)
    local v = if typeof(p19) == "Vector3" then Vector3.new(0, 0, 0) else 0
    local spring = {}

    spring.t = p19
    spring.p = p19 or v
    spring.v = v
    spring.s = p20 or 10
    spring.d = p21 or 0.5
    spring.t0 = 0

    return spring
end

function Math.Spring(spring, _)
    local now = tick()
    local t2 = spring.t
    local t0 = spring.t0
    local p = spring.p
    local v = spring.v
    local s = spring.s
    local d = spring.d
    local elapsed = now - t0

    if s == 0 then
        return p, v
    end

    if d < 1 then
        local v2 = (1 - d * d) ^ 0.5
        local v3 = p - t2
        local v4 = (d * v3 + v / s) / v2
        local v5 = 2.718281828459045 ^ (-d * s * elapsed)
        local v6 = cos(v2 * s * elapsed)
        local v7 = sin(v2 * s * elapsed)

        return t2 + (v3 * v6 + v4 * v7) * v5, ((v3 * d - d * v4 - v) * v6 + (v3 * v2 + v4 * d) * v7) * -v5
    end

    if d > 1 then
        assert(false, "not implemented")
    else
        local v8 = p - t2
        local v9 = v8 + v / s
        local v10 = 2.718281828459045 ^ (-s * elapsed)

        return t2 + (v8 + v9 * s * elapsed) * v10, s * (v9 - v8 - v9 * s * elapsed) * v10
    end
end

function Math.SpringSetTarget(spring, p23)
    local now = tick()

    spring.p, spring.v = Math.Spring(spring, now)
    spring.t0 = now
    spring.t = p23
end

function Math.SpringAccelerate(spring, p24)
    local now = tick()
    local p, v11 = Math.Spring(spring, now)

    spring.p = p
    spring.v = v11 + p24
    spring.t0 = now
end

function Math.MakeWorldSpring()
    return {
        Part = nil,
        Target = nil,
        k = 200,
        B = 15,
        f3 = nil
    }
end

function Math.CrossMagSq(p25, p26)
    local v12 = Dot(p25, p26)

    return Dot(p25, p25) * Dot(p26, p26) - v12 * v12
end

function Math.CrossMagSqF(p27, p28, p29, p30, p31, p32)
    local v13 = p27 * p30 + p28 * p31 + p29 * p32

    return (p27 * p27 + p28 * p28 + p29 * p29) * (p30 * p30 + p31 * p31 + p32 * p32) - v13 * v13
end

function Math.CFrameFromAxisAngle(axisAngle)
    local v14 = Dot(axisAngle, axisAngle) ^ 0.5

    if v14 > 1e-6 then
        local v15 = sin(v14 * 0.5) / v14

        return new2(0, 0, 0, v15 * axisAngle.x, v15 * axisAngle.y, v15 * axisAngle.z, (cos(v14 * 0.5)))
    end

    return cframe
end

function Math.CFrameFromAxisAngleF(p33, p34, p35)
    local v16 = (p33 * p33 + p34 * p34 + p35 * p35) ^ 0.5

    if v16 > 1e-6 then
        local v17 = sin(v16 * 0.5) / v16

        return new2(0, 0, 0, v17 * p33, v17 * p34, v17 * p35, (cos(v16 * 0.5)))
    end

    return cframe
end

function Math.CFrameToAxisAngleF(p36, p37, p38, p39, p40, p41, p42, p43, p44)
    local v18 = (p36 + p40 + p44 - 1) * 0.5

    if v18 < -0.99999 then
        local v23 = p36 + p37 + p38 + 1
        local v24 = p39 + p40 + p41 + 1
        local v25 = p42 + p43 + p44 + 1
        local v26 = 3.141592653589793 * (v23 * v23 + v24 * v24 + v25 * v25) ^ -0.5

        return v26 * v23, v26 * v24, v26 * v25
    end

    if not (v18 < 0.99999) then
        return 0, 0, 0
    end

    local v19 = p43 - p41
    local v20 = p38 - p42
    local v21 = p39 - p37
    local v22 = acos(v18) * (v19 * v19 + v20 * v20 + v21 * v21) ^ -0.5

    return v22 * v19, v22 * v20, v22 * v21
end

function Math.CFrameToAxisAngle(p45)
    local _, _, _, v27, v28, v29, v30, v31, v32, v33, v34, v35 = components(p45)

    return (new((Math.CFrameToAxisAngleF(v27, v28, v29, v30, v31, v32, v33, v34, v35))))
end

function Math.UnitVectorToAnglesYXF(x, y, z)
    return asin(y), (atan2(-x, -z))
end

function Math.UnitVectorToAnglesYX(vectorToAnglesY)
    return Math.UnitVectorToAnglesYXF(vectorToAnglesY.x, vectorToAnglesY.y, vectorToAnglesY.z)
end

function Math.VectorToAnglesYXF(x, y, z)
    return asin(y / (x * x + y * y + z * z) ^ 0.5), (atan2(-x, -z))
end

function Math.VectorToAnglesYX(toAnglesY)
    return Math.VectorToAnglesYXF(toAnglesY.x, toAnglesY.y, toAnglesY.z)
end

function Math.VectorFromAnglesYX(p46, p47)
    local v36 = cos(p46)

    return (new(-v36 * sin(p47), sin(p46), -v36 * cos(p47)))
end

function Math.Quaternion(p48, p49)
    local v37 = Dot(p48, p49)
    local v38 = Cross(p48, p49)
    local x = v38.x
    local y = v38.y
    local z = v38.z
    local v39 = (2 * (1 + v37)) ^ 0.5

    return new2(0, 0, 0, x / v39, y / v39, z / v39, (1 + v37) / v39)
end

function Math.QuaternionF(p50, p51, p52, p53, p54, p55)
    local v40 = 1 + p50 * p53 + p51 * p54 + p52 * p55
    local v41 = p51 * p55 - p52 * p54
    local v42 = p52 * p53 - p50 * p55
    local v43 = p50 * p54 - p51 * p53
    local v44 = (2 * v40) ^ 0.5

    return new2(0, 0, 0, v41 / v44, v42 / v44, v43 / v44, v40 / v44)
end

function Math.AxisAngleInterpolate(p56, p57, p58)
    local _, _, _, v45, v47, v48, v49, v50, v51, v52, v53, v54 = components(inverse(p56) * p57)
    local v46 = (v45 + v50 + v54 - 1) * 0.5

    return p56 * fromAxisAngle(
        new(v53 - v51, v48 - v52, v49 - v47),
        acos(v46 > 1 and 1 or v46 < -1 and -1 or v46) * p58
    ) + (p57.p - p56.p) * p58
end

function Math.IsPointInPolygonXZ(p59, p60)
    local X = p59.X
    local Z = p59.Z
    local v55 = #p60
    local n1 = 0
    local v56 = v55 - 1
    local v57 = false

    while not (v55 <= n1) do
        local v58 = p60[n1 + 1]
        local v59 = p60[v56 + 1]
        local X2 = v58.X
        local Z2 = v58.Z
        local X3 = v59.X
        local Z3 = v59.Z

        if Z < Z2 ~= (Z < Z3) and X < (X3 - X2) * (Z - Z2) / (Z3 - Z2) + X2 then
            v57 = not v57
        end

        v56 = n1
        n1 += 1
    end

    return v57
end

function Math.IsPointInRectangleYZ(p61, cframe, p62)
    local v60 = cframe:pointToObjectSpace(p61) + p62 * 0.5

    return v60.y >= 0 and v60.y < p62.y and v60.z >= 0 and v60.z < p62.z
end

function Math.IsPointInRectangleXY(p63, cframe, p64)
    local v61 = cframe:pointToObjectSpace(p63) + p64 * 0.5

    return v61.x >= 0 and v61.x < p64.x and v61.y >= 0 and v61.y < p64.y
end

function Math.IsPointInRectangleXZ(p65, cframe, p66)
    local v62 = cframe:pointToObjectSpace(p65) + p66 * 0.5

    return v62.x >= 0 and v62.x < p66.x and v62.z >= 0 and v62.z < p66.z
end

function Math.IsPointInPrism(p67, cframe, p68)
    local v63 = cframe:pointToObjectSpace(p67) + p68 * 0.5

    return v63.x >= 0 and v63.x < p68.x and v63.y >= 0 and v63.y < p68.y and v63.z >= 0 and v63.z < p68.z
end

function Math.IsPointInFixedCone(cframe, p69, p70, p71)
    local v64 = p71 - cframe.p
    local lookVector = cframe.lookVector
    local direction = v64.unit

    return v64.z >= -p70 and acos((Dot(lookVector, direction))) <= p69
end

function Math.DoesFixedConeIntersectSphere(p72, p73, p74, p75, p76, p77)
    local v65 = p76 - p72

    if p74 <= p73:Dot(v65) then
        return false
    end

    local dot = v65:Dot(p73)
    local v66 = dot * tan(p75)

    return ((v65:Dot(v65) - dot * dot) ^ 0.5 - v66) * cos(p75) <= p77
end

function Math.TopPoint(p78, p79)
    return p78 * new(0, p79.y * 0.5, 0)
end

function Math.BottomPoint(p80, p81)
    return Math.TopPoint(p80, -p81)
end

function Math.Normal(cframe)
    return cframe.upVector
end

function Math.IntersectRayPlane(p82, p83, p84, p85)
    local v67 = Dot(p85, p83)

    if abs(v67) < 1e-6 then
        return
    end

    local v68 = Dot(p85, p84 - p82) / v67

    if v68 < 0 then
        return
    end

    return p82 + p83 * v68
end

function Math.IntersectRectanglesByCornersF(p86, p87, p88, p89, p90, p91, p92, p93)
    return not (p92 <= p86 or p88 <= p90 or p93 <= p87 or p89 <= p91)
end

function Math.IntersectRectanglesF(x, z, p94, p95, p96, p97, p98, p99)
    local v69 = 0.5 * p96
    local v70 = 0.5 * p97
    local v71 = 0.5 * p98
    local v72 = 0.5 * p99
    local v73 = x - v69
    local v74 = z - v70
    local v75 = x + v69
    local v76 = z + v70
    local v77 = p94 - v71
    local v78 = p95 - v72
    local v79 = p94 + v71
    local v80 = p95 + v72

    return Math.IntersectRectanglesByCornersF(v73, v74, v75, v76, v77, v78, v79, v80)
end

function Math.IntersectRectanglesXZ(rectanglesX, p100, p101, p102)
    return Math.IntersectRectanglesF(rectanglesX.x, rectanglesX.z, p100.x, p100.z, p101.x, p101.z, p102.x, p102.z)
end

function Math.Round(p103, p104)
    return floor(p103 / p104 + 0.5) * p104
end

function Math.RoundVec(p105, p106)
    return (new(floor(p105.x / p106 + 0.5) * p106, floor(p105.y / p106 + 0.5) * p106, floor(p105.z / p106 + 0.5) * p106))
end

Math.Clamp = math.clamp

function Math.AABBXZF(p107, _, p109, _, _, _, p113, _, p115, x, _, z)
    local v81 = 0.5 * x
    local v82 = 0.5 * z
    local v83 = -p107 * v81 - p109 * v82
    local v84 = -p113 * v81 - p115 * v82
    local v85 = v83
    local v86 = v84
    local v87 = -p107 * v81 + p109 * v82
    local v88 = -p113 * v81 + p115 * v82

    if v87 < v83 then
        v83 = v87
    elseif v85 <= v87 then
        v85 = v87
    end

    if v88 < v84 then
        v84 = v88
    elseif v86 <= v88 then
        v86 = v88
    end

    local v89 = p107 * v81 - p109 * v82
    local v90 = p113 * v81 - p115 * v82

    if v89 < v83 then
        v83 = v89
    elseif v85 <= v89 then
        v85 = v89
    end

    if v90 < v84 then
        v84 = v90
    elseif v86 <= v90 then
        v86 = v90
    end

    local v91 = p107 * v81 + p109 * v82
    local v92 = p113 * v81 + p115 * v82

    if v91 < v83 then
        v83 = v91
    elseif v85 <= v91 then
        v85 = v91
    end

    if v92 < v84 then
        v84 = v92
    elseif v86 <= v92 then
        v86 = v92
    end

    return v85 - v83, v86 - v84
end

function Math.AABBXZ(p117, p118)
    local _, _, _, v93, v94, v95, v96, v97, v98, v99, v100, v101 = components(p117)
    local x = p118.x
    local y = p118.y
    local z = p118.z

    return Math.AABBXZF(v93, v94, v95, v96, v97, v98, v99, v100, v101, x, y, z)
end

function Math.IsPrismVisibleD(p119, cframe, part)
    local lookVector = cframe.lookVector
    local x = cframe.x
    local y = cframe.y
    local z = cframe.z
    local x2 = lookVector.x
    local y2 = lookVector.y
    local z2 = lookVector.z
    local v102, v135, v136, v137, v138, v139, v140, v141, v142, v143, v144, v145 = components(part.CFrame)
    local v103 = part.Size * 0.5
    local x3 = v103.x
    local y3 = v103.y
    local z3 = v103.z
    local v104 = x3 * v137
    local v105 = y3 * v138
    local v106 = z3 * v139
    local v107 = x3 * v140
    local v108 = y3 * v141
    local v109 = z3 * v142
    local v110 = x3 * v143
    local v111 = y3 * v144
    local v112 = z3 * v145
    local v113 = v102 + v104 + v105 + v106
    local v114 = v135 + v107 + v108 + v109
    local v115 = v136 + v110 + v111 + v112
    local v116 = v102 - v104 - v105 - v106
    local v117 = v135 - v107 - v108 - v109
    local v118 = v136 - v110 - v111 - v112
    local v119 = v113 - x
    local v120 = v114 - y
    local v121 = v115 - z
    local v122 = (v119 * v119 + v120 * v120 + v121 * v121) ^ -0.5

    if acos(x2 * (v119 * v122) + y2 * (v120 * v122) + z2 * (v121 * v122)) < p119 then
        return true
    end

    local v123 = v116 - x
    local v124 = v117 - y
    local v125 = v118 - z
    local v126 = (v123 * v123 + v124 * v124 + v125 * v125) ^ -0.5

    if acos(x2 * (v123 * v126) + y2 * (v124 * v126) + z2 * (v125 * v126)) < p119 then
        return true
    end

    local v127 = v116 - x
    local v128 = v114 - y
    local v129 = v115 - z
    local v130 = (v127 * v127 + v128 * v128 + v129 * v129) ^ -0.5

    if acos(x2 * (v127 * v130) + y2 * (v128 * v130) + z2 * (v129 * v130)) < p119 then
        return true
    end

    local v131 = v113 - x
    local v132 = v117 - y
    local v133 = v118 - z
    local v134 = (v131 * v131 + v132 * v132 + v133 * v133) ^ -0.5

    if acos(x2 * (v131 * v134) + y2 * (v132 * v134) + z2 * (v133 * v134)) < p119 then
        return true
    end

    return false
end

function Math.IsPrismVisible(callback, p120, p121, p122)
    local v146 = 0.5 * p122
    local x = v146.x
    local y = v146.y
    local z = v146.z
    local _, v147 = callback(p120, p121 * new(x, y, z))

    if v147 then
        return true
    end

    local _, v148 = callback(p120, p121 * new(-x, -y, -z))

    if v148 then
        return true
    end

    local _, v149 = callback(p120, p121 * new(x, y, -z))

    if v149 then
        return true
    end

    local _, v150 = callback(p120, p121 * new(-x, y, z))

    if v150 then
        return true
    end

    local _, v151 = callback(p120, p121 * new(-x, y, -z))

    if v151 then
        return true
    end

    local _, v152 = callback(p120, p121 * new(x, -y, z))

    if v152 then
        return true
    end

    local _, v153 = callback(p120, p121 * new(x, -y, -z))

    if v153 then
        return true
    end

    local _, v154 = callback(p120, p121 * new(-x, -y, z))

    if v154 then
        return true
    end
end

function Math.IsPrismApproxVisible(callback, p123, p124, p125)
    local v155 = 0.5 * p125 * 2
    local x = v155.x
    local y = v155.y
    local z = v155.z
    local _, v156 = callback(p123, p124 * new(x, y, z))

    if v156 then
        return true
    end

    local _, v157 = callback(p123, p124 * new(-x, -y, -z))

    if v157 then
        return true
    end

    return false
end

local function IntersectRaySphereF(p126, p127, p128, p129, p130, p131, p132, p133, p134, p135, p136)
    local v158 = p133 - p126
    local v159 = p134 - p127
    local v160 = p135 - p128
    local v161 = v158 * p129 + v159 * p130 + v160 * p131

    if v161 < 0 then
        return false
    end

    local v162 = v158 * v158 + v159 * v159 + v160 * v160 - v161 * v161
    local v163 = p136 * p136

    if v163 < v162 or p132 < v161 - (v163 - v162) ^ 0.5 then
        return false
    end

    return true
end

local function IntersectRaySphere(p137, p138, p139, p140, p141)
    local x = p137.x
    local y = p137.y
    local z = p137.z
    local x2 = p138.x
    local y2 = p138.y
    local z2 = p138.z
    local x3 = p140.x
    local y3 = p140.y
    local z3 = p140.z
    local v164 = x3 - x
    local v165 = y3 - y
    local v166 = z3 - z
    local v167 = v164 * x2 + v165 * y2 + v166 * z2

    if v167 < 0 then
        return false
    end

    local v168 = v164 * v164 + v165 * v165 + v166 * v166 - v167 * v167
    local v169 = p141 * p141

    if v169 < v168 or p139 < v167 - (v169 - v168) ^ 0.5 then
        return false
    end

    return true
end

Math.IntersectRaySphereF = IntersectRaySphereF
Math.IntersectRaySphere = IntersectRaySphere

function Math.GUID()
    return ("xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx"):gsub("[xy]", function(p142)
        return ("%x"):format(p142 == "x" and random(0, 15) or random(8, 11))
    end)
end

function Math.ShortGUID()
    return ("xxx-yx"):gsub("[xy]", function(p143)
        return ("%x"):format(p143 == "x" and random(0, 15) or random(8, 11))
    end)
end

Math.Base85UUID = String.base85UUID

function Math.Uniform2D(p144)
    local v170 = random()
    local v171 = random()

    if v171 < v170 then
        v171, v170 = v170, v171
    end

    return (new(
        v171 * p144 * cos(6.283185307179586 * v170 / v171),
        v171 * p144 * sin(6.283185307179586 * v170 / v171),
        0
    ))
end

local random2 = Random.new()

function Math.WeightedRandom(list)
    for _ = 1, 10 do
        random2:NextNumber()
    end

    local n2 = 0

    for i = 1, #list do
        n2 += list[i]
    end

    local value = random2:NextNumber() * n2

    for i = 1, #list do
        if value < list[i] then
            return i
        end

        value -= list[i]
    end

    return false
end

function Math.LookAt(p145, p146, p147)
    local direction = (p146 - p147).unit
    local direction2 = Cross(p145, direction).unit
    local v172 = Cross(direction, direction2)

    return new2(
        p146.X,
        p146.Y,
        p146.Z,
        direction2.x,
        v172.x,
        direction.x,
        direction2.y,
        v172.y,
        direction.y,
        direction2.z,
        v172.z,
        direction.z
    )
end

function Math.BinaryFind(p148, p149, p150)
    p150 = p150 or "Sort"

    local n3 = 1
    local v173 = #p148

    while n3 <= v173 do
        local v174 = floor((n3 + v173) * 0.5)
        local v175 = p148[v174][p150]

        if v175 < p149 then
            n3 = v174 + 1
        elseif p149 < v175 then
            v173 = v174 - 1
        else
            return v174
        end
    end

    return n3
end

function Math.Shuffle(list)
    for i = #list, 2, -1 do
        local v176 = math.random(i)
        local v177 = list[v176]
        local v178 = list[i]

        list[i] = v177
        list[v176] = v178
    end
end

function Math.IsNaN(p151)
    return p151 ~= p151
end

function Math.IsNaNv3(p152)
    return p152.x ~= p152.x or p152.y ~= p152.y or p152.z ~= p152.z
end

function Math.IsNaNcf(cframe)
    local lookVector = cframe.lookVector
    local v179 = lookVector.x ~= lookVector.x or lookVector.y ~= lookVector.y or lookVector.z ~= lookVector.z

    if not v179 then
        local rightVector = cframe.rightVector

        v179 = rightVector.x ~= rightVector.x or rightVector.y ~= rightVector.y or rightVector.z ~= rightVector.z

        if not v179 then
            local upVector = cframe.upVector

            v179 = upVector.x ~= upVector.x or upVector.y ~= upVector.y or upVector.z ~= upVector.z
        end
    end

    return v179
end

function Math.Clampv3(p153, p154, p155)
    return (new(math.clamp(p153.x, p154, p155), math.clamp(p153.y, p154, p155), (math.clamp(p153.z, p154, p155))))
end

local function comma(p156)
    local v180, v181, v182 = string.match(p156, "^([^%d]*%d)(%d*)(.-)$")

    return v180 .. v181:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. v182
end

local function FormatMoney(p157)
    local v183 = if p157 >= 0 then "" else "-"
    local v184 = abs(p157)
    local v185, v186, v187 = string.match(v184, "^([^%d]*%d)(%d*)(.-)$")

    return ("%s$%s"):format(v183, v185 .. v186:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. v187)
end

Math.comma = comma
Math.FormatMoney = FormatMoney

function Math.stohms(p158)
    local v188 = math.floor(p158 / 3600)

    p158 -= v188 * 3600

    local v189 = math.floor(p158 / 60)

    p158 -= v189 * 60

    return v188, v189, p158
end

function Math.Now(p159)
    p159 = p159 or -8
    p159 += 1

    return os.time() + p159 * 60 * 60
end

function Math.NextMidnight(p160)
    return math.ceil(Math.Now(p160) / 86400) * 86400
end

function Math.TimeUntilMidnight(p161)
    local v190 = Math.Now(p161)

    return Math.NextMidnight(p161) - v190
end

local max = math.max

local function TimeAccumDiff(p162, p163)
    return (max(0, p162 - (p163 and os.time() or tick())))
end

local function TimeAccumAdd(p164, p165, p166)
    return (p166 and os.time() or tick()) + TimeAccumDiff(p164) + p165
end

Math.TimeAccumDiff = TimeAccumDiff
Math.TimeAccumAdd = TimeAccumAdd

local function Ease_inOutQuad(p167, p168, p169, p170)
    p167 = p167 / p170 * 2

    if p167 < 1 then
        return p169 * 0.5 * p167 * p167 + p168
    end

    return -p169 * 0.5 * ((p167 - 1) * (p167 - 3) - 1) + p168
end

Math.TweenType = {
    Linear = 1,
    InOutQuad = 2
}

function Math.MakeTween()
    return {
        i = 0,
        t0 = 0,
        t1 = 1,
        s = 1,
        v = 0,
        Finished = nil,
        Type = Math.TweenType.Linear
    }
end

function Math.UpdateTween(spring, p171)
    spring.i += p171 * spring.s

    if spring.Type == Math.TweenType.Linear then
        spring.v = spring.t0 * (1 - spring.i) + spring.t1 * spring.i
    elseif spring.Type == Math.TweenType.InOutQuad then
        local i = spring.i
        local t0 = spring.t0
        local v191 = spring.t1 - spring.t0
        local v192 = i / 1 * 2

        spring.v = if v192 < 1 then v191 * 0.5 * v192 * v192 + t0 else -v191 * 0.5 * ((v192 - 1) * (v192 - 3) - 1) + t0
    end

    if spring.i >= 1 and spring.Finished then
        spring.Finished(spring)
    end
end

function Math.TweenFunSwap(spring)
    local t0 = spring.t1

    spring.t1 = spring.t0
    spring.t0 = t0
    spring.i -= 1
end

return Math
