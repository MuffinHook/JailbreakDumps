local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.ActionButton.ActionButtonService)
local Basic = require(script.Parent.Basic)
local t1 = {}

t1.Motion = {
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(0, 0.8, -1.7),
            ItemRotation = Vector3.new(),
            NeckRotation = Vector3.new(),
            WaistRotation = Vector3.new()
        }
    },
    RightWristRotation = CFrame.new(),
    LeftWristRotation = CFrame.new()
}
t1.FunSounds = {
    {
        Name = "Siren",
        IconId = "rbxassetid://4939739355",
        SoundId = 690529934
    },
    {
        Name = "Drop Weapons",
        SoundId = 8990461116
    },
    {
        Name = "Countdown",
        SoundId = 8990459885
    },
    {
        Name = "ChampionTrumpets",
        SoundId = 12413440203
    }
}

local function wireup(sourceInstance, targetInstance)
    local Wire = Instance.new("Wire")

    Wire.SourceInstance = sourceInstance
    Wire.TargetInstance = targetInstance
    Wire.Parent = targetInstance

    return Wire
end

local function split(p1, p2)
    local TargetInstance = p1.TargetInstance

    p1.TargetInstance = p2

    local Wire = Instance.new("Wire")

    Wire.SourceInstance = p2
    Wire.TargetInstance = TargetInstance
    Wire.Parent = TargetInstance
end

local Megaphone = {}

Megaphone.__ClassName = "Megaphone"
Megaphone.__index = Megaphone
setmetatable(Megaphone, Basic)

function Megaphone.new(instance, p3, p4)
    local self = Basic.new(instance, p3, t1, p4)

    setmetatable(self, Megaphone)

    local AudioEmitter = Instance.new("AudioEmitter")
    local AudioPlayer = Instance.new("AudioPlayer")
    local Wire = Instance.new("Wire")
    local Wire2 = Instance.new("Wire")

    AudioPlayer.Volume = 0.5
    AudioPlayer.Parent = AudioEmitter
    Wire.Parent = AudioEmitter
    Wire.SourceInstance = AudioPlayer
    Wire.TargetInstance = AudioEmitter
    Wire2.Parent = AudioEmitter
    Wire2.TargetInstance = AudioEmitter

    if instance:FindFirstChild("AudioDeviceInput") then
        Wire2.SourceInstance = instance.AudioDeviceInput
    end

    local AudioDistortion = Instance.new("AudioDistortion", Wire)

    AudioDistortion.Level = 0.4

    local TargetInstance = Wire.TargetInstance

    Wire.TargetInstance = AudioDistortion

    local Wire3 = Instance.new("Wire")

    Wire3.SourceInstance = AudioDistortion
    Wire3.TargetInstance = TargetInstance
    Wire3.Parent = TargetInstance

    local AudioDistortion2 = Instance.new("AudioDistortion", Wire2)

    AudioDistortion2.Level = 0.5

    local TargetInstance2 = Wire2.TargetInstance

    Wire2.TargetInstance = AudioDistortion2

    local Wire4 = Instance.new("Wire")

    Wire4.SourceInstance = AudioDistortion2
    Wire4.TargetInstance = TargetInstance2
    Wire4.Parent = TargetInstance2

    local AudioFader = Instance.new("AudioFader", Wire2)

    AudioFader.Volume = 2

    local TargetInstance3 = Wire2.TargetInstance

    Wire2.TargetInstance = AudioFader

    local Wire5 = Instance.new("Wire")

    Wire5.SourceInstance = AudioFader
    Wire5.TargetInstance = TargetInstance3
    Wire5.Parent = TargetInstance3
    AudioEmitter.Parent = self.Model.Model.Body.EmmitAttachment
    self.Model.Model.TeamColor.BrickColor = instance.TeamColor
    self.AudioPlayer = AudioPlayer
    self.Maid:GiveTask(AudioEmitter)

    if self.Local then
        Wire2.TargetInstance = nil
    end

    self:DefaultDisableCamLock()

    return self
end

function Megaphone.GetLeftArmPosition(_)
    return nil
end

function Megaphone.InputBegan(self, input, p7)
    local v1 = input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonR2

    if self.AudioPlayer and v1 then
        local asset = "rbxassetid://" .. t1.FunSounds[2].SoundId

        if self.AudioPlayer.Asset ~= asset then
            self.AudioPlayer.Asset = asset
            self.AudioPlayer.TimePosition = 0
        end

        self.AudioPlayer:Play()
    end

    if self.Local and v1 then
        self:BroadcastInputBegan(input)
    end

    Basic.InputBegan(self, input, p7)
end

function Megaphone.InputEnded(_)
end

return Megaphone
