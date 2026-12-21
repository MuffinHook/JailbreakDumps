local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
local Gun = require(script.Parent.Gun)
local Rifle = {}

Rifle.__ClassName = "Rifle"
Rifle.__index = Rifle
setmetatable(Rifle, Gun)

function Rifle.new(p1, p2, p3)
    local self = Gun.new(p1, p2, p3)

    setmetatable(self, Rifle)
    self:Setup(p3)

    return self
end

function Rifle.ShootSound(self, p5)
    if p5 then
        Audio.ObjectLocal(self.Tip, self.Config.Sound.gun_semi_auto_rifle_dry_fire_01, {
            Volume = 0.4,
            Pitch = 1 + math.random() * 0.1 - 0.05
        })
    else
        Audio.ObjectLocal(self.Tip, self.Config.Sound.gun_semi_auto_rifle_shot_01, {
            Pitch = 1 + math.random() * 0.1 - 0.05
        })
    end
end

function Rifle.ReloadDropAmmoSound(self)
    Audio.ObjectLocal(self.Tip, self.Config.Sound.gun_semi_auto_rifle_magazine_unload_01, {
        RollOffMaxDistance = 129
    })
end

function Rifle.ReloadRefillAmmoSound(self)
    Audio.ObjectLocal(self.Tip, self.Config.Sound.gun_semi_auto_rifle_magazine_load_01, {
        RollOffMaxDistance = 129
    })
end

return Rifle
