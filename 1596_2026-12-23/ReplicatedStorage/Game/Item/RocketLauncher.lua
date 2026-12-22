local CurrentCamera = workspace.CurrentCamera
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HapticEffect = require(ReplicatedStorage.App.HapticEffect)
local ItemCamera = require(ReplicatedStorage.Game.ItemSystem.ItemCamera)
local Joint = require(ReplicatedStorage.Std.Joint)
local Audio = require(ReplicatedStorage.Std.Audio)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local GunSystemConsts = require(ReplicatedStorage.Game.ItemSystem.GunSystemConsts)
local Notification = require(ReplicatedStorage.Game.Notification)
local JetConsts = require(ReplicatedStorage.Game.Plane.JetConsts)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local InventoryItemUtils = require(ReplicatedStorage.Inventory.InventoryItemUtils)
local NetObjPoolBinder = require(ReplicatedStorage.NetObjPool.NetObjPoolBinder)
local RocketLauncherConsts = require(ReplicatedStorage.RocketLauncher.RocketLauncherConsts)
require(ReplicatedStorage.RocketLauncher.RocketLauncherUtils)
local SeekingMissileBinder = require(ReplicatedStorage.SeekingMissile.SeekingMissileBinder)
local Interval = require(ReplicatedStorage.Std.Interval)
local Raycast = require(ReplicatedStorage.Std.Raycast)
local Gun = require(script.Parent.Gun)

local function RandomVector()
    return Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1).Unit
end

local function attemptSetSightColor(p1, imageColor3)
    local PlaneGui = p1.PlaneGui
    local now = os.clock()

    if not p1.lastSightsColorChange then
        p1.lastSightsColorChange = 0
    end

    if now - p1.lastSightsColorChange < 0.1 or PlaneGui.Sights.ImageColor3 == imageColor3 then
        return
    end

    p1.lastSightsColorChange = now
    PlaneGui.Sights.ImageColor3 = imageColor3
end

local function GetTargetPart(self)
    local Tip = self.Model:FindFirstChild("Skeleton"):FindFirstChild("Tip")
    local TipPosition = Tip.Position
    local LookVector = Tip.CFrame.LookVector
    local Tagged = CollectionService:GetTagged(JetConsts.SEEKING_LOCK_TAG_NAME)
    local targetPart = self.targetPart

    if targetPart
        and not CollectionService:HasTag(targetPart, JetConsts.SEEKING_LOCK_TAG_NAME)
        and targetPart:IsDescendantOf(workspace)
        and self.targetPartLastTaggedAt
        and os.clock() - self.targetPartLastTaggedAt <= JetConsts.SEEKING_LOCK_UNTAGGED_GRACE_DURATION then
        table.insert(Tagged, targetPart)
    end

    local n1 = 0.9659258262890683
    local v1

    for _, v2 in Tagged do
        local parentModel = VehicleUtils.getParentModel(v2)

        if parentModel then
            local vehicleMake = VehicleUtils.getVehicleMakeFromModel(parentModel)

            if (VehicleUtils.getVehicleDataForMake(vehicleMake).Type == "Heli"
                or vehicleMake == "Jet"
                or vehicleMake == "Stunt")
                and not v2:IsDescendantOf(self.Model) then
                local v3 = v2.Position - TipPosition

                if v3.Magnitude < 768 then
                    local dot = v3.Unit:Dot(LookVector)

                    if n1 <= dot then
                        n1 = dot
                        v1 = v2
                    end
                end
            end
        elseif not v2:IsDescendantOf(self.Model) then
            local v3 = v2.Position - TipPosition

            if v3.Magnitude < 768 then
                local dot = v3.Unit:Dot(LookVector)

                if n1 <= dot then
                    n1 = dot
                    v1 = v2
                end
            end
        end
    end

    return v1
end

local RocketLauncher = {}

RocketLauncher.__ClassName = "RocketLauncher"
RocketLauncher.__index = RocketLauncher
setmetatable(RocketLauncher, Gun)

