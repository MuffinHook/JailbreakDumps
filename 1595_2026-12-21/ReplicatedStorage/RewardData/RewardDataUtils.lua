local RewardDataUtils = {}

function RewardDataUtils.addAbsoluteProbsToRewardDataFromRarityProbs(p1, p2)
    RewardDataUtils.validateRewardData(p1, p2)

    local t1 = {}

    for _, value in p1 do
        if not t1[value.RarityId] then
            t1[value.RarityId] = 0
        end

        t1[value.RarityId] += 1
    end

    local t2 = {}

    for key, value in p2 do
        if t1[key] then
            t2[key] = value / t1[key]
        end
    end

    for _, value in p1 do
        value.AbsoluteProbability = t2[value.RarityId]
    end
end

function RewardDataUtils.validateRewardData(p3, p4)
    local t3 = {}

    for _, value in p3 do
        if not t3[value.RarityId] then
            t3[value.RarityId] = 0
        end

        t3[value.RarityId] += 1
    end

    local t4 = {}
    local n1 = 0

    for key, value in p4 do
        assert(value >= 0 and value <= 100, "Invalid rarity probability")

        if value ~= 0 and not t3[key] then
            error("No items of rarity exist: " .. key)
        end

        if t3[key] and value == 0 then
            warn("Items of rarity " .. key .. " exist but that rarity has 0 probability")
        end

        if t3[key] then
            t4[key] = value / t3[key]
            n1 += value
        end
    end

    if math.abs(n1 - 100) > 0.0001 then
        error("Invalid total rarity probabilities: " .. n1)
    end

    for _, value in p3 do
        local v1 = t4[value.RarityId]
        local RarityId = value.RarityId

        if not v1 then
            error("No probability for rarity: " .. RarityId)
        elseif v1 == 0 then
            warn("Rarity has 0 probability but a reward with given rarity exists: " .. RarityId)
        end
    end
end

return RewardDataUtils
