local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
local CharacterUtil = require(ReplicatedStorage.Game.CharacterUtil)
local Melee = require(script.Parent.Melee)
local t1 = {}

t1.Motion = {
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(0, 0.5, 0),
            ItemRotation = Vector3.new(0.18849556, 0, -0.15707964),
            WaistRotation = Vector3.new(-0.15707964, 0, 0),
            NeckRotation = Vector3.new()
        }
    }
}
t1.Sound = {
    sword_swoosh = 3772601178,
    sword_lunge = 3772602113
}
t1.ReloadTime = 0.5

local Event
local Sword = {}

Sword.__ClassName = "Sword"
Sword.__index = Sword
setmetatable(Sword, Melee)

function Sword.Init(self)
    Event = self.Event
end

function Sword.new(p2, p3, p4)
    local self = Melee.new(p2, p3, t1, p4)

    setmetatable(self, Sword)
    self.TrailLengthTime = 0

    return self
end

function Sword.SwingLunge(self)
    Audio.ObjectLocal(self.Center, self.Config.Sound.sword_lunge, {
        TimePosition = 0.1,
        Volume = 0.3
    })
    self.SpringItemOffset:SetTarget(Vector3.new(0, 2, 0.5))
    self.SpringItemRotation:SetTarget(Vector3.new(-1.4137167, 0, 0))
    delay(0.25, function()
        self.SpringWaistRotation:Accelerate(Vector3.new(-6.2831855, 9.424778, 0))
        self.SpringItemOffset:Accelerate(Vector3.new(0, 0, -30))

        if self.Local then
            CharacterUtil.WalkSpeedSpring:Accelerate(35)
            -- decoded: "ophdgibj"
            Event:FireServer("o" .. "" .. ("hwgdhpma9"):sub(3, 6):reverse() .. "" .. "ibj", 2)
        end
    end)
    delay(0.45, function()
        self.SpringItemOffset:SetTarget(self.Config.Motion.Hip.Springs.ItemOffset)
        self.SpringItemRotation:SetTarget(self.Config.Motion.Hip.Springs.ItemRotation)
    end)
    self.TrailLengthTime = 0.45
end

function Sword.SwingSwoosh(self)
    Audio.ObjectLocal(self.Center, self.Config.Sound.sword_swoosh, {
        Volume = 0.75
    })
    self.SpringItemOffset:Accelerate(Vector3.new(10, 30, 5))
    self.SpringItemRotation:Accelerate(Vector3.new(-31.415928, 23.561945, 0))
    self.SpringWaistRotation:Accelerate(Vector3.new(-3.1415927, 15.707964, 0))
    self.SpringNeckRotation:Accelerate(Vector3.new(1.2566371, -3.1415927, 0))
    self.TrailLengthTime = 0.1

    if self.Local then
        -- decoded: "ophdgibj"
        Event:FireServer(
            "o" .. "" .. ("sgdhpax"):sub(2, 5):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("m0u1big48"):sub(5, 6):reverse():reverse():reverse():reverse():reverse() .. "" .. "j",
            1
        )
    end
end

function Sword.Stepped(self)
    local ServerTimeNow = workspace:GetServerTimeNow()
    local lastUse = self:_getLastUse()

    self.Model.Trail.Trail.Enabled = ServerTimeNow - lastUse < self.TrailLengthTime
    Melee.Stepped(self)
end

return Sword
