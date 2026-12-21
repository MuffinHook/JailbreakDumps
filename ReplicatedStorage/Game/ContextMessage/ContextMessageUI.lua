local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Signal = require(ReplicatedStorage.Std.Signal)
local Audio = require(ReplicatedStorage.Std.Audio)
local WorldMarkerSystem = require(ReplicatedStorage.Game.WorldMarker.WorldMarkerSystem)
local WorldMarker = require(ReplicatedStorage.Game.WorldMarker.WorldMarker)
local WorldMarkerGroup = require(ReplicatedStorage.Game.WorldMarker.WorldMarkerGroup)
local ContextMessageUI = {}

ContextMessageUI._maid = nil
ContextMessageUI.onCloseClicked = Signal.new()

function ContextMessageUI.init()
    local ContextMessageGui = ReplicatedStorage.StarterGui:FindFirstChild("ContextMessageGui")

    ContextMessageGui.Parent = LocalPlayer.PlayerGui
    ContextMessageUI.gui = ContextMessageGui

    local worldMarkerGroup = WorldMarkerGroup.new()

    worldMarkerGroup:SetEnabled(false)
    ContextMessageUI._worldMarkerGroup = worldMarkerGroup

    local worldMarker = WorldMarker.new()

    worldMarker:SetScreenGui(WorldMarkerSystem.gui)
    worldMarker:SetIcon(5920742944)
    worldMarker.FrameInner.ImageColor3 = Color3.fromRGB(255, 203, 70)
    worldMarkerGroup:Add(worldMarker)
    WorldMarkerSystem.addGroup(worldMarkerGroup)
    ContextMessageUI._worldMarker = worldMarker
end

function ContextMessageUI.open()
    assert(ContextMessageUI._maid == nil)

    local maid = Maid.new()

    ContextMessageUI._maid = maid

    local gui = ContextMessageUI.gui

    gui.Enabled = true
    maid:GiveTask(function()
        gui.Enabled = false
    end)
    maid:GiveTask(function()
        ContextMessageUI.setWorldMarkerEnabled(false)
    end)
    maid:GiveTask(gui.Container.Close.MouseButton1Down:Connect(function()
        ContextMessageUI.onCloseClicked:Fire()
        ContextMessageUI.close()
    end))
end

function ContextMessageUI.close()
    assert(ContextMessageUI._maid ~= nil)

    local _maid = ContextMessageUI._maid

    ContextMessageUI._maid = nil
    _maid:Destroy()
end

function ContextMessageUI.setMessage(text)
    local gui = ContextMessageUI.gui

    gui.Container.Container.Message.Text = text
    Audio.ObjectLocal(gui, 131184732929614)
end

function ContextMessageUI.setWorldMarkerEnabled(worldMarkerEnabled)
    ContextMessageUI._worldMarkerGroup:SetEnabled(worldMarkerEnabled)
end

function ContextMessageUI.setWorldMarkerPosition(worldMarkerPosition)
    ContextMessageUI._worldMarker:SetPosition(worldMarkerPosition)
end

function ContextMessageUI.setWorldMarkerSizes(worldMarkerSizes)
    ContextMessageUI._worldMarker:SetSizes(worldMarkerSizes)
end

function ContextMessageUI.isOpen()
    return ContextMessageUI._maid ~= nil
end

return ContextMessageUI
