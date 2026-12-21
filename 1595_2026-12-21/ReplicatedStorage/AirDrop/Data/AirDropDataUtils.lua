local ReplicatedStorage = game:GetService("ReplicatedStorage")
local _allAirDropData = require(ReplicatedStorage.AirDrop.Data._allAirDropData)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local RewardDataUtils = require(ReplicatedStorage.RewardData.RewardDataUtils)
local AirDropDataUtils = {}

local function lerp(start, goal, alpha)
    return (goal - start) * alpha + start
end

function AirDropDataUtils.getProportionOfMaxAirDropScalingDurationDone(airDropType, p1)
    local DurationToGetMaxScaling = AirDropDataUtils.getAirDropTypeData(airDropType).DurationToGetMaxScaling

    p1 = math.min(p1, DurationToGetMaxScaling)

    return p1 / DurationToGetMaxScaling
end

function AirDropDataUtils.getCurrentGuardWaveData(airDropType, p2)
    local airDropTypeData = AirDropDataUtils.getAirDropTypeData(airDropType)
    local currentGuardWaveData = {}
    local proportionOfMaxAirDropScalingDurationDone = AirDropDataUtils.getProportionOfMaxAirDropScalingDurationDone(airDropType, p2)

    for key, value in airDropTypeData.BeginningData.GuardData do
        currentGuardWaveData[key] = (airDropTypeData.EndingData.GuardData[key] - value) * proportionOfMaxAirDropScalingDurationDone + value
    end

    return currentGuardWaveData
end

function AirDropDataUtils.getCurrentMoneyDropData(airDropType, p3)
    local airDropTypeData = AirDropDataUtils.getAirDropTypeData(airDropType)
    local proportionOfMaxAirDropScalingDurationDone = AirDropDataUtils.getProportionOfMaxAirDropScalingDurationDone(airDropType, p3)
    local currentMoneyDropData = {}

    for key, value in airDropTypeData.BeginningData.MoneyDropData do
        currentMoneyDropData[key] = (airDropTypeData.EndingData.MoneyDropData[key] - value) * proportionOfMaxAirDropScalingDurationDone + value
    end

    return currentMoneyDropData
end

function AirDropDataUtils.getAirDropTypeData(airDropType)
    return _allAirDropData[airDropType]
end

function AirDropDataUtils.getCurrentAirDropRarityProbabilities(airDropType, p4)
    local airDropTypeData = AirDropDataUtils.getAirDropTypeData(airDropType)
    local proportionOfMaxAirDropScalingDurationDone = AirDropDataUtils.getProportionOfMaxAirDropScalingDurationDone(airDropType, p4)
    local currentAirDropRarityProbabilities = {}

    for key, rarityProb in airDropTypeData.BeginningData.RarityProbs do
        local goal = airDropTypeData.EndingData.RarityProbs[key]

        assert(goal, "No ending probability")
        currentAirDropRarityProbabilities[key] = (goal - rarityProb) * proportionOfMaxAirDropScalingDurationDone + rarityProb
    end

    return currentAirDropRarityProbabilities
end

function AirDropDataUtils.getCurrentDataForAirDrop(airDropType, p5)
    local currentAirDropRarityProbabilities = AirDropDataUtils.getCurrentAirDropRarityProbabilities(airDropType, p5)
    local airDropTypeData = TableUtils.deepCopy(AirDropDataUtils.getAirDropTypeData(airDropType))

    airDropTypeData.RarityProbabilities = currentAirDropRarityProbabilities
    RewardDataUtils.addAbsoluteProbsToRewardDataFromRarityProbs(
        airDropTypeData.RewardData,
        airDropTypeData.RarityProbabilities
    )
    airDropTypeData.GuardData = AirDropDataUtils.getCurrentGuardWaveData(airDropType, p5)
    airDropTypeData.MoneyDropData = AirDropDataUtils.getCurrentMoneyDropData(airDropType, p5)

    return airDropTypeData
end

return AirDropDataUtils
