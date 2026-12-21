local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
local Gun = require(script.Parent.Gun)
local AK47 = {}

AK47.__ClassName = "AK47"
AK47.__index = AK47
setmetatable(AK47, Gun)

function AK47.new(p1, p2, p3)
    local self = Gun.new(p1, p2, p3)

    setmetatable(self, AK47)
    self:Setup(p3)

    return self
end

function AK47.ShootSound(self, p5)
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

function AK47.ReloadDropAmmoSound(self)
    Audio.ObjectLocal(self.Tip, self.Config.Sound.gun_semi_auto_rifle_magazine_unload_01, {
        RollOffMaxDistance = 129
    })
end

function AK47.ReloadRefillAmmoSound(self)
    Audio.ObjectLocal(self.Tip, self.Config.Sound.gun_semi_auto_rifle_magazine_load_01, {
        RollOffMaxDistance = 129
    })
end

return AK47
