local RunService = game:GetService("RunService")
local LocalPlayer = game:GetService("Players").LocalPlayer
local CurrentCamera = workspace.CurrentCamera
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local CircleAction = require(ReplicatedStorage.Module.UI).CircleAction
local Radio = require(ReplicatedStorage.Game.Radio.Radio)
local RadioPlayer = require(ReplicatedStorage.Game.Radio.RadioPlayer)
local HomeItemSystem = require(ReplicatedStorage.Home.HomeItem.HomeItemSystem)
local HomeSystem = require(ReplicatedStorage.Home.HomeSystem)
local Time = require(ReplicatedStorage.Module.Time)
local RadioConsts = require(script.RadioConsts)
local t1 = {}

t1.__index = t1

function t1.new(p1)
    local self = {}

    setmetatable(self, t1)

    local _obj = p1._obj

    self._obj = _obj
    self._maid = Maid.new()

    local maid = Maid.new()

    local function action(p2, p3)
        if not p3 then
            return false
        end

        Radio.Open()
        maid.listenOnClose = Radio.Window:GetOnClosedSignal():Connect(function()
            maid:Destroy()
        end)
        maid.listenOnSongStarted = RadioPlayer.OnSongStarted:Connect(function(p4)
            _obj:FindFirstChild(RadioConsts.PLAY_REMOTE_NAME):FireServer(p4)
        end)
        p2.Enabled = false

        return true
    end

    local function preUpdateFun(p5)
        local enabled = not Radio.IsOpen() and not HomeItemSystem.isCustomizing()
        local v1 = HomeSystem.queryCurrentStandingHome()

        if not v1 then
            enabled = false
        end

        local Home = p1:GetHome()

        if Home ~= v1 or not Home:HasPermissionToEdit(LocalPlayer) then
            enabled = false
        end

        p5.Enabled = enabled
    end

    self._maid:GiveTask(RxInstanceUtils.observeOneChildNamed(_obj, "Radio", function(part, maid)
        local t2 = {
            Name = "Open Radio",
            Timed = false,
            Dist = 10,
            PreUpdatePeriod = 0.1,
            Part = part,
            Callback = action,
            PreUpdateFun = preUpdateFun
        }

        CircleAction.Add(t2, part)
        maid:GiveTask(function()
            CircleAction.Remove(part)
        end)
    end))

    local n1 = 0
    local n2 = 0

    local function updateCameraFov()
        if not RadioPlayer.CurrentSound then
            return
        end

        local PlaybackLoudness = RadioPlayer.CurrentSound.PlaybackLoudness

        if PlaybackLoudness ~= PlaybackLoudness then
            PlaybackLoudness = 0
        end

        if n2 ~= n2 then
            n2 = 0
        end

        if n1 ~= n1 then
            n1 = 0
        end

        if n2 > 999 then
            n2 = 0
        end

        if n1 > 999 then
            n1 = 0
        end

        if n2 < -999 then
            n2 = 0
        end

        if n1 < -999 then
            n1 = 0
        end

        n1 = n1 * 0.86 + PlaybackLoudness * 0.14

        local v2 = math.tanh((PlaybackLoudness - n1) / 150)

        n2 = n2 * 0.97 + v2 * 0.030000000000000027

        local v3 = n2

        if v3 < -1 then
            v3 = -1
        end

        if v3 > 1 then
            v3 = 1
        end

        if v3 ~= v3 then
            v3 = 0
        end

        CurrentCamera.FieldOfView = v3 * 10 + 70
    end

    local function playId(p6)
        local v4 = Time.GetNowSync() - self:GetStartedAt()

        RadioPlayer.PlayRandomSongAfter = false
        RadioPlayer.PlayId(p6, v4, false)
        self._maid.updateFov = RunService.Heartbeat:Connect(updateCameraFov)
    end

    self._maid:GiveTask(self._obj:GetAttributeChangedSignal(RadioConsts.SONG_ID_ATTR_NAME):Connect(function()
        local v5 = HomeSystem.queryCurrentStandingHome()

        if p1:GetHome() == v5 then
            local SongId = self:GetSongId()

            if SongId then
                local v6 = Time.GetNowSync() - self:GetStartedAt()

                RadioPlayer.PlayRandomSongAfter = false
                RadioPlayer.PlayId(SongId, v6, false)
                self._maid.updateFov = RunService.Heartbeat:Connect(updateCameraFov)
            else
                RadioPlayer.Stop()
                self._maid.updateFov = nil
            end
        end
    end))
    self._maid:GiveTask(HomeSystem.onEntered:Connect(function(p7)
        if p1:GetHome() == p7 then
            local SongId = self:GetSongId()

            if SongId then
                local v7 = Time.GetNowSync() - self:GetStartedAt()

                RadioPlayer.PlayRandomSongAfter = false
                RadioPlayer.PlayId(SongId, v7, false)
                self._maid.updateFov = RunService.Heartbeat:Connect(updateCameraFov)
            end
        end
    end))
    self._maid:GiveTask(HomeSystem.onExited:Connect(function(p8)
        if p1:GetHome() == p8 then
            local SongId = self:GetSongId()

            if SongId and RadioPlayer.CurrentSoundId == SongId then
                RadioPlayer.Stop()
                self._maid.updateFov = nil
            end
        end
    end))

    return self
end

function t1.GetSongId(self)
    return self._obj:GetAttribute(RadioConsts.SONG_ID_ATTR_NAME)
end

function t1.GetStartedAt(self)
    return self._obj:GetAttribute(RadioConsts.STARTED_AT_ATTR_NAME)
end

function t1.Destroy(self)
    local _maid = self._maid

    assert(_maid ~= nil)
    self._maid = nil
    _maid:Destroy()
end

local VIPRadio = {}

function VIPRadio.setup(p12)
    local radio = t1.new(p12)

    p12._maid:GiveTask(radio)
    p12._radio = radio
end

return VIPRadio
