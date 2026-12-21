local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Glicko2Consts = require(ReplicatedStorage.Glicko2.Glicko2Consts)
local MathUtils = require(ReplicatedStorage.Std.MathUtils)
local Glicko2Utils = {}

function Glicko2Utils.g(p1)
    return 1 / math.sqrt(1 + 3 * p1 ^ 2 / 9.869604401089358)
end

function Glicko2Utils.E(p2, p3, p4)
    return 1 / (math.exp(-Glicko2Utils.g(p4) * (p2 - p3)) + 1)
end

function Glicko2Utils.v(p5, list, p6)
    local n1 = 0

    for i = 1, #list do
        local v1 = list[i]
        local v2 = p6[i]
        local v3 = Glicko2Utils.E(p5, v1, v2)

        n1 += Glicko2Utils.g(v2) ^ 2 * v3 * (1 - v3)
    end

    return 1 / n1
end

function Glicko2Utils.delta(p7, p8, list, p9, scoreList)
    local n2 = 0

    for i = 1, #list do
        local v4 = list[i]
        local v5 = p9[i]
        local v6 = scoreList[i]

        n2 += Glicko2Utils.g(v5) * (v6 - Glicko2Utils.E(p8, v4, v5))
    end

    return p7 * n2
end

function Glicko2Utils.f(p10, p11, p12, p13, sigma, p14)
    return 0.5 * (math.exp(p10) * (p11 ^ 2 - p13 ^ 2 - p12 - math.exp(p10))) / (p13 ^ 2 + p12 + math.exp(p10)) ^ 2 - (p10 - math.log(sigma ^ 2)) / p14 ^ 2
end

function Glicko2Utils.convertToGlicko2Rating(p15, p16)
    return (p15 - 1500) / Glicko2Consts.CONVERSION_FACTOR, p16 / Glicko2Consts.CONVERSION_FACTOR
end

function Glicko2Utils.convertFromGlicko2Rating(p17, p18)
    return Glicko2Consts.CONVERSION_FACTOR * p17 + 1500, Glicko2Consts.CONVERSION_FACTOR * p18
end

function Glicko2Utils.calculateNewRatingData(rating, ratingDeviation, sigma, ratingList, ratingDeviationList, scoreList, p19)
    assert(typeof(ratingList) == "table", "Invalid ratingList")
    assert(typeof(ratingDeviationList) == "table", "Invalid ratingDeviationList")
    assert(typeof(scoreList) == "table", "Invalid scoreList")
    assert(#ratingList == #ratingDeviationList, "Lengths of lists must be the same")
    assert(#ratingList == #scoreList, "Lengths of lists must be the same")
    assert(typeof(rating) == "number" and rating > 0, "Invalid rating")
    assert(typeof(ratingDeviation) == "number" and ratingDeviation > 0, "Invalid ratingDeviation")
    assert(typeof(sigma) == "number" and sigma > 0, "Invalid sigma")

    local v7, v14 = Glicko2Utils.convertToGlicko2Rating(rating, ratingDeviation)

    if #ratingList == 0 then
        local v15 = math.sqrt(v14 ^ 2 + sigma ^ 2)
        local _, v16 = Glicko2Utils.convertFromGlicko2Rating(v7, v15)

        return rating, v16, sigma
    end

    local list = {}
    local t1 = {}

    for i = 1, #ratingList do
        local v17 = ratingList[i]
        local v18 = ratingDeviationList[i]
        local v19, v20 = Glicko2Utils.convertToGlicko2Rating(v17, v18)

        table.insert(list, v19)
        table.insert(t1, v20)
    end

    p19 = p19 or Glicko2Consts.DEFAULT_TAU

    local v8 = Glicko2Utils.v(v7, list, t1)
    local v9 = Glicko2Utils.delta(v8, v7, list, t1, scoreList)
    local v10 = math.exp(MathUtils.regulaFalsi(function(p20)
        return Glicko2Utils.f(p20, v9, v8, v14, sigma, p19)
    end) / 2)
    local v11 = 1 / math.sqrt(1 / (v14 ^ 2 + v10 ^ 2) + 1 / v8)
    local n3 = 0

    for i = 1, #list do
        local v21 = list[i]
        local v22 = t1[i]
        local v23 = scoreList[i]

        n3 += Glicko2Utils.g(v22) * (v23 - Glicko2Utils.E(v7, v21, v22))
    end

    local v12 = v7 + v11 ^ 2 * n3
    local v13, v24 = Glicko2Utils.convertFromGlicko2Rating(v12, v11)

    return v13, v24, v10
end

return Glicko2Utils
