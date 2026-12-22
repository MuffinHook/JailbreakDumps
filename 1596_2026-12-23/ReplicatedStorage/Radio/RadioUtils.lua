local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RadioConsts = require(ReplicatedStorage.Radio.RadioConsts)
local RadioUtils = {}

function RadioUtils.isValidAssetId(p1)
    return typeof(p1) == "number" and p1 >= 1 and p1 <= RadioConsts.MAX_ASSET_ID and p1 == math.floor(p1)
end

function RadioUtils.isFiniteNumber(number)
    return typeof(number) == "number" and number == number and number > (-1/0) and number < (1/0)
end

function RadioUtils.toAssetUri(assetId)
    return ("rbxassetid://%d"):format(assetId)
end

return RadioUtils
