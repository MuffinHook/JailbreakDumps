local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Module.R15IKv2)
local Audio = require(ReplicatedStorage.Std.Audio)
local SimulatedPhysicsProjectile = require(ReplicatedStorage.Module.SimulatedPhysicsProjectile)
local SmokeGrenadeBinder = require(ReplicatedStorage.Game.SmokeGrenade.SmokeGrenadeBinder)
local Notification = require(ReplicatedStorage.Game.Notification)
require(ReplicatedStorage.Inventory.InventoryItemUtils)
local Gun = require(script.Parent.Gun)

local function getThrowableSmokeGrenade(player)
    local All = SmokeGrenadeBinder:GetAll()

    for _, value in ipairs(All) do
        if value:GetCreator() == player and not value:GetThrown() then
            return value
        end
    end
end

local function getNumActiveSmokeGrenade(player)
    local total = 0
    local All = SmokeGrenadeBinder:GetAll()

    for _, value in ipairs(All) do
        if value:GetCreator() == player and value:GetThrown() then
            total += 1
        end
    end

    return total
end

local function randomVector()
    return Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1).Unit
end

local Event
local SmokeGrenade = {}

SmokeGrenade.__ClassName = "SmokeGrenade"
SmokeGrenade.__index = SmokeGrenade
setmetatable(SmokeGrenade, Gun)

function SmokeGrenade.Init(self)
    Event = self.Event
end

function SmokeGrenade.new(p2, p3, p4)
    local self = Gun.new(p2, p3, p4)

    setmetatable(self, SmokeGrenade)
    self:Setup(p4)

    return self
end

SmokeGrenade.ApplySkin = false

function SmokeGrenade.SetupArmWelds(_)
end

function SmokeGrenade.UpdateArmIK(self)
    local IK = self.IK

    IK.RightArm = self.Model.Model.Hold.Position
    IK.RightAngle = self.Config.Motion.RightElbowAngle
end

function SmokeGrenade.SetupTip(self)
    self.TipOffset = Vector3.new()
end

function SmokeGrenade.BulletEmitterOnLocalHitPlayer(_)
end

function SmokeGrenade.ShootBegin(self, p10)
    tick()
    local throwableSmokeGrenade

    if self.Local then
        if getNumActiveSmokeGrenade(self.Player) >= 1 then
            Notification.new({
                Text = "Only one active smoke grenade allowed at a time."
            })
            error("Too many SmokeGrenade, detonate before launching more.")
        end

        throwableSmokeGrenade = getThrowableSmokeGrenade(self.Player)

        if not throwableSmokeGrenade then
            error("No throwable SmokeGrenade left in pool")
        end
    end

    if not self:ShootCheckConditions() then
        return false
    end

    if self.Local then
        local v1 = self.UpperTorso.CFrame * Vector3.new(0, 0, -2)
        local MousePosition = self.MousePosition
        local Gravity = workspace.Gravity
        local VelocityToHitTargetWithSpeed = SimulatedPhysicsProjectile.CalculateVelocityToHitTargetWithSpeed(v1, MousePosition, 100, Gravity, false)

        throwableSmokeGrenade._obj.PrimaryPart.Anchored = false
        throwableSmokeGrenade._obj:SetPrimaryPartCFrame(CFrame.new(v1, v1 + VelocityToHitTargetWithSpeed))
        throwableSmokeGrenade:SetVelocity(VelocityToHitTargetWithSpeed)
        throwableSmokeGrenade:SetRotVelocity(-0.25 * VelocityToHitTargetWithSpeed:Cross(Vector3.new(0, 1, 0)) + Vector3.new(
            math.random() * 2 - 1,
            math.random() * 2 - 1,
            math.random() * 2 - 1
        ).Unit * 5)
        throwableSmokeGrenade:SetThrown(true)
        throwableSmokeGrenade._maid:GiveTask(function()
        end)
        self:SetNextShotPossible()
        self:DecrementAmmo()
        -- decoded: "xt2cghp1"
        Event:FireServer("x" .. ("pvmfts9"):sub(5, 5):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("j42h"):sub(3, 3):reverse():reverse():reverse() .. "" .. "" .. ("g3cb061"):sub(3, 3):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("bgtlj"):sub(2, 2):reverse():reverse():reverse() .. "" .. "hp1")
        self:ReloadDropAmmoVisual()
        delay(0.1, function()
            if self.Destroyed then
                return false
            end

            self:ReloadRefillAmmoVisual()
        end)
    end

    if self.Local then
        self:BroadcastInputBegan(p10)
    end
end

function SmokeGrenade.ShootEnd(self, p12)
    if self.Local then
        self:BroadcastInputEnded(p12)
    end
end

function SmokeGrenade.ShootSound(self, p14)
    if p14 then
        Audio.ObjectLocal(self.Model.Skeleton.BoundingBox, 2121005402)
    end
end

SmokeGrenade.ScopeBegin = false
SmokeGrenade.ScopeEnd = false
SmokeGrenade.Reload = false

return SmokeGrenade
