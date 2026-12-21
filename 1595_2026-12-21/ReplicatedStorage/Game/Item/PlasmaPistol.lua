local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Gun = require(script.Parent.Gun)
local PlasmaGun = require(ReplicatedStorage.Game.Item.PlasmaGun)
local PlasmaPistol = {}

PlasmaPistol.__ClassName = "PlasmaPistol"
PlasmaPistol.__index = PlasmaPistol
setmetatable(PlasmaPistol, PlasmaGun)

function PlasmaPistol.Init(_)
end

function PlasmaPistol.new(p2, p3, p4)
    local self = PlasmaGun.new(p2, p3, p4)

    setmetatable(self, PlasmaPistol)
    self:Setup(p4)

    return self
end

function PlasmaPistol.SetupModel(p5)
    Gun.SetupModel(p5)
end

return PlasmaPistol
