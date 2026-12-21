local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TurretConsts = require(script.Parent.TurretConsts)
local TurretUtils = require(script.Parent.TurretUtils)
local RocketWorld = require(ReplicatedStorage.Game.RocketWorld)
local Maid = require(ReplicatedStorage.Std.Maid)
local Spring = require(ReplicatedStorage.Std.Spring)
local Audio = require(ReplicatedStorage.Std.Audio)
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
local GeomUtils = require(ReplicatedStorage.Std.GeomUtils)
local Raycast = require(ReplicatedStorage.Std.Raycast)
local Signal = require(ReplicatedStorage.Std.Signal)

local function ShortAngleDist(p1, p2)
    local v1 = (p2 - p1) % 6.283185307179586

    return 2 * v1 % 6.283185307179586 - v1
end

local _ = {
    weapon_cannon_shot_04 = 2205008075
}
local Turret = {}

Turret.__index = Turret

function Turret.new(model)
    assert(model)

    local self = {}

    setmetatable(self, Turret)
    self.Maid = Maid.new()
    self.RocketWorld = RocketWorld.new()

    function self.RocketWorld.AddSmoke(_, parent)
        ReplicatedStorage.Resource.Robbery.CargoShip.RocketSmoke:Clone().Parent = parent
    end

    self.Maid:GiveTask(self.RocketWorld)
    self.Model = model
    self:SetupJoints()
    self.LastUpdate = os.clock()
    self.LastShoot = os.clock()
    self.LastHit = os.clock()
    self.onLocalPlayerHit = Signal.new()
    self.Target = Vector3.new()
    self.MaxDHorizontalAngle = 1.2566370614359172
    self.HorizontalAngle = 1.5707963267948966
    self.TargetHorizontalAngle = 0
    self.SpringHorizontalAngle = Spring.new(self.HorizontalAngle, 0, 0.7, 15)
    self.MaxDVerticalAngle = 1.2566370614359172
    self.VerticalAngle = 0
    self.TargetVerticalAngle = 0
    self.SpringVerticalAngle = Spring.new(self.VerticalAngle, 0, 0.7, 15)
    self.SpringShoot = Spring.new(0, 0, 0.6, 10)

    return self
end

function Turret.SetupJoints(self)
    self.MotorBase = self.Model.Base.Root:WaitForChild("MotorBase", 5)
    assert(self.MotorBase)
    self.MotorBaseC0 = self.MotorBase.C0
    self.MotorArm = self.Model.Arm.Root:WaitForChild("MotorArm", 5)
    assert(self.MotorArm)
    self.MotorBarrel = self.Model.Arm.Barrel:WaitForChild("MotorBarrel", 5)
    assert(self.MotorBarrel)
end

function Turret.PointAt(self: table, target: vector?)
    self.Target = target

    if target then
        self.TargetHorizontalAngle = TurretUtils.computeHorizontalAngle(self.Model, self.MotorBase, target)
        self.TargetVerticalAngle = TurretUtils.computeVerticalAngle(self.Model, self.MotorArm, target)
    else
        self.TargetHorizontalAngle = 1.5707963267948966
        self.TargetVerticalAngle = 0
    end
end

function Turret.Update(self)
    local now = os.clock()
    local dt = now - self.LastUpdate

    self.LastUpdate = now

    local HorizontalAngle = self.HorizontalAngle
    local HorizontalAngle2 = self.HorizontalAngle
    local v2 = (self.TargetHorizontalAngle - HorizontalAngle2) % 6.283185307179586

    self.HorizontalAngle = HorizontalAngle + math.clamp(
        2 * v2 % 6.283185307179586 - v2,
        -self.MaxDHorizontalAngle * dt,
        self.MaxDHorizontalAngle * dt
    )

    local horizontalAngle = self.SpringHorizontalAngle:SetTarget(self.HorizontalAngle)

    self.VerticalAngle = math.clamp(
        self.VerticalAngle + math.clamp(
            self.TargetVerticalAngle - self.VerticalAngle,
            -self.MaxDVerticalAngle * dt,
            self.MaxDVerticalAngle * dt
        ),
        -0.9424777960769379,
        1.5707963267948966
    )

    local verticalAngle = self.SpringVerticalAngle:SetTarget(self.VerticalAngle)

    TurretUtils.updateModel(self.MotorBase, self.MotorArm, horizontalAngle, verticalAngle)

    local shoot = self.SpringShoot:Update()

    self.MotorBarrel.C1 = self.MotorBarrel.C0:Inverse() * CFrame.new(0, 0, shoot) * self.MotorBarrel.C0

    local ShootHz = self:GetShootHz()

    if self.Target and now - self.LastShoot > 1 / ShootHz then
        self.LastShoot = now

        if self.Model:GetAttribute(TurretConsts.USE_LASER_ATTR_NAME) == true then
            self:ShootLaser()
        else
            self:ShootRocket()
        end
    end
