local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
local Gun = require(script.Parent.Gun)
local NerfRevolver = {}

NerfRevolver.__ClassName = "NerfRevolver"
NerfRevolver.__index = NerfRevolver
setmetatable(NerfRevolver, Gun)

function NerfRevolver.new(p1, p2, p3)
    local self = Gun.new(p1, p2, p3)

    setmetatable(self, NerfRevolver)
    self.ApplySkin = false
    self:Setup(p3)

    return self
end

function NerfRevolver.SetupBulletEmitter(self)
    Gun.SetupBulletEmitter(self)
    self.BulletEmitter.Color = Color3.fromRGB(50, 255, 50)
end

function NerfRevolver.ShootSound(self, p6)
    if not p6 then
        Audio.ObjectLocal(self.Tip, self.Config.Sound.shoot, {
            Pitch = 1
        })
        delay(0.1, function()
            Audio.ObjectLocal(self.Tip, self.Config.Sound.bullet_case, {
                Volume = 0.4,
                Pitch = 1 + math.random() * 0.1 - 0.05
            })
        end)
    end
end

function NerfRevolver.ReloadDropAmmoVisual(_)
end

function NerfRevolver.ReloadRefillAmmoVisual(_)
end

function NerfRevolver.ReloadDropAmmoSound(self)
    Audio.ObjectLocal(self.Tip, self.Config.Sound.reload_open, {
        RollOffMaxDistance = 129
    })
end

function NerfRevolver.ReloadRefillAmmoSound(self)
    for _ = 1, 4 do
        Audio.ObjectLocal(self.Tip, self.Config.Sound.bullet_insert, {
            RollOffMaxDistance = 129
        })
        wait(0.2)
    end

    Audio.ObjectLocal(self.Tip, self.Config.Sound.reload_close, {
        RollOffMaxDistance = 129
    })
    wait(0.2)
    Audio.ObjectLocal(self.Tip, self.Config.Sound.cylinder_spin, {
        RollOffMaxDistance = 129
    })
end

return NerfRevolver
