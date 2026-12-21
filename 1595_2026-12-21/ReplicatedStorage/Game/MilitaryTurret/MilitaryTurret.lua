local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BulletEmitter = require(ReplicatedStorage.Game.ItemSystem.BulletEmitter)
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local Spring = require(ReplicatedStorage.Std.Spring)
local Signal = require(ReplicatedStorage.Std.Signal)
local Audio = require(ReplicatedStorage.Std.Audio)
local Joint = require(ReplicatedStorage.Std.Joint)
local RayCast = require(ReplicatedStorage.Module.RayCast)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local RunService = game:GetService("RunService")
local Maid = require(ReplicatedStorage.Std.Maid)

local function randomVector()
    return Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1).Unit
end

local _ = {
    bullet_impact_bass = 2837091387,
    reload = 6602025903,
    shoot = 6602025330,
    detected = 6602024939,
    motor = 6602024532
}
local MilitaryTurretConsts = require(script.Parent.MilitaryTurretConsts)
local MilitaryTurretUtils = require(script.Parent.MilitaryTurretUtils)
local MilitaryTurret = {}

MilitaryTurret.__index = MilitaryTurret

function MilitaryTurret.new(parent)
    RxInstanceUtils.yieldForProperty(parent, "PrimaryPart")

    local self = {}

    setmetatable(self, MilitaryTurret)
    self._maid = Maid.new()
    self.onBulletHit = Signal.new()

    local t1 = { parent.Parent, workspace.Vehicles }

    self._lastPitch = 0
    self._lastYaw = 0
    self._pitchSpring = Spring.new(self._lastPitch, 0, 0.6, 15)
    self._yawSpring = Spring.new(self._lastYaw, 0, 0.6, 15)
    self._kickSpring = Spring.new(0, 0, 0.7, 70)

    local bulletEmitter = BulletEmitter.new(true)

    bulletEmitter.IgnoreList = assert(t1)
    bulletEmitter.LifeSpan = 1
    bulletEmitter.IgnoreLocalPlayer = false
    bulletEmitter.GravityVector = Vector3.new(0, -2, 0)
    self._maid:GiveTask(bulletEmitter.OnLocalHitPlayer:Connect(function(p1)
        if Players:GetPlayerFromCharacter(p1.Parent) == LocalPlayer then
            self.onBulletHit:Fire(MilitaryTurretConsts.TURRET_DAMAGE)
        end

        Audio.ObjectLocal(p1.RootPart, 2837091387, {
            Volume = 1
        })
    end))
    self._maid:GiveTask(bulletEmitter)
    self._bulletEmitter = bulletEmitter
    self._lastDt = os.clock()
    self._maxDYaw = 12.566370614359172
    self._turretMotorSound = Audio.ObjectLocal(parent.PrimaryPart, 6602024532, {
        Looped = true,
        DoNotPlay = true,
        Volume = 0.3,
        RollOffMaxDistance = 256
    })
    self._clipSize = MilitaryTurretConsts.MAG_SIZE
    self._lastFire = os.clock()
    self._lastPointAt = nil
    self._lastDetectedBeep = os.clock()
    self._maid:GiveTask(RunService.Heartbeat:Connect(function()
        self:_update(parent)
    end))

    local MotorArm = parent:FindFirstChild("MotorArm")
    local MotorBase = parent:FindFirstChild("MotorBase")

    if MotorArm == nil then
        RxInstanceUtils.yieldForProperty(parent.Top, "PrimaryPart")
        RxInstanceUtils.yieldForProperty(parent.Post, "PrimaryPart")
        Joint.WeldAllTo(parent.Top, parent.Top.PrimaryPart)
        Joint.WeldAllTo(parent.Post, parent.Post.PrimaryPart)
        MotorArm = Joint.CustomWeld(
            parent.Top.PrimaryPart,
            parent.PivotTop,
            parent.Top.PrimaryPart.CFrame:ToObjectSpace(parent.PivotTop.CFrame),
            CFrame.new()
        )
        MotorArm.Parent = parent
        MotorBase = Joint.CustomWeld(
            parent.Post.PrimaryPart,
            parent.PivotBottom,
            parent.Post.PrimaryPart.CFrame:ToObjectSpace(parent.PivotBottom.CFrame),
            CFrame.new()
        )
        MotorBase.Parent = parent
    end

    self._motorArm = MotorArm
    self._motorBase = MotorBase

    return self
