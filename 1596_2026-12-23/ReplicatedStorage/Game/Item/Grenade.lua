local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
require(ReplicatedStorage.Module.R15IKv2)
local Joint = require(ReplicatedStorage.Std.Joint)
require(ReplicatedStorage.Inventory.InventoryItemUtils)
local GunSystemConsts = require(ReplicatedStorage.Game.ItemSystem.GunSystemConsts)
local Gun = require(script.Parent.Gun)

local function RandomVector()
    return Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1).Unit
end

local function CalculateProjectileVelocity(position, mousePosition, p1)
    local v1 = mousePosition - position
    local v2 = (v1.x * v1.x + v1.z * v1.z) ^ 0.5
    local Y = v1.Y
    local n1 = 0.7853981633974483
    local Gravity = workspace.Gravity
    local v3 = p1 * p1 * p1 * p1 - Gravity * (Gravity * v2 * v2 + 2 * Y * p1 * p1)

    if v3 >= 0 then
        local v4 = v3 ^ 0.5

        n1 = math.min(math.atan((p1 * p1 + v4) / (Gravity * v2)), (math.atan((p1 * p1 - v4) / (Gravity * v2))))
    end

    return Vector3.new(p1 * v1.x / v2 * math.cos(n1), p1 * math.sin(n1), p1 * v1.z / v2 * math.cos(n1)), v2 / (p1 * math.cos(n1))
end

local Grenade = {}

Grenade.__ClassName = "Grenade"
Grenade.__index = Grenade
setmetatable(Grenade, Gun)

function Grenade.new(p2, p3, p4)
    local self = Gun.new(p2, p3, p4)

    setmetatable(self, Grenade)
    self:Setup(p4)
    self.ShootProxy = 1

    return self
end

function Grenade.SetupArmWelds(_)
end

function Grenade.UpdateArmIK(self)
    local IK = self.IK

    IK.RightArm = self.Model.Model.Base.Position
    IK.RightAngle = self.Config.Motion.RightElbowAngle
end

function Grenade.SetupTip(self)
    self.TipOffset = Vector3.new()
end

local function GrenadeExplode(self, p9)
    local BoundingBoxPosition = p9.Skeleton.BoundingBox.Position

    if self.BulletEmitter.Bullets then
        for _ = 1, 30 do
            local direction = Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1).Unit

            self.BulletEmitter:Emit(BoundingBoxPosition, direction, 400)
        end
    end

    local Part = Instance.new("Part")

    Part.Size = Vector3.new(0.1, 0.1, 0.1)
    Part.CanCollide = false
    Part.Anchored = true
    Part.Transparency = 1
    Part.Position = BoundingBoxPosition
    Part.Parent = workspace

    local clone = ReplicatedStorage.Resource.ItemSystem.Projectiles.Explosion:Clone()

    clone.Parent = Part
    clone:Emit(4)

    local clone2 = ReplicatedStorage.Resource.ItemSystem.Projectiles.Debris:Clone()

    clone2.Parent = Part
    clone2:Emit(50)

    local clone3 = ReplicatedStorage.Resource.ItemSystem.Projectiles.Smoke:Clone()

    clone3.Parent = Part
    clone3:Emit(3)

    local clone4 = ReplicatedStorage.Resource.ItemSystem.Projectiles.LandingSmoke:Clone()

    clone4.Enabled = true
    clone4.Parent = Part
    delay(5 - clone4.Lifetime.Max, function()
        clone4.Enabled = false
    end)
    game.Debris:AddItem(Part, 5)
    Audio.ObjectLocal(Part, self.Config.Sound.explosion_large_02, {
        Volume = 1
    }).EmitterSize = 20

    if self.Local then
        self.inventoryItemValue:FindFirstChild(GunSystemConsts.DAMAGE_REMOTE_NAME):FireServer(BoundingBoxPosition)
    end
end

