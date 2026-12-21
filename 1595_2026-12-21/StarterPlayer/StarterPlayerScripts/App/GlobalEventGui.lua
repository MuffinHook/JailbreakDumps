local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TypeWriteLabel = require(ReplicatedStorage.Game.TypeWriteLabel)
local Audio = require(ReplicatedStorage.Std.Audio)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
require(ReplicatedStorage.Std.Signal)
local GlobalEventGui = ReplicatedStorage.App.Res:FindFirstChild("GlobalEventGui")

GlobalEventGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local Bio = GlobalEventGui:WaitForChild("DialogueContainer"):WaitForChild("Bio")
local DialogueContainer = GlobalEventGui:FindFirstChild("DialogueContainer")
local Sound = Instance.new("Sound")

Sound.SoundId = "rbxassetid://215658476"
Sound.Parent = DialogueContainer

local function ThumbnailBust(p1)
    return ("https://www.roblox.com/bust-thumbnail/image?width=420&height=420&format=png&userId=%d"):format(p1)
end

local v1 = false
local t1 = {}

local function ProcessQueue()
    if #t1 > 0 then
        v1 = true

        local v2 = table.remove(t1, 1)

        GlobalEventGui.Enabled = true
        Hook(v2)
    else
        v1 = false
        GlobalEventGui.Enabled = false
    end
end

function Hook(player)
    Audio.ObjectLocal(GlobalEventGui, 4838933194, {
        Volume = 0.3,
        TimePosition = 0.15
    })

    local UserId = player.UserId

    if typeof(UserId) == "number" then
        local v3 = UserId

        UserId = ("https://www.roblox.com/bust-thumbnail/image?width=420&height=420&format=png&userId=%d"):format(v3)
    end

    DialogueContainer.Icon.Icon.Image = UserId
    TypeWriteLabel(player.Text, Bio, 18, function(p2)
        if p2 % 2 == 0 then
            Sound:Play()
        end
    end)
    task.wait(utf8.len(player.Text) / 18)
    task.wait(player.Duration)

    if #t1 > 0 then
        v1 = true

        local v4 = table.remove(t1, 1)

        GlobalEventGui.Enabled = true
        Hook(v4)
    else
        v1 = false
        GlobalEventGui.Enabled = false
    end
end

RxInstanceUtils.observeOneChildNamed(ReplicatedStorage, "GlobalEventRemote", function(globalEventRemote)
    globalEventRemote.OnClientEvent:Connect(function(userId, text, duration)
        local t2 = {
            UserId = userId,
            Text = text,
            Duration = duration
        }

        table.insert(t1, t2)

        if v1 == false then
            if #t1 > 0 then
                v1 = true

                local v5 = table.remove(t1, 1)

                GlobalEventGui.Enabled = true
                Hook(v5)
            else
                v1 = false
                GlobalEventGui.Enabled = false
            end
        end
    end)
end)
