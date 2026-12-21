local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
local Joint = require(ReplicatedStorage.Std.Joint)
local Spring = require(ReplicatedStorage.Std.Spring)
local GamepassUtils = require(ReplicatedStorage.Gamepass.GamepassUtils)
local GamepassSystem = require(ReplicatedStorage.Gamepass.GamepassSystem)
local Gun = require(script.Parent.Gun)
local Pistol = {}

Pistol.__ClassName = "Pistol"
Pistol.__index = Pistol
setmetatable(Pistol, Gun)

function Pistol.new(p1, p2, p3)
    local self = Gun.new(p1, p2, p3)

    setmetatable(self, Pistol)
    self._hasSWAT = false
    self:Setup(p3)

    return self
end

function Pistol.SetupModel(self)
    if self.Player
        and self.Player.DisplayName
        and GamepassSystem.doesPlayerOwnCached(self.Player, GamepassUtils.EnumGamepass.SWAT) then
        self._hasSWAT = true
        Gun.SetupModel(self, "PistolSWAT")
    else
        Gun.SetupModel(self)
    end

    local Model = self.Model
    local BoundingBox = self.BoundingBox
    local Slide = Model.Motion.Slide
    local motorSlide = Joint.Motor(Slide, BoundingBox)

    Slide.Anchored = false

    local spring = Spring.new(Vector3.new(), Vector3.new(), 0.9, 40)

    self.MotorSlide = motorSlide
    self.SpringSlide = spring
end

function Pistol.UpdateItemSprings(self)
    Gun.UpdateItemSprings(self)
    self.SlidePosition = self.SpringSlide:Update()
end

function Pistol.UpdateItemJoints(self)
    Gun.UpdateItemJoints(self)
    self.MotorSlide.C1 = CFrame.new(self.SlidePosition)
end

function Pistol.ShootSound(self, p8)
    if not p8 then
        if self._hasSWAT then
            Audio.ObjectLocal(self.Tip, self.Config.Sound.pistol_shot_silenced, {
                Pitch = 1
            })
        else
            Audio.ObjectLocal(self.Tip, self.Config.Sound.gun_pistol_shot_04, {
                Pitch = 1
            })
        end

        delay(0.1, function()
            Audio.ObjectLocal(self.Tip, self.Config.Sound.gun_pistol_slide_fast_01, {
                Volume = 0.3,
                Pitch = 1 + math.random() * 0.1 - 0.05
            })
        end)
        self.SpringSlide:Accelerate(Vector3.new(0, 0, 30))
    end
end

function Pistol.ReloadDropAmmoSound(self)
    Audio.ObjectLocal(self.Tip, self.Config.Sound.gun_pistol_remove_mag_01, {
        RollOffMaxDistance = 129
    })
end

function Pistol.ReloadRefillAmmoSound(self)
    Audio.ObjectLocal(self.Tip, self.Config.Sound.gun_pistol_insert_mag_01, {
        RollOffMaxDistance = 129
    })
    wait(0.4)
    Audio.ObjectLocal(self.Tip, self.Config.Sound.gun_pistol_slide_fast_01, {
        RollOffMaxDistance = 129
    })
    wait(0.1)
end

return Pistol
