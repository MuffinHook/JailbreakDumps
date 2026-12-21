local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Gun = require(script.Parent.Gun)
local PlasmaGun = require(ReplicatedStorage.Game.Item.PlasmaGun)
local Audio = require(ReplicatedStorage.Std.Audio)
local PlasmaShotgun = {}

PlasmaShotgun.__ClassName = "PlasmaShotgun"
PlasmaShotgun.__index = PlasmaShotgun
setmetatable(PlasmaShotgun, PlasmaGun)

function PlasmaShotgun.Init(_)
end

function PlasmaShotgun.new(p2, p3, p4)
    local self = PlasmaGun.new(p2, p3, p4)

    setmetatable(self, PlasmaShotgun)
    self:Setup(p4)

    return self
end

function PlasmaShotgun.SetupModel(p5)
    Gun.SetupModel(p5)
end

function PlasmaShotgun.ShootSound(self, p7)
    if not p7 then
        Audio.ObjectLocal(self.Tip, 17183453324, {
            Volume = 0.35,
            TimePosition = 0.05
        })
    end
end

return PlasmaShotgun
