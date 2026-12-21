local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local Settings = require(ReplicatedStorage.Resource.Settings)
local DonutExchangerUtils = {}

function DonutExchangerUtils.canInteract(p1)
    if RunUtils.isStudio() then
        return true
    end

    if PlayerUtils.getTeamId(p1) ~= Settings.EnumTeam.Prisoner then
        return false
    end

    return true
end

return DonutExchangerUtils
