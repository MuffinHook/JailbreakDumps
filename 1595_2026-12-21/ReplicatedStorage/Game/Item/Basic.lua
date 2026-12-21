local CurrentCamera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RayCast = require(ReplicatedStorage.Module.RayCast)
local Spring = require(ReplicatedStorage.Std.Spring)
local Joint = require(ReplicatedStorage.Std.Joint)
local R15IKv2 = require(ReplicatedStorage.Module.R15IKv2)
local InventoryItemUtils = require(ReplicatedStorage.Inventory.InventoryItemUtils)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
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

local Basic = {}

Basic.__ClassName = "Basic"
Basic.__index = Basic
setmetatable(Basic, Item)

function Basic.new(p1, inventoryItemValue, config, p2)
    local self = Item.new(p1, p2)

    setmetatable(self, Basic)
    self.inventoryItemValue = inventoryItemValue
    self.Config = config
    self.DoNotHide = true
    self:SetupModel()
    self:AttachModelToPlayer()
    self:SetupSprings()
    self:Equip()

    return self
end

function Basic.SetupModel(self)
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

function Basic.SetupArmWelds(self)
    Joint.Weld(self.Model.Skeleton.LeftArm, self.Center)
    Joint.Weld(self.Model.Skeleton.RightArm, self.Center)
    self.Model.Skeleton.LeftArm.Anchored = false
    self.Model.Skeleton.RightArm.Anchored = false
end

function Basic.AttachModelToPlayer(self)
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

function Basic.Equip(self)
    self.IK = R15IKv2.BuildPacketArms(self.Character)
    self.Maid:GiveTask(RunService.Stepped:Connect(function()
        self:Stepped()
    end))
    self.Maid:GiveTask(RunService.Heartbeat:Connect(function()
        self:Heartbeat()
    end))
end

function Basic.GetRightArmPosition(self)
    return self.Model.Skeleton.RightArm.Position
end

function Basic.GetLeftArmPosition(self)
    return self.Model.Skeleton.LeftArm.Position
end

function Basic.UpdateArmIK(self)
    local IK = self.IK

    IK.RightArm = self:GetRightArmPosition()
    IK.LeftArm = self:GetLeftArmPosition()
    IK.RightAngle = self.Config.Motion.RightElbowAngle
    IK.LeftAngle = self.Config.Motion.LeftElbowAngle
end

function Basic.ComputeArmJoints(self)
    self:UpdateArmIK()
    R15IKv2.ComputeArms(self.IK)
end

function Basic.ApplyArmJoints(self)
    local IK = self.IK

    R15IKv2.ApplyArms(IK)

    if self.Config.Motion.RightWristRotation then
        IK.RightWrist.Transform = self.Config.Motion.RightWristRotation
    end

    if self.Config.Motion.LeftWristRotation then
        IK.LeftWrist.Transform = self.Config.Motion.LeftWristRotation
    end
end

function Basic.Stepped(self)
    if self.JointWaistTransform then
        self.JointWaist.Transform = self.JointWaistTransform * self.JointWaist.Transform
        self.JointNeck.Transform = self.JointNeckTransform * self.JointNeck.Transform
    end

    self:ApplyArmJoints()
end

function Basic.Heartbeat(self)
    local itemOffset = self.SpringItemOffset:Update()
    local v3 = FromAxisAngle((self.SpringItemRotation:Update()))

    self.Motor.C1 = v3 * CFrame.new(itemOffset) * self.JointWaist.C1
    self.JointWaistTransform = FromAxisAngle((self.SpringWaistRotation:Update()))
    self.JointNeckTransform = FromAxisAngle((self.SpringNeckRotation:Update()))
    self:ComputeArmJoints()
end

function Basic.TransformLocalMousePosition(self, position)
    return position
end

function Basic.GetMouseLocation(self)
    if InputUtils.isGamepad() then
        local ViewportSize = workspace.CurrentCamera.ViewportSize

        return (Vector3.new(ViewportSize.X * 0.5, ViewportSize.Y * 0.5, 0))
    end

    return (UserInputService:GetMouseLocation())
end

function Basic.UpdateMousePosition(self)
    local mousePosition

    if self.Local then
        local MouseLocation = self:GetMouseLocation()
        local ray = CurrentCamera:ViewportPointToRay(MouseLocation.x, MouseLocation.y)
        local _, position = RayCast.RayIgnoreNonCollideWithIgnoreList(ray.Origin, ray.Direction, 999, self.IgnoreList)

        mousePosition = self:TransformLocalMousePosition(position)
    end

    self.MousePosition = mousePosition
end

function Basic.SetupSprings(self, p18)
    if self.Local and p18 and p18.SpringItemOffset then
        self.SpringItemOffset = p18.SpringItemOffset
        self.SpringItemOffset.Damp = 0.9
        self.SpringItemOffset.Freq = 20
        self.SpringItemOffset:SetTarget(self.Config.Motion.Hip.Springs.ItemOffset)
    else
        self.SpringItemOffset = Spring.new(self.Config.Motion.Hip.Springs.ItemOffset, Vector3.new(), 0.9, 20)
    end

    if self.Local and p18 and p18.SpringItemRotation then
        self.SpringItemRotation = p18.SpringItemRotation
        self.SpringItemRotation.Damp = 0.9
        self.SpringItemRotation.Freq = 20
        self.SpringItemRotation:SetTarget(self.Config.Motion.Hip.Springs.ItemRotation)
    else
        self.SpringItemRotation = Spring.new(self.Config.Motion.Hip.Springs.ItemRotation, Vector3.new(), 0.9, 20)
    end

    if self.Local and p18 and p18.SpringNeckRotation then
        self.SpringNeckRotation = p18.SpringNeckRotation
        self.SpringNeckRotation.Damp = 0.9
        self.SpringNeckRotation.Freq = 20
        self.SpringNeckRotation:SetTarget(self.Config.Motion.Hip.Springs.NeckRotation)
    else
        self.SpringNeckRotation = Spring.new(self.Config.Motion.Hip.Springs.NeckRotation, Vector3.new(), 0.9, 20)
    end

    if self.Local and p18 and p18.SpringWaistRotation then
        self.SpringWaistRotation = p18.SpringWaistRotation
        self.SpringWaistRotation.Damp = 0.9
        self.SpringWaistRotation.Freq = 20
        self.SpringWaistRotation:SetTarget(self.Config.Motion.Hip.Springs.WaistRotation)
    else
        self.SpringWaistRotation = Spring.new(self.Config.Motion.Hip.Springs.WaistRotation, Vector3.new(), 0.9, 20)
    end
end

function Basic.InputBegan(self, input, p20)
    Item.InputBegan(self, input, p20)
end

return Basic
