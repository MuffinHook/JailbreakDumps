local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
local Gun = require(script.Parent.Gun)
local Uzi = {}

Uzi.__ClassName = "Uzi"
Uzi.__index = Uzi
setmetatable(Uzi, Gun)

function Uzi.new(p1, p2, p3)
    local self = Gun.new(p1, p2, p3)

    setmetatable(self, Uzi)
    self:Setup(p3)

    return self
end

function Uzi.ShootSound(self, p5)
    if p5 then
        Audio.ObjectLocal(self.Tip, self.Config.Sound.dry_fire01, {
            Volume = 0.4,
            Pitch = 1 + math.random() * 0.1 - 0.05
        })
    else
        Audio.ObjectLocal(self.Tip, self.Config.Sound.shot_01, {
            Pitch = 1 + math.random() * 0.1 - 0.05
        })
    end
end

function Uzi.ReloadDropAmmoSound(self)
    Audio.ObjectLocal(self.Tip, self.Config.Sound.gun_semi_auto_rifle_magazine_unload_01, {
        RollOffMaxDistance = 129
    })
end

function Uzi.ReloadRefillAmmoSound(self)
    Audio.ObjectLocal(self.Tip, self.Config.Sound.gun_semi_auto_rifle_magazine_load_01, {
        RollOffMaxDistance = 129
    })
end

return Uzi
