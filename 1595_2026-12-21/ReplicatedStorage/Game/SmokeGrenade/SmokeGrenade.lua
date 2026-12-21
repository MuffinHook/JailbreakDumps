local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local CurrentCamera = workspace.CurrentCamera
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local Anim = require(ReplicatedStorage.Module.Anim)
local CamShaker = require(ReplicatedStorage.Game.CamShaker.CamShaker)
local Promise = require(ReplicatedStorage.Std.Promise)
local SmokeGrenadeConsts = require(script.Parent.SmokeGrenadeConsts)
local SmokeGrenade = {}

SmokeGrenade.__index = SmokeGrenade
SmokeGrenade.__ClassName = "SmokeGrenade"

function SmokeGrenade.new(obj)
    local self = {}

    setmetatable(self, SmokeGrenade)
    self._maid = Maid.new()
    self.maid = self._maid
    self._obj = obj
    self.obj = self._obj
    self._thrownRemote = obj:WaitForChild(SmokeGrenadeConsts.THROWN_REMOTE_NAME)
    self._thrownValue = obj:WaitForChild(SmokeGrenadeConsts.THROWN_VALUE_NAME)

    local explodeRemote = obj:WaitForChild(SmokeGrenadeConsts.EXPLODE_REMOTE_NAME)

    self._maid:GiveTask(explodeRemote.OnClientEvent:Connect(function()
        self:_playExplosionFx()
    end))
    self._creatorIdValue = obj:WaitForChild(SmokeGrenadeConsts.CREATOR_ID_VALUE_NAME)

    return self
end

local start = Color3.new(1, 1, 1)

function SmokeGrenade._getJ(self, position)
    local v1 = (self._obj.PrimaryPart.Position - position).Magnitude / SmokeGrenadeConsts.BLAST_RADIUS

    if v1 < 0.001 then
        v1 = 0
    end

    if v1 > 0.999 then
        v1 = 1
    end

    return 1 - v1
end

function SmokeGrenade._playExplosionFx(self)
    local FX_DURATION = SmokeGrenadeConsts.FX_DURATION
    local maid = Maid.new()

    Promise.delay(FX_DURATION):andThenCall(maid.Destroy, maid)

    local humanoid = PlayerUtils.getHumanoid(LocalPlayer)
    local rootPart = PlayerUtils.getRootPart(LocalPlayer)

    if (self._obj.PrimaryPart.Position - rootPart.Position).Magnitude < SmokeGrenadeConsts.BLAST_RADIUS then
        local camShaker = CamShaker.new(Enum.RenderPriority.Camera.Value + 2, function(p3)
            CurrentCamera.CFrame *= p3
        end)

        camShaker:Start()
        camShaker:Shake(CamShaker.Presets.Explosion)
        Promise.delay(2):andThenCall(camShaker.Stop, camShaker)
        humanoid.NameDisplayDistance = 0
        maid:GiveTask(function()
            humanoid.NameDisplayDistance = 100
        end)
    end

    local BlurEffect = Instance.new("BlurEffect")

    BlurEffect.Size = 0
    BlurEffect.Parent = Lighting
    maid:GiveTask(BlurEffect)

    local ColorCorrectionEffect = Instance.new("ColorCorrectionEffect")

    ColorCorrectionEffect.TintColor = start
    ColorCorrectionEffect.Parent = Lighting
    maid:GiveTask(ColorCorrectionEffect)

    local anim = Anim.new(0.1)

    anim.OnCompleted:Connect(function()
        anim:Destroy()
    end)
    maid:GiveTask(anim)
    anim.Maid:GiveTask(RunService.Heartbeat:Connect(function()
        local v2 = anim:Update()
        local j = self:_getJ(rootPart.Position)

        BlurEffect.Size = v2 * j * SmokeGrenadeConsts.FX_BLUR_SIZE
        ColorCorrectionEffect.TintColor = start:lerp(SmokeGrenadeConsts.FX_COLOR, v2 * j)
    end))
    anim.Maid:GiveTask(function()
        maid.distanceRuntime = RunService.Heartbeat:Connect(function()
            rootPart = PlayerUtils.getRootPart(LocalPlayer)

            local j = self:_getJ(rootPart.Position)

            BlurEffect.Size = j * SmokeGrenadeConsts.FX_BLUR_SIZE
            ColorCorrectionEffect.TintColor = start:lerp(SmokeGrenadeConsts.FX_COLOR, j)
        end)
    end)
    Promise.delay(FX_DURATION - 0.1 - 1):andThen(function()
        maid.distanceRuntime = nil

        local anim = Anim.new(1)

        maid:GiveTask(anim)
        anim.Maid:GiveTask(RunService.Heartbeat:Connect(function()
            local v3 = anim:Update()
            local j = self:_getJ(rootPart.Position)

            BlurEffect.Size = (1 - v3) * j * SmokeGrenadeConsts.FX_BLUR_SIZE
            ColorCorrectionEffect.TintColor = start:lerp(SmokeGrenadeConsts.FX_COLOR, (1 - v3) * j)
        end))
    end)
    Promise.delay(FX_DURATION):andThen(function()
        maid:Destroy()
        maid = nil
    end)
end

function SmokeGrenade.SetThrown(self)
    self._thrownValue.Value = true
    self._thrownRemote:FireServer()
end

function SmokeGrenade.GetThrown(self)
    return self._thrownValue.Value
end

function SmokeGrenade.GetCreator(self)
    local Value = self._creatorIdValue.Value

    return (Players:GetPlayerByUserId(Value))
end

function SmokeGrenade.SetVelocity(self, velocity)
    assert(velocity ~= nil)
    self._obj.PrimaryPart.Velocity = velocity
end

function SmokeGrenade.SetRotVelocity(self, rotVelocity)
    assert(rotVelocity ~= nil)
    self._obj.PrimaryPart.RotVelocity = rotVelocity
end

function SmokeGrenade.Destroy(self)
    assert(self._maid)

    local _maid = self._maid

    self._maid = nil
    _maid:Destroy()
    setmetatable(self, nil)
end

return SmokeGrenade
