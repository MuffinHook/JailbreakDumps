local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Promise = require(ReplicatedStorage.Std.Promise)
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local PrivateServerUtils = require(ReplicatedStorage.PrivateServer.PrivateServerUtils)
local Settings = require(ReplicatedStorage.Resource.Settings)
local TeamShared = {}

function TeamShared.promiseIsTeamSwitchingEnabled()
    if not RunUtils.isMainWorld() then
        return Promise.resolve(false)
    end

    return PrivateServerUtils.promiseGetIsBattleServer():andThen(function(p1)
        return not p1
    end)
end

function TeamShared.isTeamSwitchingEnabled()
    local v1, v2 = TeamShared.promiseIsTeamSwitchingEnabled():await()

    return v1 and v2
end

function TeamShared.isTeamFull(full)
    local n1 = 0
    local n2 = 0
    local Players2 = Players:GetPlayers()

    for _, player in Players2 do
        local ChoosingTeam = player:FindFirstChild("ChoosingTeam")

        if ChoosingTeam and (not ChoosingTeam or not ChoosingTeam.Value) then
            local Team = player.Team and player.Team.Name

            if Team == "Police" then
                n2 += 1
            elseif Team == "Prisoner" or Team == "Criminal" then
                n1 += 1
            end
        end
    end

    local VipOwnerId = ReplicatedStorage:FindFirstChild("VipOwnerId")

    if not RunUtils.isStudio() and not VipOwnerId then
        if full ~= Settings.EnumTeam.Prisoner and full ~= Settings.EnumTeam.Criminal then
            return false
        end

        if math.max(math.ceil(#Players2 * 0.8), 1) <= n1 then
            return true
        end
    end

    return false
end

return TeamShared
