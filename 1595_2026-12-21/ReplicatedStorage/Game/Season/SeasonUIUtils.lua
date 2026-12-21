local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local Notification = require(ReplicatedStorage.Game.Notification)
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local Audio = require(ReplicatedStorage.Std.Audio)
local SeasonUtils = require(ReplicatedStorage.Game.Season.SeasonUtils)
local SeasonConsts = require(ReplicatedStorage.Game.Season.SeasonConsts)
local SeasonUIUtils = {}

function SeasonUIUtils.hookGiftContainer(p1, maid)
    local function clearInputs()
        p1.ContainerIcon.Icon.Image = ""
        p1.ContainerPlayerName.Text = ""
    end

    p1.ContainerIcon.Icon.Image = ""
    p1.ContainerPlayerName.Text = ""
    maid:GiveTask(LocalPlayer:FindFirstChild(SeasonConsts.PLAYER_SEASON_PASS_GIFT_VALUES_FOLDER_NAME):FindFirstChild(SeasonConsts.PLAYER_ALLOWED_TO_ATTEMPT_SEASON_PASS_GIFT_FLAG_NAME).Changed:Connect(function(visible)
        p1.Visible = visible

        return true
    end))
    maid:GiveTask(p1.PurchaseButton.MouseButton1Down:Connect(function()
        if not RunUtils.isStudio() and SeasonUtils.getRemainingTime() < 0 then
            Notification.new({
                Text = "Season is over! Wait until next season."
            })

            return
        end

        Audio.ObjectLocal(LocalPlayer.PlayerGui, 6105461542)
        assert(Settings.getFirstProductByType("SeasonPass") ~= nil)

        local seasonPassGiftAttemptRemote = ReplicatedStorage:FindFirstChild(SeasonConsts.SEASON_PASS_GIFT_ATTEMPT_REMOTE_NAME)
        local Text = p1.ContainerPlayerName.Text

        if #Text == 0 then
            return
        end

        seasonPassGiftAttemptRemote:FireServer((Players:GetUserIdFromNameAsync(Text)))
        p1.ContainerIcon.Icon.Image = ""
        p1.ContainerPlayerName.Text = ""
    end))

    local n1 = 0

    maid:GiveTask(p1.ContainerPlayerName:GetPropertyChangedSignal("Text"):Connect(function()
        n1 += 1

        local v1 = n1
        local Text = p1.ContainerPlayerName.Text
        local v2
        local success = pcall(function()
            v2 = Players:GetUserIdFromNameAsync(Text)
        end)
        local UserThumbnail

        if success then
            UserThumbnail, success = Players:GetUserThumbnailAsync(
                v2,
                Enum.ThumbnailType.AvatarBust,
                Enum.ThumbnailSize.Size180x180
            )
        end

        if v1 ~= n1 then
            return false
        end

        p1.ContainerIcon.Icon.Image = success and UserThumbnail or ""
    end))
end

return SeasonUIUtils
