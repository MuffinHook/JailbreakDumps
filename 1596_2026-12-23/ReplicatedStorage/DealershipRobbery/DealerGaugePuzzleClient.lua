local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local DealershipRobberyConsts = require(ReplicatedStorage.DealershipRobbery.DealershipRobberyConsts)
local DealershipRobberyUtils = require(ReplicatedStorage.DealershipRobbery.DealershipRobberyUtils)
local DoorUtils = require(ReplicatedStorage.Door2.DoorUtils)
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local UI = require(ReplicatedStorage.Module.UI)
local Settings = require(ReplicatedStorage.Resource.Settings)
local RobberyConsts = require(ReplicatedStorage.Robbery.RobberyConsts)
local RobberyUtils = require(ReplicatedStorage.Robbery.RobberyUtils)
local Audio = require(ReplicatedStorage.Std.Audio)
local Maid = require(ReplicatedStorage.Std.Maid)
local LocalPlayer = Players.LocalPlayer
local color = Color3.fromRGB(70, 255, 120)
local color2 = Color3.new(1, 0, 0)
local DealerGaugePuzzleClient = {}

DealerGaugePuzzleClient.__index = DealerGaugePuzzleClient

function DealerGaugePuzzleClient.new(obj)
    local self = setmetatable({}, DealerGaugePuzzleClient)

    self.obj = obj
    self._maid = Maid.new()

    local GaugePuzzle = obj.GaugePuzzle

    self._gaugePuzzle = GaugePuzzle
    self._bottomDoor = GaugePuzzle.PuzzleDoors.BottomDoor
    self:_setupDoorPrompt(self._bottomDoor:FindFirstChild("Prompt", true))

    for _, gaugeBar in DealershipRobberyUtils.getGaugeBars(GaugePuzzle) do
        self:_setupBar(gaugeBar)
    end

    return self
end

function DealerGaugePuzzleClient:_canLocalUse()
    return RobberyUtils.getStatus(self.obj) == RobberyConsts.ENUM_STATUS.STARTED
        and PlayerUtils.getTeamId(LocalPlayer) == Settings.EnumTeam.Criminal
        and DealershipRobberyUtils.getIsPlayerInRobbery(self.obj, LocalPlayer)
end

function DealerGaugePuzzleClient:_areDoorsOpen()
    return DoorUtils.getOpen(self._bottomDoor) == true
end

function DealerGaugePuzzleClient:_setupDoorPrompt(attachment)
    local _gaugePuzzle = self._gaugePuzzle
    local _bottomDoor = self._bottomDoor
    local t1 = {
        Name = "Open Panel",
        Timed = false,
        PreUpdatePeriod = 0.25,
        Attachment = attachment,
        ValidRoot = _bottomDoor,
        Dist = DealershipRobberyConsts.GAUGE_PROMPT_DIST,
        HintDist = DealershipRobberyConsts.GAUGE_PROMPT_DIST + 20,
        Callback = function(_, p5)
            if not p5 then
                return
            end

            local gaugeDoorOpenRemote = _gaugePuzzle:FindFirstChild(DealershipRobberyConsts.GAUGE_DOOR_OPEN_REMOTE_NAME)

            if gaugeDoorOpenRemote then
                gaugeDoorOpenRemote:FireServer()
            end

            return true
        end
    }

    function t1.PreUpdateFun()
        t1.Enabled = self:_canLocalUse() and not DoorUtils.getOpen(_bottomDoor)
    end

    self._maid:GiveTask(UI.CircleAction.Add(t1, attachment))
    t1.Enabled = self:_canLocalUse() and not DoorUtils.getOpen(_bottomDoor)
end

