local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EnvironmentConsts = require(ReplicatedStorage.Environment.EnvironmentConsts)
local EnvironmentUtils = {}

function EnvironmentUtils.setTimeOfDay(timeOfDay)
    Lighting:SetAttribute(EnvironmentConsts.TIME_OF_DAY_ATTR_NAME, timeOfDay)

    return true
end

function EnvironmentUtils.getTimeOfDay()
    return Lighting:GetAttribute(EnvironmentConsts.TIME_OF_DAY_ATTR_NAME)
end

function EnvironmentUtils.getTimeOfDayChangedSignal()
    return Lighting:GetAttributeChangedSignal(EnvironmentConsts.TIME_OF_DAY_ATTR_NAME)
end

function EnvironmentUtils.setPrecipitation(precipitation)
    Lighting:SetAttribute(EnvironmentConsts.PRECIPITATION_ATTR_NAME, precipitation)

    return true
end

function EnvironmentUtils.getPrecipitation()
    return Lighting:GetAttribute(EnvironmentConsts.PRECIPITATION_ATTR_NAME)
end

function EnvironmentUtils.getPrecipitationChangedSignal()
    return Lighting:GetAttributeChangedSignal(EnvironmentConsts.PRECIPITATION_ATTR_NAME)
end

return EnvironmentUtils