end

function MilitaryTurret._update(self, model)
    local now = os.clock()
    local rootPart = PlayerUtils.getRootPart(LocalPlayer)

    if not rootPart then
        return
    end

    self._bulletEmitter:Update()

    if (rootPart.Position - model.PrimaryPart.Position).Magnitude > 450 then
        return
    end

    local Position, Parent
    local nearestNonPolice = MilitaryTurretUtils.getNearestNonPolice(model.PrimaryPart.Position, 400)

    if nearestNonPolice then
        local rootPart = PlayerUtils.getRootPart(nearestNonPolice)

        Parent = rootPart.Parent
        Position = rootPart.Position
    end

    if Position then
        local TipPosition = model.Top.Tip.Position
        local v1 = Position - TipPosition
        local hit, position = RayCast.RayIgnoreNonCollideWithIgnoreList(
            TipPosition,
            v1.Unit,
            v1.Magnitude,
            assert(self._bulletEmitter.IgnoreList)
        )

        if hit and (position - Position).Magnitude > 1 and (not Parent or not hit:IsDescendantOf(Parent)) then
            Position = nil
        end
    end

    if Position then
        if not self._lastPointAt then
            if not self._turretMotorSound.IsPlaying then
                self._turretMotorSound:Play()
            end

            if now - self._lastDetectedBeep > 2 then
                self._lastDetectedBeep = now
                Audio.ObjectLocal(model.PrimaryPart, 6602024939, {
                    Volume = 1,
                    RollOffMaxDistance = 512
                })
                self._lastFire = now + 0.5
            end
        end

        self:_updateRotation(model, Position)

        if now - self._lastFire > MilitaryTurretConsts.FIRE_RATE then
            self._lastFire = now

            if self._clipSize > 0 then
                self._clipSize -= 1
                self:_fire(model)
            else
                self._lastFire = now + MilitaryTurretConsts.RELOAD_TIME
                self._clipSize = MilitaryTurretConsts.MAG_SIZE
                Audio.ObjectLocal(model.PrimaryPart, 6602025903, {
                    Volume = 1,
                    RollOffMaxDistance = 512
                })
            end
        end
    end

    if not Position and self._lastPointAt and self._turretMotorSound.IsPlaying then
        self._turretMotorSound:Stop()
    end

    self._lastPointAt = Position
end

function MilitaryTurret._updateRotation(self, model, position)
    local _lastDt = self._lastDt
    local now = os.clock()
    local dt = now - _lastDt

    self._lastDt = now

    local kick = self._kickSpring:Update()
    local localPoint = model.PivotBottom.CFrame:PointToObjectSpace(position)
    local angle = math.atan2(-localPoint.x, -localPoint.z)
    local localPoint2 = (model.PivotTop.CFrame * CFrame.Angles(0, angle, 0)):PointToObjectSpace(position)
    local magnitude = math.sqrt(localPoint2.y * localPoint2.y + localPoint2.z * localPoint2.z)

    self._lastPitch = math.atan2(localPoint2.y, -localPoint2.z) + math.asin(-0.56 / magnitude)
    self._lastYaw = self._lastYaw + math.clamp(
        MilitaryTurretUtils.shortAngleDist(self._lastYaw, angle),
        -self._maxDYaw * dt,
        self._maxDYaw * dt
    )

    local pitch = self._pitchSpring:SetTarget(self._lastPitch)
    local yaw = self._yawSpring:SetTarget(self._lastYaw)

    self._motorBase.C1 = CFrame.Angles(0, yaw, 0)
    self._motorArm.C1 = CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0) * CFrame.new(0, 0, kick)
end

function MilitaryTurret._fire(self, model)
    local CFrame = model.Top.Tip.CFrame

    self._bulletEmitter:Emit(
        CFrame.p,
        CFrame.LookVector + Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1).Unit * 0.008,
        400
    )
    self._kickSpring:Accelerate(40)
    Audio.ObjectLocal(model.Top.Tip, 6602025330, {
        Volume = 0.5
    })
end

function MilitaryTurret.Destroy(self)
    local _maid = self._maid

    self._maid = nil
    _maid:Destroy()
end

return MilitaryTurret
