local function CalculateSegment(p1, p2)
    local v1 = p1.SegmentsById[p1.SegmentId]

    if p2 < v1.Length then
        return v1, p2
    end

    while true do
        if v1.Length <= p2 then
            local v2 = p1.SegmentsNext[v1.Id]

            if v2 then
                p2 -= v1.Length

                local v3 = v2[v1.BranchIndex]

                v1 = p1.SegmentsById[v3]
            else
                break
            end
        else
            return v1, p2
        end
    end

    return v1, p2
end

local function CalculateDistanceAhead(p3, p4, p5, p6, p7)
    if p4 == p6 then
        return p7 - p5
    end

    local current = p4
    local v4 = p3.SegmentsById[current]
    local v5 = v4.Length - p5

    for _ = 1, 3 do
        local v9 = p3.SegmentsNext[current]

        if not v9 then
            return false
        end

        current = v9[v4.BranchIndex]
        v4 = p3.SegmentsById[current]

        if current == p6 then
            return v5 + p7
        end

        v5 += v4.Length
    end

    local v6 = p6
    local v7 = p3.SegmentsById[v6]
    local v8 = v7.Length - p7

    for _ = 1, 3 do
        local v10 = p3.SegmentsNext[v6]

        if not v10 then
            return false
        end

        v6 = v10[v7.BranchIndex]
        v7 = p3.SegmentsById[v6]

        if v6 == p4 then
            return -v8 - p5
        end

        v8 += v7.Length
    end

    return false
end

local function CalculatePosition(p8, p9)
    local Segment, Segment2 = CalculateSegment(p8, p9)

    if Segment then
        local CF = Segment.CF

        return CF * Vector3.new(0, 0, Segment.Length * 0.5 - Segment2), CF - CF.p
    end

    return false
end

return {
    CalculateSegment = CalculateSegment,
    CalculatePosition = CalculatePosition,
    CalculateDistanceAhead = CalculateDistanceAhead,
    MoveTrain = function(p10, p11)
        local Speed = p10.Speed
        local v11 = p10.Offset + p11 * Speed
        local Segment, Segment2 = CalculateSegment(p10, v11)

        p10.SegmentId = Segment.Id
        p10.Offset = Segment2
    end
}
