local CurrentCamera = workspace.CurrentCamera
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ForcefieldConsts = require(ReplicatedStorage.Forcefield.ForcefieldConsts)
local SimulatedPhysicsProjectile = require(ReplicatedStorage.Module.SimulatedPhysicsProjectile)
local ForcefieldService = require(ReplicatedStorage.Forcefield.ForcefieldService)
local DisplayDamage = require(ReplicatedStorage.Game.DisplayDamage)
local R15IKv2 = require(ReplicatedStorage.Module.R15IKv2)
local Joint = require(ReplicatedStorage.Std.Joint)
local Audio = require(ReplicatedStorage.Std.Audio)
local Spring = require(ReplicatedStorage.Std.Spring)
local InventoryItemUtils = require(ReplicatedStorage.Inventory.InventoryItemUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local Interval = require(ReplicatedStorage.Std.Interval)
local String = require(ReplicatedStorage.Std.String)
local Raycast = require(ReplicatedStorage.Std.Raycast)
local Item = require(script.Parent.Item)

local function RandomVector()
    return Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1).Unit
end

local function Ease_OutBack(p1)
    return 1 + (p1 - 1) * (p1 - 1) * (-1 + p1 + 1.70158 * p1)
end

local function Ease_InOutQuad(p2)
    return p2 < 0.5 and 2 * p2 * p2 or -1 - 2 * (p2 - 2) * p2
end

local Event
local ForcefieldLauncher = require(ReplicatedStorage.Game.ItemConfig.ForcefieldLauncher)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local t1 = {}

t1.__index = t1

function t1.new(p3: boolean)
    local self = setmetatable({}, t1)

    self.maid = Maid.new()

    local clone = ReplicatedStorage.Resource.ForcefieldMesh:Clone()

    clone.Size = Vector3.new(0, 0, 0)
    self.MeshPartForcefield = clone

    local Part = Instance.new("Part")

    Part.Anchored = true
    Part.CanCollide = false
    Part.Color = Color3.fromRGB(255, 0, 255)
    Part.Transparency = 0.7
    Part.Shape = Enum.PartType.Ball
    Part.TopSurface = 0
    Part.BottomSurface = 0
    Part.Size = Vector3.new(0, 0, 0)
    self.PartShell = Part
    self.Radius = ForcefieldConsts.RADIUS
    self.Local = p3

    return self
end

function t1:AttemptLaunch(position, position2)
    local simulatedPhysicsProjectile = SimulatedPhysicsProjectile.new(position)

    simulatedPhysicsProjectile:HitTargetWithSpeed(position2, 75, false)
    self.PartShell.Parent = workspace

    local NextInstantCollision, NextInstantCollision2 = simulatedPhysicsProjectile:CalculateNextInstantCollision(0.03333333333333333)

    if not ForcefieldService.getIsPositionAllowed(NextInstantCollision) then
        return false
    end

    local startTime = os.clock()
    local connection

    connection = RunService.Heartbeat:Connect(function()
        local v1 = math.min((os.clock() - startTime) * 5, 1)
        local v2, v3 = simulatedPhysicsProjectile:Update()

        self.PartShell.Size = Vector3.new(v1, v1, v1)

        local position = v2 - Vector3.new(0, self.Radius, 0)

        self.PartShell.CFrame = CFrame.new(position)

        if NextInstantCollision2 < simulatedPhysicsProjectile:GetElapsed() or v3 then
            connection:Disconnect()

            local forcefieldId = String.base85UUID(10)
            local ServerTimeNow = workspace:GetServerTimeNow()

            self:Grow(position, forcefieldId, ServerTimeNow)
            -- decoded: "avyzcs3h"
            Event:FireServer(
                "a" .. "" .. ("hlqczyvr4se"):sub(4, 7):reverse():reverse():reverse() .. "" .. "s3h",
                position,
                forcefieldId,
                ServerTimeNow
            )
        end
    end)

    return true
end

function t1:SetSize(p6)
    local v4 = 1 + (p6 - 1) * (p6 - 1) * (-1 + p6 + 1.70158 * p6)
    local Radius = self.Radius
    local size = Vector3.new(v4 * Radius * 2, v4 * Radius * 2, v4 * Radius * 2)
    local cframe2 = CFrame.new(self.Position)
    local v5 = p6 < 0.5 and 2 * p6 * p6 or -1 - 2 * (p6 - 2) * p6
    local cframe = cframe2 * CFrame.Angles(0, v5 * 3.141592653589793, 0) + Vector3.new(0, v4 * self.Radius, 0)

    self.PartShell.Size = size * 1.075
    self.PartShell.CFrame = cframe
    self.MeshPartForcefield.Size = size
    self.MeshPartForcefield.CFrame = cframe
end

