function cubicBezier(p1, p2, p3, p4, p5)
    return (1 - p1) ^ 3 * p2 + 3 * (1 - p1) ^ 2 * p1 * p3 + 3 * (1 - p1) * p1 ^ 2 * p4 + p1 ^ 3 * p5
end

function cubicBezierDerivative(p6, p7, p8, p9, p10)
    return 3 * (1 - p6) ^ 2 * (p8 - p7) + 6 * p6 * (1 - p6) * (p9 - p8) + 3 * p6 ^ 2 * (p10 - p9)
end

local GraphBezier = {}

GraphBezier.__index = GraphBezier

function GraphBezier.new(p11)
    local self = setmetatable({}, GraphBezier)

    self.keyframes = p11 and { unpack(p11) } or {}

    return self
end

function GraphBezier:UpdateKeyframes(p13)
    local keyframes = self.keyframes

    table.clear(keyframes)
    table.move(p13, 1, #p13, 1, self.keyframes)
end

function GraphBezier:CalculateSegmentAt(p15: number)
    local v1 = p15 * (#self.keyframes - 1)
    local v2 = math.floor(v1) + 1
    local v3 = v1 % 1

    if v2 < 1 then
        v2 = 1
        v3 = 0
    elseif #self.keyframes <= v2 then
        v2 = #self.keyframes - 1
        v3 = 1
    end

    return v3, self.keyframes[v2], self.keyframes[v2 + 1]
end

function GraphBezier:CalculateSpeedAt(p17: number)
    local Segment, Segment2, Segment3 = self:CalculateSegmentAt(p17)
    local pos = Segment2.pos
    local v4 = Segment2.pos + Segment2.right
    local v5 = Segment3.pos + Segment3.left
    local pos2 = Segment3.pos
    local v6 = pos - v4
    local v7 = pos2 - v5
    local v8 = pos2.X - pos.X
    local v9 = math.abs(v6.X)
    local v10 = math.abs(v7.X)

    if v8 < v9 then
        v4 = pos - v8 / v9 * v6
    end

    if v8 < v10 then
        v5 = pos2 - v8 / v10 * v7
    end

    local v11 = cubicBezierDerivative(Segment, pos, v4, v5, pos2)

    return v11.Y / math.sqrt(v11.X ^ 2 + v11.Y ^ 2)
end

function GraphBezier:CalculatePositionAt(p19: number)
    local Segment, Segment2, Segment3 = self:CalculateSegmentAt(p19)
    local pos = Segment2.pos
    local v12 = Segment2.pos + Segment2.right
    local v13 = Segment3.pos + Segment3.left
    local pos2 = Segment3.pos
    local v14 = pos - v12
    local v15 = pos2 - v13
    local v16 = pos2.X - pos.X
    local v17 = math.abs(v14.X)
    local v18 = math.abs(v15.X)

    if v16 < v17 then
        v12 = pos - v16 / v17 * v14
    end

    if v16 < v18 then
        v13 = pos2 - v16 / v18 * v15
    end

    return cubicBezier(Segment, pos, v12, v13, pos2)
end

function GraphBezier:CalculateValueAt(p21: number)
    local n1 = 0
    local n2 = 1

    while n1 + 1e-5 < n2 do
        local v20 = (n1 + n2) / 2

        if p21 < self:CalculatePositionAt(v20).X then
            n2 = v20
        else
            n1 = v20
        end
    end

    local v19 = (n1 + n2) / 2

    return self:CalculatePositionAt(v19).Y, v19
end

return GraphBezier
