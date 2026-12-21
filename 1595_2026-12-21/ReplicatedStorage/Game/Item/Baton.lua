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
    sword_lunge = 3772601178
}
t1.ReloadTime = 0.5

local Event
local Baton = {}

Baton.__ClassName = "Baton"
Baton.__index = Baton
setmetatable(Baton, Melee)

function Baton.Init(self)
    Event = self.Event
end

function Baton.new(p2, p3, p4)
    local self = Melee.new(p2, p3, t1, p4)

    setmetatable(self, Baton)

    return self
end

function Baton.SwingLunge(self)
    self.SpringWaistRotation:Accelerate(Vector3.new(4, -7, 0))
    self.SpringNeckRotation:Accelerate(Vector3.new(-2, 4, 0))
    delay(0.05, function()
        self.SpringItemOffset:Accelerate(Vector3.new(0, 2, 5))
        self.SpringItemRotation:Accelerate(Vector3.new(-30, 0, 0))
        self.SpringWaistRotation:Accelerate(Vector3.new(-3, 7, 0))
        self.SpringNeckRotation:Accelerate(Vector3.new(2, -4, 0))
        Audio.ObjectLocal(self.Center, self.Config.Sound.sword_lunge, {
            TimePosition = 0.1,
            Volume = 0.3
        })

        if self.Local then
            CharacterUtil.WalkSpeedSpring:Accelerate(35)
            -- decoded: "ophdgibj"
            Event:FireServer(
                "o" .. ("lpak9"):sub(2, 2):reverse() .. "" .. "" .. ("jhy"):sub(2, 2):reverse() .. "" .. "" .. ("rigdw2"):sub(2, 4):reverse():reverse():reverse():reverse():reverse() .. "" .. "bj",
                2
            )
        end
    end)
end

function Baton.SwingSwoosh(self)
    Audio.ObjectLocal(self.Center, self.Config.Sound.sword_swoosh, {
        Volume = 0.75
    })
    self.SpringItemOffset:Accelerate(Vector3.new(10, 30, 5))
    self.SpringItemRotation:Accelerate(Vector3.new(-31.415928, 23.561945, 0))
    self.SpringWaistRotation:Accelerate(Vector3.new(-3.1415927, 15.707964, 0))
    self.SpringNeckRotation:Accelerate(Vector3.new(1.2566371, -3.1415927, 0))

    if self.Local then
        Event:FireServer("ophdgibj", 1)
    end
end

return Baton
