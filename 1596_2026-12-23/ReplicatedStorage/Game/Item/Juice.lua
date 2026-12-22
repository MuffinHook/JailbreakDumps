local Basic = require(script.Parent.Basic)
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ShockwaveScreenFx = require(ReplicatedStorage.Game.ShockwaveScreenFx)
local CharacterUtil = require(ReplicatedStorage.Game.CharacterUtil)
require(ReplicatedStorage.Module.R15IKv2)
local Audio = require(ReplicatedStorage.Std.Audio)
local t1 = {}

t1.Motion = {
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(0.5, 0.8, -1.5),
            ItemRotation = Vector3.new(),
            NeckRotation = Vector3.new(),
            WaistRotation = Vector3.new()
        }
    },
    Eat = {
        Springs = {
            ItemOffset = Vector3.new(0, 0.8, -1.5),
            ItemRotation = Vector3.new(0.9424778, 0, 0),
            NeckRotation = Vector3.new(),
            WaistRotation = Vector3.new()
        }
    },
    RightWristRotation = CFrame.new(),
    LeftWristRotation = CFrame.new()
}

local Event
local Juice = {}

Juice.__ClassName = "Juice"
Juice.__index = Juice
setmetatable(Juice, Basic)

function Juice.Init(self)
    Event = self.Event

    local em = self.em

    function em.ecucxj13()
        CharacterUtil.IsJuiced = true
        CharacterUtil.WalkSpeedSpring:Accelerate(20)

        local shockwaveScreenFx = ShockwaveScreenFx.new()

        shockwaveScreenFx._maid:GiveTask(RunService.Heartbeat:Connect(function()
            shockwaveScreenFx:Update()
        end))
        shockwaveScreenFx:SetActive(true)
        task.delay(3, function()
            shockwaveScreenFx:SetActive(false)
            CharacterUtil.IsJuiced = false
            task.wait(5)
            shockwaveScreenFx:Destroy()
        end)
    end
end

function Juice.new(p2, p3, p4)
    local self = Basic.new(p2, p3, t1, p4)

    setmetatable(self, Juice)
    self:DefaultDisableCamLock()

    return self
end

function Juice.UpdateArmIK(self)
    local IK = self.IK

    IK.RightArm = self.Model.Skeleton.RightArm.Position
    IK.RightAngle = self.Config.Motion.RightElbowAngle
end

function Juice.InputBegan(self, input, p7)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonR2 then
        self.SpringItemOffset:SetTarget(self.Config.Motion.Eat.Springs.ItemOffset)
        self.SpringItemRotation:SetTarget(self.Config.Motion.Eat.Springs.ItemRotation)
        Audio.ObjectLocal(self.Character.PrimaryPart, 7209853095, {
            Volume = 0.3
        })
        delay(0.3, function()
            self.SpringItemOffset:SetTarget(self.Config.Motion.Hip.Springs.ItemOffset)
            self.SpringItemRotation:SetTarget(self.Config.Motion.Hip.Springs.ItemRotation)

            if self.Local then
                local now = tick()
                local LastConsumed = self.LastConsumed or 0

                self.LastConsumed = now

                if now - LastConsumed < 5 then
                    return false
                end

                -- decoded: "ecucxj13"
                Event:FireServer("e" .. "" .. ("l0ucfc"):sub(3, 4):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("vxcoda"):sub(2, 3):reverse() .. "" .. "" .. ("gyfjst"):sub(4, 4):reverse():reverse():reverse() .. "" .. "" .. ("xz91ecox"):sub(4, 4):reverse():reverse():reverse():reverse():reverse() .. "" .. "3")
            end
        end)

        if self.Local then
            self:BroadcastInputBegan(input)
        end
    end

    Basic.InputBegan(self, input, p7)
end

function Juice.InputEnded(_)
end

return Juice
