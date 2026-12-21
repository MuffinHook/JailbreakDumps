local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ItemCamera = require(ReplicatedStorage.Game.ItemSystem.ItemCamera)
local PartUtils = require(ReplicatedStorage.Std.PartUtils)
local Cameras = require(Players.LocalPlayer.PlayerScripts.PlayerModule):GetCameras()
local Basic = require(script.Parent.Basic)
local t1 = {}

t1.Motion = {
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(0, 0.6, -1.5),
            ItemRotation = Vector3.new(),
            NeckRotation = Vector3.new(),
            WaistRotation = Vector3.new()
        }
    },
    Eyes = {
        Springs = {
            ItemOffset = Vector3.new(0, 2.7, -1),
            NeckRotation = Vector3.new(0.2, 0, 0),
            WaistRotation = Vector3.new(-0.2, 0, 0),
            ItemRotation = Vector3.new()
        }
    },
    RightWristRotation = CFrame.new(),
    LeftWristRotation = CFrame.new()
}

local ScreenGui
local Binoculars = {}

Binoculars.__ClassName = "Binoculars"
Binoculars.__index = Binoculars
setmetatable(Binoculars, Basic)

function Binoculars.Init(self)
    ScreenGui = self.ScreenGui
end

function Binoculars.new(p2, p3, p4)
    local self = Basic.new(p2, p3, t1, p4)

    setmetatable(self, Binoculars)

    if self.Local then
        self.Maid:GiveTask(function()
            self:Hide()
        end)
    end

    return self
end

function Binoculars.Look(self)
    if self.Local then
        local xOffset = ScreenGui.AbsoluteSize.X + 40
        local Y = ScreenGui.AbsoluteSize.Y

        ScreenGui.Binoculars.ImageLabel.Size = UDim2.new(0, xOffset, 0, xOffset * 0.6)
        ScreenGui.Binoculars.ImageLabel.Position = UDim2.new(0.5, -xOffset * 0.5, 0.5, -xOffset * 0.6 * 0.5)
        ScreenGui.Binoculars.BarTop.Position = UDim2.new(0, 0, 0, -100)
        ScreenGui.Binoculars.BarTop.Size = UDim2.new(1, 0, 0, (Y - xOffset * 0.6) * 0.5 + 20 + 100)
        ScreenGui.Binoculars.BarBottom.Size = UDim2.new(1, 0, 0, (Y - xOffset * 0.6) * 0.5 + 20)
        ScreenGui.Binoculars.BarBottom.Position = UDim2.new(0, 0, 1, -((Y - xOffset * 0.6) * 0.5 + 20))
        ScreenGui.Binoculars.Visible = true
        ItemCamera.Zoom(15)

        local activeCameraController = Cameras.activeCameraController

        if activeCameraController then
            self.prevSubjectDistance = activeCameraController.currentSubjectDistance
            activeCameraController:SetCameraToSubjectDistance(0.5)
        end

        ItemCamera.setSensitivity(0.3)
        self.rollbackTransparency = PartUtils.setPropertyWithRollback(self.Model, "LocalTransparencyModifier", 1)
    end

    self.SpringItemOffset:SetTarget(self.Config.Motion.Eyes.Springs.ItemOffset)
    self.SpringItemRotation:SetTarget(self.Config.Motion.Eyes.Springs.ItemRotation)
    self.SpringNeckRotation:SetTarget(self.Config.Motion.Eyes.Springs.NeckRotation)
    self.SpringWaistRotation:SetTarget(self.Config.Motion.Eyes.Springs.WaistRotation)
end

function Binoculars.Hide(self)
    if self.Local then
        if ScreenGui.Binoculars.Visible then
            ScreenGui.Binoculars.Visible = false
            ItemCamera.Zoom(70)

            if self.prevSubjectDistance then
                local activeCameraController = Cameras.activeCameraController

                if activeCameraController then
                    activeCameraController:SetCameraToSubjectDistance(self.prevSubjectDistance)
                end

                self.prevSubjectDistance = nil
            end

            ItemCamera.setSensitivity(1)
        end

        if self.rollbackTransparency then
            self.rollbackTransparency()
            self.rollbackTransparency = nil
        end
    end

    self.SpringItemOffset:SetTarget(self.Config.Motion.Hip.Springs.ItemOffset)
    self.SpringItemRotation:SetTarget(self.Config.Motion.Hip.Springs.ItemRotation)
    self.SpringNeckRotation:SetTarget(self.Config.Motion.Hip.Springs.NeckRotation)
    self.SpringWaistRotation:SetTarget(self.Config.Motion.Hip.Springs.WaistRotation)
end

function Binoculars.InputBegan(self, input, p8)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonR2 then
        self:Look()

        if self.Local then
            self:BroadcastInputBegan(input)
        end
    end

    Basic.InputBegan(self, input, p8)
end

function Binoculars.InputEnded(self, input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonR2 then
        self:Hide()

        if self.Local then
            self:BroadcastInputBegan(input)
        end
    end
end

return Binoculars
