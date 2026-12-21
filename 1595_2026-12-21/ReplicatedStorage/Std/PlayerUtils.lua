local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
local Maid = require(ReplicatedStorage.Std.Maid)
local Promise = require(script.Parent.Promise)
local PlayerUtils = {}
local t1 = {}

function PlayerUtils.promiseNameFromUserId(userId)
    if userId < 0 then
        return Promise.resolve("[USERNAME]")
    end

    if t1[userId] then
        return Promise.resolve(t1[userId])
    end

    return Promise.new(function(resolve)
        local Name = Players:GetNameFromUserIdAsync(userId)

        t1[userId] = Name
        resolve(Name)
    end)
end

function PlayerUtils.promiseUserIdFromName(username)
    return Promise.new(function(resolve, _, onCancel)
        local UserId = Players:GetUserIdFromNameAsync(username)

        if not onCancel() then
            resolve(UserId)
        end
    end)
end

function PlayerUtils.promiseUserThumbnail(p2, p3, p4)
    assert(p2 ~= nil)
    assert(p3 ~= nil)
    assert(p4 ~= nil)

    return Promise.new(function(resolve, reject, _)
        local UserThumbnail, UserThumbnail2 = Players:GetUserThumbnailAsync(p2, p3, p4)

        if UserThumbnail2 then
            resolve(UserThumbnail)
        else
            reject()
        end
    end)
end

function PlayerUtils.getHeadShot(p6: number)
    return `rbxthumb://type=AvatarHeadShot&id={p6}&w=180&h=180`
end

local maid = Maid.new()

function PlayerUtils.getPlayerMaid(player)
    assert(player.Parent == Players, "player must be a Player")

    local v1 = maid[player]

    if not v1 then
        maid[player] = Maid.new()
        v1 = maid[player]
    end

    local maid2 = Maid.new()

    v1:GiveTask(maid2)

    return maid2
end

local function playerRemoving(player)
    maid[player] = nil
end

Players.PlayerRemoving:Connect(playerRemoving)

function PlayerUtils.observePlayerAdded(callback: (...any) -> ...any)
    local maid = Maid.new()
    local t2 = {}

    local function onPlayerAdded(player)
        t2[player] = Maid.new()
        callback(player, t2[player])
    end

    local function onPlayerRemoving(player)
        local v2 = t2[player]

        if v2 then
            t2[player] = nil
            v2:DoCleaning()
        end
    end

    maid:GiveTask(function()
        for key, _ in pairs(t2) do
            local v3 = t2[key]

            if v3 then
                t2[key] = nil
                v3:DoCleaning()
            end
        end
    end)

    for _, player in Players:GetPlayers() do
        task.spawn(onPlayerAdded, player)
    end

    maid:GiveTask(Players.PlayerAdded:Connect(onPlayerAdded))
    maid:GiveTask(Players.PlayerRemoving:Connect(onPlayerRemoving))

    return maid
end

return PlayerUtils
