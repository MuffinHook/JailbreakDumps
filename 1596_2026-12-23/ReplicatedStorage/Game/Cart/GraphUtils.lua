local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Module.Table)
local GraphUtils = {}

function GraphUtils.calculateDist(p1, p2)
    local total = 0
    local timeUntil = 0
    local n1 = 1

    repeat
        local v1 = p1[n1]
        local speedStart = v1.speedStart or v1.speed
        local speedEnd = v1.speedEnd or v1.speed
        local v2 = timeUntil
        local timeUntil2 = v1.timeUntil
        local v3 = math.min(timeUntil2, p2) - v2

        total += (speedEnd - speedStart) / (2 * (timeUntil2 - v2)) * v3 * v3 + speedStart * v3
        timeUntil = v1.timeUntil
        n1 += 1
    until #p1 < n1 or p2 < timeUntil

    return total
end

function GraphUtils.calculateSpeed(list, p3)
    local timeUntil = 0

    for i = 1, #list do
        local v4 = list[i]
        local v5 = timeUntil
        local timeUntil2 = v4.timeUntil
        local v6 = math.min(timeUntil2, p3) - v5

        if p3 <= timeUntil2 then
            local speedStart = v4.speedStart or v4.speed

            return ((v4.speedEnd or v4.speed) - speedStart) / (timeUntil2 - v5) * v6 + speedStart
        end

        timeUntil = v4.timeUntil
    end
end

function GraphUtils.calculateTime(p4, p5)
    assert(#p4 > 0)

    if GraphUtils.calculateDist(p4, p4[#p4].timeUntil) < p5 then
        return
    end

    local n2 = 0

    local function f(p6, p7)
        local v7 = (p6 + p7) * 0.5
        local v8 = GraphUtils.calculateDist(p4, v7) - p5

        if math.abs(v8) < 1e-6 then
            return v7
        end

        if math.abs(v8 - n2) < 1e-6 then
            return
        end

        n2 = v8

        if v8 > 0 then
            return f(p6, v7)
        end

        return f(v7, p7)
    end

    local timeUntil = p4[#p4].timeUntil

    return f(0, timeUntil)
end

function GraphUtils.constrainLastTimeToReachTarget(p8, p9)
    if #p8 > 1 and p9 < GraphUtils.calculateDist(p8, p8[#p8 - 1].timeUntil) then
        return nil
    end

    local n3 = 0

    local function f(p10, p11)
        local timeUntil = (p10 + p11) * 0.5

        p8[#p8].timeUntil = timeUntil

        local v9 = GraphUtils.calculateDist(p8, timeUntil) - p9

        if math.abs(v9) < 1e-6 then
            return timeUntil
        end

        if math.abs(v9 - n3) < 1e-6 then
            return
        end

        n3 = v9

        if v9 > 0 then
            return f(p10, timeUntil)
        end

        return f(timeUntil, p11)
    end

    local timeUntil = #p8 > 1 and p8[#p8 - 1].timeUntil or 0

    return f(timeUntil, 10000000000)
end

function GraphUtils.cap(list)
    table.insert(list, {
        timeUntil = 10000000000,
        speedStart = 0,
        speedEnd = 0
    })
end

return GraphUtils