function DealerGaugePuzzleClient:_setupBar(validRoot)
    local _gaugePuzzle = self._gaugePuzzle
    local maid = Maid.new()

    self._maid:GiveTask(maid)

    local Track = validRoot.Track
    local Meter = validRoot.Meter
    local Lock = validRoot.Lock
    local Prompt = validRoot.Prompt
    local num = tonumber(validRoot.Name)
    local Transparency = Meter.Transparency
    local Color = Lock.Color
    local Transparency2 = Lock.Transparency
    local lastTime
    local v1 = false
    local v2, lastTime2
    local v3 = false
    local lastTime3 = (-1/0)
    local n1 = 0
    local sound

    local function playResultSound(p7: number)
        Audio.ObjectLocal(Track, p7, {
            Volume = 0.6
        })
    end

    local function showMiss()
        n1 = os.clock() + 0.6

        local GAUGE_MISS_SOUND_ID = DealershipRobberyConsts.GAUGE_MISS_SOUND_ID

        Audio.ObjectLocal(Track, GAUGE_MISS_SOUND_ID, {
            Volume = 0.6
        })
    end

    local function getFill()
        local gaugeLockedFill = DealershipRobberyUtils.getGaugeLockedFill(validRoot)

        if gaugeLockedFill then
            return gaugeLockedFill, false
        end

        local gaugeFillTime = DealershipRobberyUtils.getGaugeFillTime(validRoot)

        if not gaugeFillTime then
            return 0, false
        end

        if lastTime then
            return math.min((os.clock() - lastTime) / gaugeFillTime, 1), true
        end

        if v2 then
            return v2, false
        end

        local gaugeHoldStarted = DealershipRobberyUtils.getGaugeHoldStartedAt(validRoot)

        if gaugeHoldStarted and DealershipRobberyUtils.getGaugeHacker(validRoot) ~= LocalPlayer then
            return math.clamp((workspace:GetServerTimeNow() - gaugeHoldStarted) / gaugeFillTime, 0, 1), true
        end

        return 0, false
    end

    local function setMeterFill(meterFill: number)
        if meterFill <= 0 then
            Meter.Transparency = 1

            return
        end

        Meter.Transparency = Transparency

        local v4, v7 = DealershipRobberyUtils.getGaugeTrackBottom(Track)
        local UpVector = v4.UpVector
        local y = meterFill * v7
        local v5 = Meter.Position - v4.Position
        local v6 = v5 - UpVector * v5:Dot(UpVector)

        Meter.Size = Vector3.new(Meter.Size.X, y, Meter.Size.Z)
        Meter.CFrame = Meter.CFrame.Rotation + v4.Position + v6 + UpVector * (y / 2)
    end

    local function updateLockLook(p8: number)
        local color_2 = Color
        local transparency = Transparency2

        if DealershipRobberyUtils.getGaugeLockedFill(validRoot) or v2 then
            color_2 = color
        elseif p8 < n1 and math.floor((n1 - p8) / 0.1) % 2 == 0 then
            color_2 = color2
            transparency = Transparency2 / 2
        end

        if Lock.Color ~= color_2 then
            Lock.Color = color_2
        end

        if Lock.Transparency ~= transparency then
            Lock.Transparency = transparency
        end
    end

    local t2

    local function updateEnabled()
        local gaugeHacker = DealershipRobberyUtils.getGaugeHacker(validRoot)
        local v8 = DealershipRobberyUtils.isGaugeBarCoolingDown(validRoot)
            or os.clock() - lastTime3 < DealershipRobberyConsts.GAUGE_MISS_COOLDOWN

        t2.Enabled = self:_canLocalUse()
            and self:_areDoorsOpen()
            and DealershipRobberyUtils.getGaugeCurrentBar(_gaugePuzzle) == num
            and DealershipRobberyUtils.getGaugeLockedFill(validRoot) == nil
            and DealershipRobberyUtils.getGaugeFillTime(validRoot) ~= nil
            and v2 == nil
            and (if gaugeHacker ~= nil then gaugeHacker == LocalPlayer and (lastTime ~= nil or not v8) else lastTime ~= nil or not v8)
    end

    local function getHoldRemote()
        return _gaugePuzzle:FindFirstChild(DealershipRobberyConsts.GAUGE_HOLD_REMOTE_NAME)
    end

    t2 = {
        NoRay = true,
        Name = "Fill Gauge",
        Hold = true,
        PreUpdatePeriod = 0.1,
        Attachment = Prompt,
        ValidRoot = validRoot,
        Dist = DealershipRobberyConsts.GAUGE_PROMPT_DIST,
        HintDist = DealershipRobberyConsts.GAUGE_PROMPT_DIST + 10,
        HoldCallback = function(_, p10, p11)
            local gaugeHoldRemote = _gaugePuzzle:FindFirstChild(DealershipRobberyConsts.GAUGE_HOLD_REMOTE_NAME)

            if p10 then
                updateEnabled()

                if not t2.Enabled or not gaugeHoldRemote then
                    return false
                end

                lastTime = os.clock()
                v1 = false
                t2.ForceRelease = false
                gaugeHoldRemote:FireServer(validRoot, true)
                maid.holdConfirm = task.delay(1, function()
                    if lastTime and DealershipRobberyUtils.getGaugeHacker(validRoot) ~= LocalPlayer then
                        v1 = true
                        t2.ForceRelease = true
                    end
                end)

                return true
            end

            local v9 = lastTime

            lastTime = nil

            if not v9 then
                return
            end

            local elapsed = os.clock() - v9
            local v10 = p11 ~= "Released"
            local gaugeHacker = DealershipRobberyUtils.getGaugeHacker(validRoot)
            local v11 = v1 or gaugeHacker ~= nil and gaugeHacker ~= LocalPlayer

            v1 = false

            if gaugeHoldRemote then
                gaugeHoldRemote:FireServer(validRoot, false, elapsed, v10)
            end

            if v11 then
                return
            end

            local alpha = elapsed / (DealershipRobberyUtils.getGaugeFillTime(validRoot) or (1/0))

            if not v10 and DealershipRobberyUtils.isGaugeFillInLock(Track, Lock, alpha) then
                local v12 = math.min(alpha, 1)
                local now = os.clock()

                v2 = v12
                lastTime2 = now

                local GAUGE_LOCK_SOUND_ID = DealershipRobberyConsts.GAUGE_LOCK_SOUND_ID

                Audio.ObjectLocal(Track, GAUGE_LOCK_SOUND_ID, {
                    Volume = 0.6
                })

                return
            end

            v3 = true
            lastTime3 = os.clock()
            n1 = os.clock() + 0.6

            local GAUGE_MISS_SOUND_ID = DealershipRobberyConsts.GAUGE_MISS_SOUND_ID

            Audio.ObjectLocal(Track, GAUGE_MISS_SOUND_ID, {
                Volume = 0.6
            })
        end
    }
    t2.PreUpdateFun = updateEnabled
    maid:GiveTask(UI.CircleAction.Add(t2, Prompt))
    updateEnabled()
    maid:GiveTask(validRoot:GetAttributeChangedSignal(DealershipRobberyConsts.GAUGE_LOCKED_FILL_ATTR_NAME):Connect(function()
        if DealershipRobberyUtils.getGaugeLockedFill(validRoot) == nil then
            return
        end

        if v2 then
            v2 = nil
        else
            local GAUGE_LOCK_SOUND_ID = DealershipRobberyConsts.GAUGE_LOCK_SOUND_ID

            Audio.ObjectLocal(Track, GAUGE_LOCK_SOUND_ID, {
                Volume = 0.6
            })
        end

        v3 = false
    end))
    maid:GiveTask(validRoot:GetAttributeChangedSignal(DealershipRobberyConsts.GAUGE_MISSED_AT_ATTR_NAME):Connect(function()
        if DealershipRobberyUtils.getGaugeMissedAt(validRoot) == nil then
            return
        end

        v2 = nil

        if v3 then
            v3 = false
        else
            n1 = os.clock() + 0.6

            local GAUGE_MISS_SOUND_ID = DealershipRobberyConsts.GAUGE_MISS_SOUND_ID

            Audio.ObjectLocal(Track, GAUGE_MISS_SOUND_ID, {
                Volume = 0.6
            })
        end
    end))

    local meterFill

    maid:GiveTask(RunService.RenderStepped:Connect(function()
        local now = os.clock()

        if v2 and now - lastTime2 > 2 then
            v2 = nil
        end

        local meterFill2, v13 = getFill()

        if lastTime and meterFill2 >= 1 then
            t2.ForceRelease = true
        end

        if meterFill2 ~= meterFill then
            meterFill = meterFill2
            setMeterFill(meterFill2)
        end

        if v13 then
            if not sound then
                sound = Audio.ObjectLocal(Track, DealershipRobberyConsts.GAUGE_FILL_SOUND_ID, {
                    Looped = true,
                    Volume = 0.25
                })
            end

            sound.PlaybackSpeed = meterFill2 * 0.6 + 0.8
        elseif sound then
            sound:Destroy()
            sound = nil
        end

        local color_2 = Color
        local transparency = Transparency2

        if DealershipRobberyUtils.getGaugeLockedFill(validRoot) or v2 then
            color_2 = color
        elseif now < n1 and math.floor((n1 - now) / 0.1) % 2 == 0 then
            color_2 = color2
            transparency = Transparency2 / 2
        end

        if Lock.Color ~= color_2 then
            Lock.Color = color_2
        end

        if Lock.Transparency ~= transparency then
            Lock.Transparency = transparency
        end
    end))
    maid:GiveTask(function()
        if sound then
            sound:Destroy()
            sound = nil
        end
    end)
end

function DealerGaugePuzzleClient:Destroy()
    self._maid:Destroy()
end

return DealerGaugePuzzleClient
