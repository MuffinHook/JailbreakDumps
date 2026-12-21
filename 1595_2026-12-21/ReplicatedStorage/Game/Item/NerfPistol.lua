local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
local Gun = require(script.Parent.Gun)
local NerfPistol = {}

NerfPistol.__ClassName = "NerfPistol"
NerfPistol.__index = NerfPistol
setmetatable(NerfPistol, Gun)

function NerfPistol.new(p1, p2, p3)
    local self = Gun.new(p1, p2, p3)

    setmetatable(self, NerfPistol)
    self.ApplySkin = false
    self:Setup(p3)

    return self
end

function NerfPistol.SetupBulletEmitter(self)
    Gun.SetupBulletEmitter(self)
    self.BulletEmitter.Color = Color3.fromRGB(253, 111, 24)
end

function NerfPistol.ShootSound(self, p6)
    if not p6 then
        Audio.ObjectLocal(self.Tip, self.Config.Sound.gun_pistol_shot_04, {
            Pitch = 1
        })
        delay(0.1, function()
            Audio.ObjectLocal(self.Tip, self.Config.Sound.gun_pistol_slide_fast_01, {
                Volume = 0.3,
                Pitch = 1 + math.random() * 0.1 - 0.05
            })
        end)
    end
end

function NerfPistol.ReloadDropAmmoSound(self)
    Audio.ObjectLocal(self.Tip, self.Config.Sound.gun_pistol_remove_mag_01)
end

function NerfPistol.ReloadRefillAmmoSound(self)
    Audio.ObjectLocal(self.Tip, self.Config.Sound.gun_pistol_insert_mag_01, {
        RollOffMaxDistance = 129
    })
    wait(0.4)
    Audio.ObjectLocal(self.Tip, self.Config.Sound.gun_pistol_slide_fast_01, {
        RollOffMaxDistance = 129
    })
    wait(0.1)
end

return NerfPistol