function Grenade.GrenadeThrow(self, mousePosition, duration)
    local clone = assert(
        ReplicatedStorage.Resource.ItemSystem.Models.Grenade,
        ("Item model for %s does not exist."):format("Grenade")
    ):Clone()

    clone.Model.Handle:Destroy()
    Joint.Weld(clone.Model.Base, clone.Skeleton.BoundingBox)
    clone.Model.Base.Anchored = false
    clone.Skeleton.BoundingBox.Anchored = false
    clone.Parent = workspace.Items
    clone.PrimaryPart = clone.Skeleton.BoundingBox

    local PrimaryPart = clone.PrimaryPart

    PrimaryPart.Velocity = CalculateProjectileVelocity(self.Model.Skeleton.BoundingBox.Position, mousePosition, 100)
    clone:SetPrimaryPartCFrame(CFrame.new(Vector3.new(), PrimaryPart.Velocity) + self.Model.Skeleton.BoundingBox.Position)
    PrimaryPart.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.9, 0.5, 20, 1)
    delay(0, function()
        PrimaryPart.CanCollide = true
    end)
    delay(duration, function()
        GrenadeExplode(self, clone)
        clone.Model.Base.CanCollide = true
        clone.Model.Base.Velocity = Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1).Unit * 50
    end)
    delay(duration + 2, function()
        clone:Destroy()
    end)

    if self.Local then
        self.inventoryItemValue:FindFirstChild(GunSystemConsts.SHOOT_REMOTE_NAME):FireServer()
    end
end

function Grenade.BulletEmitterOnLocalHitPlayer(_)
end

function Grenade.ShootBegin(self, p13)
    if not self:ShootCheckConditions() then
        return false
    end

    self:DecrementAmmo()
    self:SetNextShotPossible()
    self.GrenadeHeldAt = tick()

    local shootProxy = self.ShootProxy + 1

    self.ShootProxy = shootProxy
    self.SpringItemOffset:SetTarget(self.Config.Motion.Raise.Springs.ItemOffset)
    self.SpringItemRotation:SetTarget(self.Config.Motion.Raise.Springs.ItemRotation)
    self.SpringNeckRotation:SetTarget(self.Config.Motion.Raise.Springs.NeckRotation)

    local clone = self.Model.Model.Handle:Clone()

    clone:ClearAllChildren()
    clone.CanCollide = true
    clone.Anchored = false
    clone.Parent = workspace
    clone.Velocity = Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1).Unit * 50
    delay(5, function()
        clone:Destroy()
    end)
    self.Model.Model.Handle.Transparency = 1
    delay(self.Config.FuseTime, function()
        if self.Destroyed then
            return
        end

        if self.ShootProxy ~= shootProxy then
            return false
        end

        self:ShootEnd(p13)
    end)

    if self.Local then
        self:BroadcastInputBegan(p13)
    end
end

function Grenade.ShootEnd(self, p15)
    if not self.GrenadeHeldAt then
        return false
    end

    local duration = self.Config.FuseTime - (tick() - self.GrenadeHeldAt)

    self.GrenadeHeldAt = nil
    self.SpringItemOffset:SetTarget(self.Config.Motion.Launch.Springs.ItemOffset)
    self.SpringItemRotation:SetTarget(self.Config.Motion.Launch.Springs.ItemRotation)
    self.SpringNeckRotation:SetTarget(self.Config.Motion.Launch.Springs.NeckRotation)
    delay(0.2, function()
        if self.Destroyed then
            return
        end

        self.SpringItemOffset:SetTarget(self.Config.Motion.Hip.Springs.ItemOffset)
        self.SpringItemRotation:SetTarget(self.Config.Motion.Hip.Springs.ItemRotation)
        self.SpringNeckRotation:SetTarget(self.Config.Motion.Hip.Springs.NeckRotation)
    end)

    local Model = self.Model

    Model.Model.Base.Transparency = 1
    Model.Model.Handle.Transparency = 1
    delay(self.Config.ReloadTime, function()
        if self.Destroyed then
            return false
        end

        Model.Model.Base.Transparency = 0
        Model.Model.Handle.Transparency = 0
    end)
    self:GrenadeThrow(self.MousePosition, duration)

    if self.Local then
        self:BroadcastInputEnded(p15)
    end
end

function Grenade.ShootOther(_)
end

function Grenade.ShootSound(self, p18)
    if p18 then
        Audio.ObjectLocal(self.Model.Skeleton.BoundingBox, self.Config.Sound.gun_pistol_dry_fire_01, {
            Volume = 0.6,
            Pitch = 1 + math.random() * 0.1 - 0.05
        })
    end
end

Grenade.ApplySkin = false
Grenade.ScopeBegin = false
Grenade.ScopeEnd = false
Grenade.Reload = false

return Grenade
