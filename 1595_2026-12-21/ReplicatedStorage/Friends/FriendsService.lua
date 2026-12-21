local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local FriendsConsts = require(ReplicatedStorage.Friends.FriendsConsts)
local Interval = require(ReplicatedStorage.Std.Interval)
local Signal = require(ReplicatedStorage.Std.Signal)
local FriendsService = {}

FriendsService.friendsUpdated = Signal.new()
FriendsService._cachedLocal = {}

function FriendsService.init()
    FriendsService.monitorPlayer(Players.LocalPlayer)
end

function FriendsService.monitorPlayer(player)
    Interval.every(FriendsConsts.FRIEND_UPDATE_INTERVAL):Connect(function()
        FriendsService.updateFriends(player)
    end)
    task.spawn(FriendsService.updateFriends, player)
    pcall(function()
        StarterGui:GetCore("PlayerFriendedEvent").Event:Connect(function(player2)
            local seen = FriendsService._cachedLocal[player.UserId]

            if seen and not seen[player2.UserId] then
                seen[player2.UserId] = true
                FriendsService.friendsUpdated:Fire()
            end
        end)
        StarterGui:GetCore("PlayerUnfriendedEvent").Event:Connect(function(player2)
            local v1 = FriendsService._cachedLocal[player.UserId]

            if v1 and v1[player2.UserId] then
                v1[player2.UserId] = nil
                FriendsService.friendsUpdated:Fire()
            end
        end)
    end)
end

function FriendsService.updateFriends(player)
    if player ~= Players.LocalPlayer then
        error("Not meant to update friends for other players")

        return
    end

    local seen = {}
    local ok, result = pcall(function()
        return Players:GetFriendsAsync(player.UserId)
    end)

    if not ok and FriendsService._cachedLocal[player.UserId] == nil then
        FriendsService._cachedLocal[player.UserId] = {}
    else
        while true do
            for _, v2 in result:GetCurrentPage() do
                seen[v2.Id] = true
            end

            if result.IsFinished then
                break
            end

            result:AdvanceToNextPageAsync()
        end

        FriendsService._cachedLocal[player.UserId] = seen
        FriendsService.friendsUpdated:Fire()
    end

    return FriendsService._cachedLocal[player.UserId]
end

function FriendsService.getIsFriendsWith(player, p2, p3)
    if not player then
        warn("No player")

        return false
    end

    if not FriendsService._cachedLocal[player.UserId] then
        if p3 then
            return false
        end

        FriendsService.updateFriends(player)
    end

    return FriendsService._cachedLocal[player.UserId][p2] == true
end

return FriendsService