function RocketLauncher.new(p3, p4, p5)
    local self = Gun.new(p3, p4, p5)

    setmetatable(self, RocketLauncher)
    self:Setup(p5)
    self.maid = self.Maid
    self.Maid:GiveTask(RxInstanceUtils.observeOneChildNamed(self.inventoryItemValue, GunSystemConsts.SHOOT_REMOTE_NAME, function(remote, maid)
        maid:GiveTask(remote.OnClientEvent:Connect(function(p6, p7, p8)
            self:Shoot(p6, p7, p8)
        end))
    end))
    self.Maid:GiveTask(Interval.every(0.3333333333333333):Connect(function()
        local TargetPart = GetTargetPart(self)

        if TargetPart ~= self.targetPart then
            self.targetPart = TargetPart

            if TargetPart ~= nil then
                self.targetPartFoundAt = os.clock()
            end
        end

        if TargetPart and CollectionService:HasTag(TargetPart, JetConsts.SEEKING_LOCK_TAG_NAME) then
            self.targetPartLastTaggedAt = os.clock()
        end
    end))

    if self.Local then
        local clone = ReplicatedStorage.Resource.Plane.PlaneGui:Clone()

        self.PlaneGui = clone
        clone.Sights.Size = UDim2.new(0.08, 0, 0.08, 0)
        clone.Parent = Players.LocalPlayer.PlayerGui
        self.maid:GiveTask(clone)

        local v4 = true
        local n2 = 0
        local v5 = false

        self.Maid:GiveTask(RunService.Heartbeat:Connect(function()
            local now = os.clock()
            local targetPart = self.targetPart
            local Position = if targetPart then targetPart.Position else nil

            if Position then
                local screenPoint = CurrentCamera:WorldToScreenPoint(Position)

                clone.Sights.Position = UDim2.new(0, screenPoint.X, 0, screenPoint.Y)

                local elapsed = now - self.targetPartFoundAt
                local SEEKING_LOCK_MIN_DURATION = RocketLauncherConsts.SEEKING_LOCK_MIN_DURATION
                local v6 = math.cos(28.274333882308138 * math.sqrt(1 - math.min(elapsed / SEEKING_LOCK_MIN_DURATION, 1))) * 0.5 + 0.5

                clone.Sights.ImageTransparency = 1 - v6

                local v7 = n2 < v6

                if v7 ~= v4 then
                    v4 = v7

                    if v7 then
                        Audio.ObjectLocal(clone, 6602021732, {
                            Volume = 0.05,
                            Pitch = 1
                        })
                    end
                end

                n2 = v6

                if SEEKING_LOCK_MIN_DURATION <= elapsed then
                    if not v5 then
                        Audio.ObjectLocal(clone, 6602021732, {
                            Volume = 0.1,
                            Pitch = 1.2
                        })
                    end

                    v5 = true

                    local imageColor3 = Color3.new(1, 0, 0)
                    local PlaneGui = self.PlaneGui
                    local lastSightsColorChange = os.clock()

                    if not self.lastSightsColorChange then
                        self.lastSightsColorChange = 0
                    end

                    if not (lastSightsColorChange - self.lastSightsColorChange < 0.1)
                        and PlaneGui.Sights.ImageColor3 ~= imageColor3 then
                        self.lastSightsColorChange = lastSightsColorChange
                        PlaneGui.Sights.ImageColor3 = imageColor3
                    end
                else
                    v5 = false

                    local imageColor3 = Color3.new(1, 1, 1)
                    local PlaneGui = self.PlaneGui
                    local lastSightsColorChange = os.clock()

                    if not self.lastSightsColorChange then
                        self.lastSightsColorChange = 0
                    end

                    if not (lastSightsColorChange - self.lastSightsColorChange < 0.1)
                        and PlaneGui.Sights.ImageColor3 ~= imageColor3 then
                        self.lastSightsColorChange = lastSightsColorChange
                        PlaneGui.Sights.ImageColor3 = imageColor3
                    end
                end
            end

            clone.Sights.Visible = Position ~= nil
        end))
    end

    return self
end

function RocketLauncher.SetupShoot(_)
end

function RocketLauncher._shootBroadcast(_)
end

function RocketLauncher.SetupModel(self)
    Gun.SetupModel(self)
    Joint.Weld(self.Model.Skeleton.Rocket, self.BoundingBox)
    self.Model.Skeleton.Rocket.Anchored = false
end

function RocketLauncher.ShootLocal(self)
    if self.Local then
        HapticEffect.basic(0.5, 0.35)

        local v8 = math.clamp(20 / ItemCamera.GetCameraDistance(), 0.5, 1)

        self.SpringCamera:Accelerate(Vector3.new(1, 0, 0) * v8 * 10)
        self.CrossHair.Spring:Accelerate(900)
    end

    return true
