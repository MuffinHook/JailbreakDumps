local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GamepassSystem = require(ReplicatedStorage.Gamepass.GamepassSystem)
local GamepassUtils = require(ReplicatedStorage.Gamepass.GamepassUtils)
local Settings = require(ReplicatedStorage.Resource.Settings)
local RadioUtils = {}

function RadioUtils.HasSteroGamepass()
    return GamepassSystem.DoesPlayerOwn(GamepassUtils.EnumGamepass.Stereo)
end

function RadioUtils.CheckOrPromptStereoGamepass()
    local v1 = RadioUtils.HasSteroGamepass()

    if not v1 then
        GamepassUtils.PromptPurchase(Settings.Gamepass.Stereo)
    end

    return v1
end

return RadioUtils