end

function Turret.GetShootHz(self)
    return self.Model:GetAttribute(TurretConsts.SHOOT_HZ_ATTR_NAME) or 0.6666666666666666
end

function Turret.ShootRocket(self)
    self.SpringShoot:Accelerate(100)
    self.SpringVerticalAngle:Accelerate(1)
    self.SpringHorizontalAngle:Accelerate(-1)

    local Tip = self.Model.Arm.Tip

    Audio.ObjectLocal(Tip, 2205008075, {
        Volume = 1
    })

    local TipPosition = Tip.Position
    local LookVector = Tip.CFrame.LookVector

    self.RocketWorld:Launch(TipPosition, LookVector, 400)
end

function Turret.ShootLaser(self)
    self.SpringShoot:Accelerate(50)
    self.SpringVerticalAngle:Accelerate(1)
    self.SpringHorizontalAngle:Accelerate(-1)

    local maid = Maid.new()
    local Part = Instance.new("Part")

    Part.Anchored = true
    Part.CanCollide = false
    Part.CanQuery = false
    Part.CanTouch = false
    Part.Transparency = 0
    Part.Color = Color3.fromRGB(181, 113, 102)
    Part.CastShadow = false
    Part.Material = Enum.Material.Neon
    Part.TopSurface = Enum.SurfaceType.Smooth
    Part.BottomSurface = Enum.SurfaceType.Smooth
    maid:GiveTask(Part)
    self.Maid.laserMaid = maid

    local duration = 1 / self:GetShootHz() * 0.5
    local Tip = self.Model.Arm.Tip
    local Vehicles = workspace:FindFirstChild("Vehicles")

    local function updateLaserToTarget(p10: vector)
        local raycastParams = RaycastParams.new()

        raycastParams.FilterType = Enum.RaycastFilterType.Exclude
        raycastParams.FilterDescendantsInstances = { self.Model, Vehicles }
        raycastParams.IgnoreWater = true

        local v3 = p10 - Tip.Position
        local hit = Raycast.collidable(Tip.Position, v3.Unit, v3.Magnitude, raycastParams, function(part)
            if part:GetAttribute("InvisibleToBullets") == true then
                return false
            end

            if part.CanCollide then
                return true
            end

            return false
        end)

        if hit then
            p10 = hit.Position
            v3 = p10 - Tip.Position
        end

        local Magnitude = v3.Magnitude

        Part.Size = Vector3.new(0.5, 0.5, Magnitude)

        local now = os.clock()

        Part.CFrame = CFrame.new(Vector3.new(0, 0, 0), v3.Unit) * CFrame.new(0, 0, -Magnitude / 2) * CFrame.Angles(0, 0, now * 20 % 6.283185307179586) + Tip.Position

        if not self.shoot1Sound then
            self.shoot1Sound = Audio.ObjectLocal(Tip, 11793588989, {
                Volume = 0.6,
                RollOffMaxDistance = 1280
            })
            self.Maid:GiveTask(function()
                self.shoot1Sound:Destroy()
                self.shoot1Sound = nil
            end)
        else
            self.shoot1Sound:Play()
        end

        if not self.laserLoop then
            self.laserLoop = Audio.ObjectLocal(Tip, 11793547887, {
                Looped = true,
                Volume = 0.5,
                RollOffMaxDistance = 1280
            })
            self.Maid:GiveTask(function()
                self.laserLoop:Destroy()
                self.laserLoop = nil
            end)
        else
            self.laserLoop:Play()
        end

        task.delay(duration, function()
            self.laserLoop:Stop()
        end)

        local rootPart = CharacterUtils.getRootPart(Players.LocalPlayer.Character)

        if rootPart then
            local _, v4 = GeomUtils.closestPointOnLine(self.Model.Arm.Tip.Position, v3, rootPart.Position)

            if v4 < 8 and os.clock() - self.LastHit >= 1 / self:GetShootHz() then
                self.LastHit = os.clock()
                self.onLocalPlayerHit:Fire(Players.LocalPlayer)
            end
        end
    end

    updateLaserToTarget(Tip.Position + Vector3.new(0.01, 0.01, 0.01))
    Part.Parent = workspace

    local startTime = os.clock()

    maid:GiveTask(RunService.Heartbeat:Connect(function()
        if not self.Target then
            self.Maid.laserMaid = nil

            return
        end

        local elapsed = os.clock() - startTime

        if duration <= elapsed then
            elapsed = duration
        end

        local alpha = elapsed / duration

        updateLaserToTarget(Tip.Position:Lerp(self.Target, (math.clamp(alpha * 5, 0, 1))))

        if elapsed == duration then
            self.Maid.laserMaid = nil
        end
    end))
end

function Turret.Destroy(self)
    self.Maid:Destroy()
    self.Maid = nil
end

return Turret