end

function RocketLauncher.SetupBulletEmitter(_)
end

function RocketLauncher.LaunchRocket(self, origin, direction, speed)
    assert(origin, "missing origin")
    assert(direction, "missing direction")
    assert(speed, "missing speed")

    if self.Local then
        local LocalPlayer = Players.LocalPlayer
        local now = os.clock()
        local Position
        local Tip = self.Model:FindFirstChild("Skeleton"):FindFirstChild("Tip")
        local targetPart = if self.targetPart and now - self.targetPartFoundAt >= RocketLauncherConsts.SEEKING_LOCK_MIN_DURATION then self.targetPart else nil

        self.targetPartFoundAt = os.clock()

        if not targetPart then
            local raycastParams = RaycastParams.new()

            raycastParams.FilterDescendantsInstances = { self.Model, LocalPlayer.Character }

            local hit = Raycast.collidable(Tip.Position, Tip.CFrame.LookVector, 999, raycastParams)

            if hit then
                Position = hit.Position
            end
        end

        if not targetPart and not Position then
            Position = Tip.Position + Tip.CFrame.LookVector * 4096
        end

        local missileObjPool = self.inventoryItemValue:FindFirstChild(RocketLauncherConsts.MISSILE_OBJ_POOL_NAME)

        if not missileObjPool then
            warn("No missile pool obj available")
        else
            local v9 = NetObjPoolBinder:Get(missileObjPool):Get()

            if not v9 then
                warn("No missile available in pool")
            else
                local obj = v9.obj

                v9:SetActive(false)
                obj.CFrame = Tip.CFrame
                obj.Velocity = Tip.Velocity
                SeekingMissileBinder:Promise(obj):andThen(function(p15)
                    table.insert(p15.ignoreList, self.Model)

                    if LocalPlayer.Character then
                        table.insert(p15.ignoreList, LocalPlayer.Character)
                    end

                    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

                    if LocalVehiclePacket and LocalVehiclePacket.Model then
                        table.insert(p15.ignoreList, LocalVehiclePacket.Model)
                    end

                    p15.raycastParams.FilterDescendantsInstances = p15.ignoreList

                    if targetPart then
                        p15:SetTargetPart(targetPart)
                    else
                        p15:SetTargetPos(Position)
                    end
                end)

                local imageColor3 = Color3.new(0, 1, 0)
                local PlaneGui = self.PlaneGui
                local lastSightsColorChange = os.clock()

                if not self.lastSightsColorChange then
                    self.lastSightsColorChange = 0
                end

                if not (lastSightsColorChange - self.lastSightsColorChange < 0.1)
                    and PlaneGui.Sights.ImageColor3 ~= imageColor3 then
                    self.lastSightsColorChange = lastSightsColorChange
                    PlaneGui.Sights.ImageColor3 = imageColor3
                end

                self.inventoryItemValue:FindFirstChild(GunSystemConsts.SHOOT_REMOTE_NAME):FireServer(origin, direction, speed, obj)
            end
        end
    end
end

function RocketLauncher.Shoot(self)
    if self.IsEquipping then
        return false
    end

    local CFrame = self.Tip.CFrame

    Audio.ObjectLocal(self.Model.Skeleton.Rocket, self.Config.Sound.weapon_cannon_shot_04, {
        Volume = 1
    })

    if self.Local then
        self:ShootLocal()
        self:LaunchRocket(CFrame.p, CFrame.LookVector, self.Config.RocketSpeed)

        if InventoryItemUtils.getAttr(self.inventoryItemValue, "AmmoCurrentLocal") > 0 then
            self:StartReloadProgressCircle(1 / self.Config.FireFreq)
        end
    end

    return true
end

function RocketLauncher.ShootSound(self, p18)
    if p18 then
        Audio.ObjectLocal(self.Model.Skeleton.BoundingBox, self.Config.Sound.gun_pistol_dry_fire_01, {
            Volume = 0.6,
            Pitch = 1 + math.random() * 0.1 - 0.05
        })
        Notification.new({
            Text = "Visit a gun store to reload."
        })
    end
end

function RocketLauncher.ReloadDropAmmoSound(_)
end

function RocketLauncher.ReloadRefillAmmoSound(_)
end

function RocketLauncher.ReloadDropAmmoVisual(_)
end

function RocketLauncher.ReloadRefillAmmoVisual(_)
end

return RocketLauncher
