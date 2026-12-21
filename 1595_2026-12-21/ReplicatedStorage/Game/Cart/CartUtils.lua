local CartUtils = {}

function CartUtils.computeRail(p1, instance)
    local seen = {
        [p1] = true,
        [instance] = true
    }
    local listSegment = { p1, instance }

    while true do
        local Value = instance:FindFirstChild("_front").Value
        local Value2 = instance:FindFirstChild("_back").Value
        local segment = p1 == Value and Value2 or Value

        if seen[segment] then
            break
        end

        seen[segment] = true
        table.insert(listSegment, segment)
        p1 = instance
        instance = segment
    end

    local lengthCache = {}
    local n1 = 0

    for _, segment in ipairs(listSegment) do
        local Z = segment.Size.Z

        n1 += Z
        table.insert(lengthCache, Z)
    end

    local directionCache = {}

    for i = 1, #listSegment do
        local segment = listSegment[i]
        local segment2 = listSegment[(i - 1 + 1) % #listSegment + 1]
        local Value = segment:FindFirstChild("_front").Value
        local Value2 = segment:FindFirstChild("_back").Value
        local v1 = if segment2 == Value then segment.CFrame.LookVector elseif segment2 == Value2 then -segment.CFrame.LookVector else Vector3.new(0, 1, 0)

        table.insert(directionCache, v1)
    end

    return {
        listSegment = listSegment,
        lengthCache = lengthCache,
        totalLength = n1,
        directionCache = directionCache
    }
end

function CartUtils.calculateSegment(p2, p3)
    p3 %= p2.totalLength

    for i = 1, #p2.listSegment do
        local v2 = p3 - p2.lengthCache[i]

        if v2 < 0 then
            return i, p3
        end

        p3 = v2
    end
end

function CartUtils.calculatePosition(p4, p5, p6)
    local segment = p4.listSegment[p5]

    return segment.Position + p4.directionCache[p5] * (-segment.Size.Z * 0.5 + p6)
end

return CartUtils
