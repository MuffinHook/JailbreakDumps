local MathUtils = {}

function MathUtils.regulaFalsiWithEndpoints(callback, p1, n1, p2, count)
    p2 = p2 or 1e-15
    count = count or 1000

    local v1
    local n2 = 0
    local v2 = callback(p1)
    local v3 = callback(n1)

    if v2 == 0 then
        return p1
    end

    if v3 == 0 then
        return n1
    end

    if callback(p1) * callback(n1) > 0 then
        error("Initial guesses have the same sign, invalid a and b")
    end

    for _ = 1, count do
        v1 = (v2 * n1 - v3 * p1) / (v2 - v3)

        if not (math.abs(n1 - p1) < p2 * math.abs(n1 + p1)) then
            local v4 = callback(v1)

            if v4 * v3 > 0 then
                n1 = v1
                v3 = v4

                if n2 == -1 then
                    v2 /= 2
                end

                n2 = -1
            else
                if not (v2 * v4 > 0) then
                    break
                end

                p1 = v1
                v2 = v4

                if n2 == 1 then
                    v3 /= 2
                end

                n2 = 1
            end
        else
            break
        end
    end

    return v1
end

function MathUtils.regulaFalsi(callback, p3, count)
    local n3 = 0
    local n4 = 1

    for _ = 1, 20 do
        if callback(n3) * callback(n4) <= 0 then
            break
        end

        if n3 == 0 then
            n3 = -1
        else
            n4 *= 2
            n3 *= 2
        end
    end

    if callback(n3) * callback(n4) > 0 then
        error("Could not find valid endpoints with opposite signs")
    end

    return MathUtils.regulaFalsiWithEndpoints(callback, n3, n4, p3, count)
end

return MathUtils
