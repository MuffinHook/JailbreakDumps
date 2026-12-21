local LocalPlayer = game:GetService("Players").LocalPlayer
local CurrentCamera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local Interval = require(ReplicatedStorage.Std.Interval)
local Promise = require(ReplicatedStorage.Std.Promise)
local CamShaker = require(ReplicatedStorage.Game.CamShaker.CamShaker)
local CameraShakeInstance = require(ReplicatedStorage.Game.CamShaker.CameraShakeInstance)
local ProximityCamShakeConsts = require(script.Parent.ProximityCamShakeConsts)
local random = Random.new()

local function Ease_InOutQuad(p1)
    return p1 < 0.5 and 2 * p1 * p1 or -1 - 2 * (p1 - 2) * p1
end

local ProximityCamShake = {}

ProximityCamShake.__index = ProximityCamShake

local function makeCamShakeInst()
    local cameraShakeInstance = CameraShakeInstance.new(2, 6, 1, 1)

    cameraShakeInstance.PositionInfluence = Vector3.new(0.25, 0.25, 0.25)
    cameraShakeInstance.RotationInfluence = Vector3.new(1, 1, 1)

    return cameraShakeInstance
end

function ProximityCamShake.new(instance)
    local self = {}

    setmetatable(self, ProximityCamShake)
    self._maid = Maid.new()

    if not instance:GetAttribute(ProximityCamShakeConsts.ENABLED_ATTR_NAME) then
        instance:SetAttribute(ProximityCamShakeConsts.ENABLED_ATTR_NAME, false)
    end

    if not instance:GetAttribute(ProximityCamShakeConsts.RADIUS_ATTR_NAME) then
        instance:SetAttribute(ProximityCamShakeConsts.RADIUS_ATTR_NAME, 32)
    end

    if not instance:GetAttribute(ProximityCamShakeConsts.MAGNITUDE_ATTR_NAME) then
        instance:SetAttribute(ProximityCamShakeConsts.MAGNITUDE_ATTR_NAME, 1)
    end

    local function updateEnabled()
        if instance:GetAttribute(ProximityCamShakeConsts.ENABLED_ATTR_NAME) then
            self:Listen(instance)
        else
            self._maid._listenLoop = nil
        end
    end

    self._maid:GiveTask(instance:GetAttributeChangedSignal(ProximityCamShakeConsts.ENABLED_ATTR_NAME):Connect(updateEnabled))

    if instance:GetAttribute(ProximityCamShakeConsts.ENABLED_ATTR_NAME) then
        self:Listen(instance)
    else
        self._maid._listenLoop = nil
    end

    return self
end

function ProximityCamShake.Listen(self, instance)
    self._maid._listenLoop = Interval.every(0.5):Connect(function()
        local rootPart = PlayerUtils.getRootPart(LocalPlayer)

        if rootPart
            and (rootPart.Position - instance.Position).Magnitude / instance:GetAttribute(ProximityCamShakeConsts.RADIUS_ATTR_NAME) <= 1
            and not self._maid._camUpdater then
            self:StartUpdater(instance)
        end
    end)
end

function ProximityCamShake.StartUpdater(self, instance)
    local renderPriority = Enum.RenderPriority.Camera.Value + 5
    local CFrame = CurrentCamera.CFrame
    local camShaker = CamShaker.new(renderPriority, function(p4)
        CFrame = CurrentCamera.CFrame
        CurrentCamera.CFrame *= p4
    end)
    local connection = RunService.Heartbeat:Connect(function()
        CurrentCamera.CFrame = CFrame
    end)

    camShaker._renderName = "ProximityCamShake_" .. tostring((random:NextInteger(1, 1000000000)))
    camShaker:Start()

    local cameraShakeInstance = CameraShakeInstance.new(2, 6, 1, 1)

    cameraShakeInstance.PositionInfluence = Vector3.new(0.25, 0.25, 0.25)
    cameraShakeInstance.RotationInfluence = Vector3.new(1, 1, 1)

    local v1 = camShaker:ShakeSustain(cameraShakeInstance)

    self._maid._camUpdater = RunService.Heartbeat:Connect(function()
        local distance = (CurrentCamera.CFrame.Position - instance.Position).Magnitude
        local radius = instance:GetAttribute(ProximityCamShakeConsts.RADIUS_ATTR_NAME)
        local enabled = instance:GetAttribute(ProximityCamShakeConsts.ENABLED_ATTR_NAME)
        local v2 = distance / radius

        if v2 > 1 or not enabled then
            self._maid._stop = nil
        else
            local v3 = 1 - v2
            local scaleMagnitude = (v3 < 0.5 and 2 * v3 * v3 or -1 - 2 * (v3 - 2) * v3) * instance:GetAttribute(ProximityCamShakeConsts.MAGNITUDE_ATTR_NAME)

            v1:SetScaleMagnitude(scaleMagnitude)
        end
    end)

    local _maid = self._maid

    function _maid._stop()
        v1:StartFadeOut(1)
        Promise.delay(1):andThen(function()
            camShaker:Stop()
            connection:Disconnect()
        end):catch(warn)

        if self._maid then
            self._maid._camUpdater = nil
        end
    end
end

function ProximityCamShake.Destroy(self)
    local _maid = self._maid

    self._maid = nil
    _maid:Destroy()
end

return ProximityCamShake