function t1:Grow(position, forcefieldId, p8)
    self.Position = position
    self.PartShell.Parent = workspace
    self.MeshPartForcefield.Parent = workspace

    local startTime = os.clock()
    local connection

    connection = RunService.Heartbeat:Connect(function(_)
        local size = (os.clock() - startTime) * 2

        self:SetSize(size)

        if size > 1 then
            connection:Disconnect()
        end
    end)
    self.maid:GiveTask(connection)

    if not ForcefieldService.add(self.Position + Vector3.new(0, self.Radius, 0), self.Radius, forcefieldId) then
        self:Destroy()
    else
        self.ForcefieldId = forcefieldId

        local healthUpdateRemote = ReplicatedStorage.Forcefield:FindFirstChild(ForcefieldConsts.HEALTH_UPDATE_REMOTE_NAME)
        local STARTING_HEALTH = ForcefieldConsts.STARTING_HEALTH

        self.maid:GiveTask(healthUpdateRemote.OnClientEvent:Connect(function(player, p10, p11)
            if p10 ~= forcefieldId then
                return
            end

            if Players.LocalPlayer == player or self.Local then
                local didPopVehicleTires = p11 <= 0

                DisplayDamage.draw(p10, self.PartShell, STARTING_HEALTH - p11, {
                    isVehicleDamage = true,
                    didPopVehicleTires = didPopVehicleTires
                })
            end

            STARTING_HEALTH = p11

            if p11 <= 0 then
                local ServerTimeNow = workspace:GetServerTimeNow()

                if ServerTimeNow - p8 >= ForcefieldLauncher.MinShieldDuration then
                    self:Shrink()

                    return
                end

                local duration = ForcefieldLauncher.MinShieldDuration - (ServerTimeNow - p8)

                self.maid.shrinkTask = task.delay(duration, function()
                    self:Shrink()
                end)
                p11 = 0
            end

            local transparency = 0.7 + 0.20000000000000007 * (1 - p11 / ForcefieldConsts.STARTING_HEALTH)
            local tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, true)
            local tween = TweenService:Create(self.PartShell, tweenInfo, {
                Transparency = transparency - 0.3
            })

            self.maid.transparencyHitFlicker = tween
            self.PartShell.Transparency = transparency
            tween:Play()
            self.maid.afterTween = task.delay(0.1, function()
                self.PartShell.Transparency = transparency
            end)
        end))
        self.maid:GiveTask(task.delay(ForcefieldLauncher.MaxShieldDuration, function()
            self:Shrink()
        end))
        Audio.ObjectLocal(self.PartShell, 4058366615)
        Audio.ObjectLocal(self.PartShell, 9058693376, {
            Looped = true,
            MaxDistance = 128,
            Volume = 0.2
        })
    end
end

function t1:Shrink()
    if self.isShrinking then
        return
    end

    self.isShrinking = true

    local startTime = os.clock()

    self.maid:GiveTask(RunService.Heartbeat:Connect(function(_)
        local v6 = (os.clock() - startTime) * 2

        self:SetSize(1 - v6)

        if v6 > 1 then
            self:Destroy()
        end
    end))
    assert(ForcefieldService.removeById(self.ForcefieldId))
    self.ForcefieldId = nil
end

function t1:Destroy()
    self.PartShell:Destroy()
    self.PartShell = nil
    self.MeshPartForcefield:Destroy()
    self.MeshPartForcefield = nil
    self.maid:Destroy()
    self = nil
end

local ForcefieldLauncher2 = {}

ForcefieldLauncher2.__ClassName = "ForcefieldLauncher"
ForcefieldLauncher2.__index = ForcefieldLauncher2
setmetatable(ForcefieldLauncher2, Item)

function ForcefieldLauncher2.Init(self)
    Event = self.Event

    local em = self.em

    function em.avyzcs3h(p16, position, forcefieldId, p17)
        assert(p16)
        assert(position)
        t1.new():Grow(position, forcefieldId, p17)
    end
end

function ForcefieldLauncher2.new(p18, inventoryItemValue, p19)
    local self = Item.new(p18, p19)

    setmetatable(self, ForcefieldLauncher2)
    self.Config = ForcefieldLauncher
    self.inventoryItemValue = inventoryItemValue

    if not InventoryItemUtils.getAttr(self.inventoryItemValue, "LastShoot") then
        InventoryItemUtils.setAttr(self.inventoryItemValue, "LastShoot", 0)
    end

    if self.Local then
        self.SpringCamera = Spring.new(Vector3.new(), Vector3.new(), 0.6, 70)
    end

    self.IK = R15IKv2.BuildPacketArms(self.Character)
    self:SetupModel()
    self:AttachModelToPlayer()
    self.Maid:GiveTask(RunService.Stepped:Connect(function()
        self:Stepped()
    end))
    self.Maid:GiveTask(RunService.RenderStepped:Connect(function()
        self:RenderStepped()
    end))

    if self.Local then
        local v7 = InventoryItemUtils.getAttr(self.inventoryItemValue, "NextShootPossible") or 0
        local now = os.clock()

        if now < v7 then
            local v9 = v7 - now

            self:StartReloadProgressCircle(
                self.Config.Reload + self.Config.MaxShieldDuration,
                os.clock() - (self.Config.Reload + self.Config.MaxShieldDuration - v9)
            )
        end

        local v8 = now < v7

        self.Maid:GiveTask(Interval.every(0.5):Connect(function()
            local v10 = (InventoryItemUtils.getAttr(self.inventoryItemValue, "NextShootPossible") or 0) > os.clock()

            if v10 ~= v8 then
                v8 = v10

                if not v10 then
                    Audio.ObjectLocal(self.Center, 16663715207)
                end
            end
        end))
    end

    return self
