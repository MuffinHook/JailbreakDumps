local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GunUtils = require(ReplicatedStorage.Game.GunShop.GunUtils)
local GunSystemConsts = require(ReplicatedStorage.Game.ItemSystem.GunSystemConsts)
local Joint = require(ReplicatedStorage.Std.Joint)
local Spring = require(ReplicatedStorage.Std.Spring)
local R15IKv2 = require(ReplicatedStorage.Module.R15IKv2)
local InventoryItemUtils = require(ReplicatedStorage.Inventory.InventoryItemUtils)
local Item = require(script.Parent.Item)
local cframe = CFrame.new()

local function FromAxisAngle(axisAngle)
    local x = axisAngle.x
    local y = axisAngle.y
    local z = axisAngle.z
    local v1 = (x * x + y * y + z * z) ^ 0.5

    if v1 > 1e-5 then
        local v2 = math.sin(v1 * 0.5) / v1

        return CFrame.new(0, 0, 0, v2 * x, v2 * y, v2 * z, (math.cos(v1 * 0.5)))
    end

    return cframe
end

local Melee = {}

Melee.__ClassName = "Melee"
Melee.__index = Melee
setmetatable(Melee, Item)

function Melee.new(p1, inventoryItemValue, config, p2)
    local self = Item.new(p1, p2)

    setmetatable(self, Melee)
    self.Config = config
    self.inventoryItemValue = inventoryItemValue
    self.IK = R15IKv2.BuildPacketArms(self.Character)
    self.IsEquipping = false
    self:SetupModel()
    self:AttachModelToPlayer()
    self:SetupSprings(p2)
    self:Equip()

    return self
end

function Melee.Equip(self)
    local name = InventoryItemUtils.getName(self.inventoryItemValue)
    local duration = GunUtils.getEquipTime(name) or GunSystemConsts.GUN_EQUIP_TIME

    if GunUtils.getShouldAddEquipTime(self) and duration > 0 then
        self.IsEquipping = true
        self:StartReloadProgressCircle(duration)
        self.maid:GiveTask(task.delay(duration, function()
            self.IsEquipping = false
        end))
    end

    self.Maid:GiveTask(RunService.Heartbeat:Connect(function()
        self:Heartbeat()
    end))
    self.Maid:GiveTask(RunService.Stepped:Connect(function()
        self:Stepped()
    end))
end

function Melee.SetupSprings(self, p5)
    if self.Local and p5 and p5.SpringItemOffset then
        self.SpringItemOffset = p5.SpringItemOffset
        self.SpringItemOffset.Damp = 0.85
        self.SpringItemOffset.Freq = 8
        self.SpringItemOffset:SetTarget(self.Config.Motion.Hip.Springs.ItemOffset)
    else
        self.SpringItemOffset = Spring.new(self.Config.Motion.Hip.Springs.ItemOffset, Vector3.new(), 0.85, 8)
    end

    if self.Local and p5 and p5.SpringItemRotation then
        self.SpringItemRotation = p5.SpringItemRotation
        self.SpringItemRotation.Damp = 0.85
        self.SpringItemRotation.Freq = 8
        self.SpringItemRotation:SetTarget(self.Config.Motion.Hip.Springs.ItemRotation)
    else
        self.SpringItemRotation = Spring.new(self.Config.Motion.Hip.Springs.ItemRotation, Vector3.new(), 0.85, 8)
    end

    if self.Local and p5 and p5.SpringNeckRotation then
        self.SpringNeckRotation = p5.SpringNeckRotation
        self.SpringNeckRotation.Damp = 0.85
        self.SpringNeckRotation.Freq = 8
        self.SpringNeckRotation:SetTarget(self.Config.Motion.Hip.Springs.NeckRotation)
    else
        self.SpringNeckRotation = Spring.new(self.Config.Motion.Hip.Springs.NeckRotation, Vector3.new(), 0.85, 8)
    end

    if self.Local and p5 and p5.SpringWaistRotation then
        self.SpringWaistRotation = p5.SpringWaistRotation
        self.SpringWaistRotation.Damp = 0.85
        self.SpringWaistRotation.Freq = 8
        self.SpringWaistRotation:SetTarget(self.Config.Motion.Hip.Springs.WaistRotation)
    else
        self.SpringWaistRotation = Spring.new(self.Config.Motion.Hip.Springs.WaistRotation, Vector3.new(), 0.85, 8)
    end
end

function Melee.SetupModel(self)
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

function Melee.AttachModelToPlayer(self)
    local UpperTorso = self.UpperTorso

    self.Center.CFrame = UpperTorso.CFrame

    local motor = Joint.BlankMotor(self.Center, UpperTorso)

    self.Model.Parent = workspace.Items
    self.Motor = motor
    self.Maid:GiveTask(function()
        self.Motor:Destroy()
        self.Motor = nil
    end)
end

function Melee.SwingLunge(self)
    error("TODO: Implement")
end

function Melee.SwingSwoosh(self)
    error("TODO: Implement")
end

function Melee.Heartbeat(self)
    local itemOffset = self.SpringItemOffset:Update()
    local v3 = FromAxisAngle((self.SpringItemRotation:Update()))

    self.Motor.C1 = CFrame.new(itemOffset) * v3 * CFrame.new(1.6, 1, -1.5) * self.JointWaist.C1
    self.JointWaistTransform = FromAxisAngle((self.SpringWaistRotation:Update()))
    self.JointNeckTransform = FromAxisAngle((self.SpringNeckRotation:Update()))
end

function Melee.Stepped(self)
    if self.JointWaistTransform then
        self.JointWaist.Transform = self.JointWaistTransform * self.JointWaist.Transform
        self.JointNeck.Transform = self.JointNeckTransform * self.JointNeck.Transform
    end

    local IK = self.IK

    IK.RightArm = self.Center.CFrame * Vector3.new(0, 0, 0.2)
    R15IKv2.Arms(IK)
    IK.LeftWrist.Transform = CFrame.new()
    IK.RightWrist.Transform = CFrame.Angles(0, -0.3, 0)
end

function Melee._getLastUse(self)
    return self.Model:GetAttribute("LastUse") or 0
end

function Melee.Swing(self, input)
    if self.IsEquipping then
        return false
    end

    local ServerTimeNow = workspace:GetServerTimeNow()

    if ServerTimeNow - self:_getLastUse() < self.Config.ReloadTime then
        return false
    end

    self.Model:SetAttribute("LastUse", ServerTimeNow)
    GunUtils.setLastShotTime(self.Player, ServerTimeNow)

    if math.random() > 0.8 then
        self:SwingLunge()
    else
        self:SwingSwoosh()
    end

    if self.Local then
        self:BroadcastInputBegan(input)
    end
end

function Melee.ShootBegin(self, input)
    self:Swing(input)
end

function Melee.InputBegan(self, input, p16)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonR2 then
        self:ShootBegin(input)
    end

    Item.InputBegan(self, input, p16)
end

function Melee.InputEnded(_, _, _)
end

return Melee
