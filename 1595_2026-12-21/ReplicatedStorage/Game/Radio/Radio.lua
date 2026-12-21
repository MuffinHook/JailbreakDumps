local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Window = require(ReplicatedStorage.Module.Window.Window)
local GameUtil = require(ReplicatedStorage.Game.GameUtil)
local ActionButtonService = require(ReplicatedStorage.ActionButton.ActionButtonService)
local RadioUI = require(script.Parent.RadioUI)
local RadioPlayer = require(script.Parent.RadioPlayer)
local Radio = {}

function Radio.Init()
    local RadioGui = ReplicatedStorage.StarterGui:FindFirstChild("RadioGui")

    RadioGui.Parent = LocalPlayer.PlayerGui
    Radio.Gui = RadioGui
    Radio.Window = Window.new()

    local radioUI

    Radio.Window:GetOnOpenedSignal():Connect(function()
        radioUI = RadioUI.new(Radio.Gui)
        radioUI.Maid:GiveTask(radioUI.Gui.Container.Close.MouseButton1Down:Connect(function()
            Radio.Close()
        end))
        radioUI.Maid:GiveTask(ActionButtonService.pushHide())
    end)
    Radio.Window:GetOnClosedSignal():Connect(function()
        radioUI:Destroy()
        radioUI = nil
    end)

    if Radio.Gui.Enabled then
        Radio.Window:Open()
    end

    RadioPlayer.OnSongEnded:Connect(function()
        if RadioPlayer.PlayRandomSongAfter then
            RadioPlayer.PlayRandomSong()

            if radioUI ~= nil then
                radioUI:UpdatePlayButton()
            end
        end
    end)
    GameUtil.getCenterWindowGroup():Add(Radio.Window)
end

function Radio.Open()
    return Radio.Window:Open()
end

function Radio.Close()
    return Radio.Window:Close()
end

function Radio.IsOpen()
    return Radio.Window:IsOpen()
end

function Radio.Toggle()
    if Radio.IsOpen() then
        Radio.Close()
    else
        Radio.Open()
    end
end

return Radio