end

function ForcefieldLauncher2.SetupModel(self)
    local name = InventoryItemUtils.getName(self.inventoryItemValue)
    local child = ReplicatedStorage.Resource.ItemSystem.Models:FindFirstChild(name)

    if child == nil then
        error(("Could not find model for item `%s`"):format(name))
    end

    local clone = child:Clone()

    self.Model = clone

    local Center = clone.Skeleton.Center

    self.Center = Center
    Joint.WeldAllTo(clone, Center)
    self.Maid:GiveTask(function()
        self.Model:Destroy()
        self.Model = nil
    end)
end

function ForcefieldLauncher2.AttachModelToPlayer(self)
    local UpperTorso = self.UpperTorso

    self.Center.CFrame = UpperTorso.CFrame

    local motor = Joint.BlankMotor(self.Center, UpperTorso)

    self.Model.Parent = workspace.Items
    self.Motor = motor
    self.Motor.C1 = CFrame.new(1.2, 0, -1.5)
    self.Maid:GiveTask(function()
        self.Motor:Destroy()
        self.Motor = nil
    end)
end

function ForcefieldLauncher2.RenderStepped(self)
    if self.Local then
        local camera = self.SpringCamera:Update()
        local p = CurrentCamera.CFrame.p
        local v11 = CurrentCamera.CFrame * Vector3.new(0, 0, -2)

        CurrentCamera.CFrame = CFrame.new(p, v11 + camera)
    end
end

function ForcefieldLauncher2.Stepped(self)
    local IK = self.IK

    IK.RightArm = self.Center.CFrame * Vector3.new(0, 0, 0.2)
    R15IKv2.Arms(IK)
    IK.LeftWrist.Transform = CFrame.new()
    IK.RightWrist.Transform = CFrame.new()
end

function ForcefieldLauncher2.GetMouseLocation(self)
    if not InputUtils.isTouch() then
        return (UserInputService:GetMouseLocation())
    end

    local ViewportSize = CurrentCamera.ViewportSize
    local MobileMouseHeightScalar = self.Config.MobileMouseHeightScalar or 0.5

    return (Vector3.new(ViewportSize.X * 0.5, ViewportSize.Y * MobileMouseHeightScalar, 0))
end

function ForcefieldLauncher2.ShootBegin(self)
    local MouseLocation = self:GetMouseLocation()
    local ray = CurrentCamera:ViewportPointToRay(MouseLocation.x, MouseLocation.y)
    local TipPosition = self.Model.Skeleton.Tip.Position
    local v12 = ray.Origin + ray.Direction * math.max(0, (TipPosition - ray.Origin):Dot(ray.Direction))
    local raycastParams = RaycastParams.new()

    raycastParams.FilterDescendantsInstances = { self.Character, self.Model }

    local hit = Raycast.collidable(v12, ray.Direction, 200, raycastParams, function(part)
        if part:GetAttribute("InvisibleToBullets") == true then
            return false
        end

        return part.CanCollide
    end)
    local Position2 = if hit then hit.Position else v12 + ray.Direction * 200
    local now = os.clock()

    if now < (InventoryItemUtils.getAttr(self.inventoryItemValue, "NextShootPossible") or 0) then
        Audio.ObjectLocal(self.Center, 4058365633)

        return
    end

    local Tip = self.Model.Skeleton.Tip
    local Tip_2Position = Tip.Position

    Audio.ObjectLocal(Tip, 16652902101)
    self.SpringCamera:Accelerate(Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1).Unit * 30)

    local v13 = t1.new(self.Local):AttemptLaunch(Tip_2Position, Position2)
    local v14 = now + self.Config.Reload

    if v13 then
        v14 += self.Config.MaxShieldDuration
    end

    self:StartReloadProgressCircle(self.Config.Reload + self.Config.MaxShieldDuration, os.clock())
    InventoryItemUtils.setAttr(self.inventoryItemValue, "NextShootPossible", v14)
end

function ForcefieldLauncher2.InputBegan(self, input, p27)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonR2 then
        self:ShootBegin()
    end

    Item.InputBegan(self, input, p27)
end

function ForcefieldLauncher2.InputEnded(_)
end

return ForcefieldLauncher2
