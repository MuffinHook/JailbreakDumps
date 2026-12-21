local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local RadioConfig = require(script.Parent.RadioConfig)
local RadioList = require(script.Parent.RadioList)
local RadioPlayer = require(script.Parent.RadioPlayer)
local RadioUtils = require(script.Parent.RadioUtils)
local Slider = require(script.Parent.Slider)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local RadioUI = {}

RadioUI.__index = RadioUI

function RadioUI.new(gui)
    assert(gui)

    local self = {}

    setmetatable(self, RadioUI)
    self.Gui = gui
    self.Maid = Maid.new()
    self:ConnectPlayer()
    self:ConnectStations()
    self.Gui.Enabled = true

    return self
end

function RadioUI.ConnectPlayer(self)
    local Player = self.Gui.Container.Player
    local Toggle = Player.Left.Toggle
    local TextBox = Player.Left.SongId.TextBox

    self.Maid:GiveTask(TextBox:GetPropertyChangedSignal("Text"):Connect(function()
        if TextBox.Text:find("%D+") then
            TextBox.Text = TextBox.Text:gsub("%D+", "")
        end
    end))
    self.Maid:GiveTask(Toggle.MouseButton1Down:Connect(function()
        if RadioPlayer.IsPlaying() then
            self:StopSong()
        else
            self:PlayCustomSong()
        end
    end))
    self.Maid:GiveTask(RadioPlayer.OnSongStarted:Connect(function()
        self:UpdatePlayButton()
    end))
    self.Maid:GiveTask(RadioPlayer.OnSongStopped:Connect(function()
        self:UpdatePlayButton()
    end))
    self.Maid:GiveTask(RadioPlayer.OnSongEnded:Connect(function()
        self:UpdatePlayButton()
    end))

    local slider = Slider.new(Player.Right.SliderBass)

    self.Maid:GiveTask(slider)
    slider.OnValueChanged:Connect(function(bass)
        RadioConfig.Bass = bass
        RadioPlayer.SetBass(bass)
    end)
    slider:SetValue(RadioConfig.Bass)

    local slider2 = Slider.new(Player.Right.SliderVolume)

    slider2.OnValueChanged:Connect(function(volume)
        RadioConfig.Volume = volume
        RadioPlayer.SetVolume(volume)
    end)
    slider2:SetValue(RadioConfig.Volume)
    self.Maid:GiveTask(slider2)
end

function RadioUI.ConnectStations(self)
    local ContainerStations = self.Gui.Container.Stations.ContainerStations

    for _, child in ipairs(ContainerStations:GetChildren()) do
        if child:IsA("Frame") then
            self.Maid:GiveTask(child.Button.MouseButton1Down:Connect(function()
                RadioConfig.Playlist = child.Name
                RadioPlayer.PlayRandomSongAfter = true
                RadioPlayer.PlayRandomSong()
                self:OpenSidebar(RadioConfig.Playlist)
            end))
        end
    end

    if RadioConfig.Playlist then
        self:OpenSidebar(RadioConfig.Playlist)
    end
end

function RadioUI.OpenSidebar(self, playlist)
    if self.mRadioList ~= nil then
        self.mRadioList:Destroy()
        self.mRadioList = nil
    end

    self.mRadioList = RadioList.new(self.Gui)
    self.mRadioList:Populate(RadioPlayer.GetPlaylist(playlist))
    self.mRadioList.Maid:GiveTask(self.mRadioList.OnRefreshRequested:Connect(function()
        self:OpenSidebar(playlist)
    end))
end

function RadioUI.StopSong(_)
    RadioPlayer.Stop()
end

function RadioUI.PlayCustomSong(self)
    local num = tonumber(self.Gui.Container.Player.Left.SongId.TextBox.Text)

    if num == nil and RadioConfig.Playlist ~= nil then
        RadioPlayer.PlayRandomSongAfter = true
        RadioPlayer.PlayRandomSong()

        return
    end

    assert(num)

    if not RadioUtils.CheckOrPromptStereoGamepass() then
        return false
    end

    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

    RadioPlayer.PlayRandomSongAfter = true
    RadioPlayer.PlayId(
        num,
        nil,
        RadioPlayer.IsPlayingThirdPerson() or LocalVehiclePacket ~= nil and not LocalVehiclePacket.Passenger
    )
end

function RadioUI.UpdatePlayButton(self)
    self.Gui.Container.Player.Left.Toggle.TextLabel.Text = if RadioPlayer.IsPlaying() then "PAUSE" else "PLAY"
end

function RadioUI.Destroy(self)
    self.Gui.Enabled = false
    self.Gui = nil

    if self.mRadioList then
        self.mRadioList:Destroy()
        self.mRadioList = nil
    end

    self.Maid:Destroy()
    self.Maid = nil
end

return RadioUI
