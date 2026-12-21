local ServerStorage = game:GetService("ServerStorage")
local confidenceToZMap = require(ServerStorage.Trade.confidenceToZMap)
local StatsUtils = {}

local function isNaN(p1)
    return p1 ~= p1
end

function StatsUtils.getZSstarFromConfidence(confidence: number)
    if confidenceToZMap[confidence] then
        return confidenceToZMap[confidence]
    end

    warn("No z value for confidence", confidence)

    local n1 = (1/0)
    local zSstar

    for key, z in pairs(confidenceToZMap) do
        local v1 = math.abs(confidence - key)

        if v1 < n1 then
            n1 = v1
            zSstar = z
        end
    end

    return zSstar
end

function StatsUtils.getMeanStdDevFromConfidenceInterval(p2: number, p3: number, confidence: number)
    assert(p2 <= p3, "Invalid bounds given")

    if p2 == p3 then
        return p2, 0
    end

    assert(confidence and confidence >= 0 and confidence <= 1, "Invalid confidence, must be 0 to 1")

    local v2 = (p2 + p3) / 2
    local zSstar = StatsUtils.getZSstarFromConfidence(confidence)
    local v3 = (p3 - v2) / zSstar
    local v4 = (v2 - p2) / zSstar

    assert(v3 == v4, "Inequal stdDevs " .. v3 .. " " .. v4)

    return v2, v3
end

function StatsUtils.factorial(p4: number)
    local n2 = 1

    for i = 2, p4 do
        n2 *= i
    end

    return n2
end

function StatsUtils.normalCDFTaylorApprox(p5: number, stdDev: number, p6: number)
    assert(stdDev > 0, "Invalid stdDev")
    p6 = (p6 - p5) / stdDev

    if p6 > 5 then
        return 1
    end

    if p6 < -5 then
        return 0
    end

    local n3 = 0

    for i = 0, 100 do
        local v6 = -1 ^ i * p6 ^ (i * 2 + 1)
        local v7 = 2 ^ i * StatsUtils.factorial(i) * (i * 2 + 1)
        local v8 = v6 / v7

        if v6 == v6 and v7 == v7 and v8 == v8 then
            if v8 == (1/0) then
                break
            end

            n3 += v8
        else
            break
        end
    end

    local v5 = n3 * 0.3989422804014327 + 0.5

    assert(v5 >= 0 and v5 <= 1, "Invalid normalCDF result, check normalCDFTaylorApprox function " .. v5)

    return v5
end

function StatsUtils.sampleNormalDistribution(p7: number, p8: number)
    local v9 = math.random()
    local v10 = math.random()

    return p7 + p8 * (math.sqrt(math.log(v9) * -2) * math.cos(6.283185307179586 * v10))
end

function StatsUtils.sampleExponentialDistribution(p9: number)
    assert(p9 >= 0, "Invalid mean given")

    local v11 = 1 / p9
    local v12 = math.random()

    return -1 / v11 * math.log(v12)
end

return StatsUtils
