local ReplicatedStorage = game:GetService("ReplicatedStorage")
local InventoryItemUtils = require(ReplicatedStorage.Inventory.InventoryItemUtils)
local Audio = require(ReplicatedStorage.Std.Audio)
local Joint = require(ReplicatedStorage.Std.Joint)
local Spring = require(ReplicatedStorage.Std.Spring)
local Gun = require(script.Parent.Gun)
local Shotgun = {}

Shotgun.__ClassName = "Shotgun"
Shotgun.__index = Shotgun
setmetatable(Shotgun, Gun)

function Shotgun.new(p1, p2, p3)
    local self = Gun.new(p1, p2, p3)

    setmetatable(self, Shotgun)
    self:Setup(p3)
    self.LastHitBucketTime = 0
    self.LastHitBucketCount = 0
    self.BulletEmitter.BulletWhizEnabled = false
    self:_updateAmmoVisual()
    self.Maid:GiveTask(self.inventoryItemValue:GetAttributeChangedSignal("AmmoCurrentLocal"):Connect(function()
        self:_updateAmmoVisual()
    end))

    return self
end

function Shotgun.SetupModel(self)
    Gun.SetupModel(self)

    local Model = self.Model
    local BoundingBox = self.BoundingBox
    local Pump = Model.Motion.Pump
    local motorPump = Joint.Motor(Pump, BoundingBox)

    Pump.Anchored = false

    local spring = Spring.new(Vector3.new(), Vector3.new(), 0.9, 20)

    self.MotorPump = motorPump
    self.SpringPump = spring
end

function Shotgun.SetupArmWelds(self)
    Joint.Weld(self.Model.Skeleton.LeftArm, self.Model.Motion.Pump)
    Joint.Weld(self.Model.Skeleton.RightArm, self.BoundingBox)
    self.Model.Skeleton.LeftArm.Anchored = false
    self.Model.Skeleton.RightArm.Anchored = false
end

function Shotgun.UpdateItemSprings(self)
    Gun.UpdateItemSprings(self)
    self.PumpPosition = self.SpringPump:Update()
end

function Shotgun.UpdateItemJoints(self)
    Gun.UpdateItemJoints(self)
    self.MotorPump.C1 = CFrame.new(self.PumpPosition)
end

function Shotgun.ReloadDropAmmoVisual(_)
end

function Shotgun.ReloadRefillAmmoVisual(_)
end

function Shotgun.BulletEmitterOnLocalHitPlayer(self, ...)
    local now = tick()

    if now - self.LastHitBucketTime > 0.5 then
        self.LastHitBucketTime = now
        self.LastHitBucketCount = 0
    end

    self.LastHitBucketCount += 1

    if self.LastHitBucketCount <= 10 then
        Gun.BulletEmitterOnLocalHitPlayer(self, ...)
    end
end

function Shotgun.BulletEmitterShieldDamage(self, ...)
    local now = tick()

    if now - self.LastHitBucketTime > 0.5 then
        self.LastHitBucketTime = now
        self.LastHitBucketCount = 0
    end

    self.LastHitBucketCount += 1

    if self.LastHitBucketCount <= 10 then
        Gun.BulletEmitterShieldDamage(self, ...)
    end
end

function Shotgun.ShootSound(self, p13)
    if not p13 then
        Audio.ObjectLocal(self.Tip, self.Config.Sound.gun_shotgun_shot_01, {
            Volume = 0.4,
            Pitch = 1 + math.random() * 0.1 - 0.05
        })
        task.delay(0.3, function()
            Audio.ObjectLocal(self.Tip, self.Config.Sound.gun_shotgun_cock_01, {
                Pitch = 1 + math.random() * 0.1 - 0.05
            })
            self.SpringPump:Accelerate(Vector3.new(0, 0, 35))
        end)
    end
end

function Shotgun._updateAmmoVisual(self: table, p15: number?)
    if not self.Local then
        return
    end

    local Ammo = self.Model:FindFirstChild("Model"):FindFirstChild("Ammo")

    if not p15 then
        p15 = InventoryItemUtils.getAttr(self.inventoryItemValue, "AmmoCurrentLocal") - 1
    end

    local count = #Ammo:GetChildren()

    for i = 1, count do
        local child = Ammo:FindFirstChild((tostring(count - i + 1)))

        if i <= p15 then
            child.Transparency = 0
        else
            child.Transparency = 1
        end
    end
end

function Shotgun.ReloadDropAmmoSound(self)
    Audio.ObjectLocal(self.Tip, self.Config.Sound.gun_shotgun_dry_fire_01, {
        Pitch = 0.5,
        RollOffMaxDistance = 64
    })
end

function Shotgun.ReloadRefillAmmoSound(self)
    for i = 1, 4 do
        Audio.ObjectLocal(self.Tip, self.Config.Sound.gun_shotgun_cock_01, {
            Pitch = 0.9,
            RollOffMaxDistance = 64
        })

        if not self._updateAmmoVisual then
            return
        end

        self:_updateAmmoVisual(i)
        task.wait(0.375)
    end

    task.wait(0.1)
    Audio.ObjectLocal(self.Tip, self.Config.Sound.gun_shotgun_dry_fire_01, {
        Pitch = 0.5,
        RollOffMaxDistance = 64
    })
    self.SpringPump:Accelerate(Vector3.new(0, 0, 35))
end

return Shotgun
