local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SeasonConsts = require(ReplicatedStorage.Game.Season.SeasonConsts)
local LevelConsts = require(script.Parent.LevelConsts)
local LevelUtils = {}

function LevelUtils.getLevelValue(instance)
    assert(instance ~= nil)

    return instance:FindFirstChild(LevelConsts.LEVEL_VALUE_NAME)
end

function LevelUtils.yieldLevelValue(instance)
    assert(instance ~= nil)

    return instance:WaitForChild(LevelConsts.LEVEL_VALUE_NAME)
end

function LevelUtils.yieldLevel(instance)
    assert(instance ~= nil)

    return LevelUtils.yieldLevelValue(instance).Value
end

function LevelUtils.getLevel(instance)
    local levelValue = LevelUtils.getLevelValue(instance)

    if levelValue then
        return levelValue.Value
    end
end

function LevelUtils.getExpValue(instance)
    assert(instance ~= nil)

    return instance:FindFirstChild(LevelConsts.EXP_VALUE_NAME)
end

function LevelUtils.yieldExpValue(instance)
    assert(instance ~= nil)

    return instance:WaitForChild(LevelConsts.EXP_VALUE_NAME)
end

function LevelUtils.yieldExp(instance)
    assert(instance ~= nil)

    return LevelUtils.yieldExpValue(instance).Value
end

function LevelUtils.getExp(instance)
    local expValue = LevelUtils.getExpValue(instance)

    if expValue then
        return expValue.Value
    end
end

function LevelUtils.yieldTotalExp(instance)
    local v2 = LevelUtils.yieldLevel(instance)

    return LevelUtils.calculateExpOfLevel(v2) + LevelUtils.yieldExp(instance)
end

local function getTotalExpAtLevel(p1: number, p2: number, p3: number, p4: number)
    local v3 = if p4 == 1 then p2 / p3 else p2 * (1 - p4) / (1 - p4 ^ p3)
    local v4 = if p4 == 1 then v3 * p1 else v3 * (1 - p4 ^ p1) / (1 - p4)
    local totalExpAtLevel = math.floor(v4)

    if v4 - totalExpAtLevel >= 0.5 then
        totalExpAtLevel += 1
    end

    return totalExpAtLevel
end

local v1 = LevelConsts.EFFICIENCY * (LevelConsts.AVG_EXP_PER_CONTRACT * LevelConsts.CONTRACTS_PER_DAY * LevelConsts.TOTAL_DAYS + LevelConsts.MAX_DAILY_EXP * LevelConsts.TOTAL_DAYS)
local CURVE_K = LevelConsts.CURVE_K

function LevelUtils.calculateExpNextLevel(p5)
    return LevelUtils.calculateExpOfLevel(p5 + 1) - LevelUtils.calculateExpOfLevel(p5)
end

function LevelUtils.calculateExpOfLevel(p6)
    if p6 <= 0 then
        return 0
    end

    local v5 = p6 - 1
    local v6 = SeasonConsts.MAX_REWARD_LEVEL - 1
    local v7 = if CURVE_K == 1 then v1 / v6 else v1 * (1 - CURVE_K) / (1 - CURVE_K ^ v6)
    local v8 = if CURVE_K == 1 then v7 * v5 else v7 * (1 - CURVE_K ^ v5) / (1 - CURVE_K)
    local expOfLevel = math.floor(v8)

    if v8 - expOfLevel >= 0.5 then
        expOfLevel += 1
    end

    return expOfLevel
end

function LevelUtils.calculateLevelFromExp(exp)
    local n1 = 1
    local n2 = 0

    while true do
        n1 += 1

        local expOfLevel = LevelUtils.calculateExpOfLevel(n1)

        if exp < expOfLevel then
            break
        end

        n2 = expOfLevel
    end

    n1 -= 1
    exp -= n2

    return n1, exp
end

return LevelUtils
