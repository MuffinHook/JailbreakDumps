local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local PlasmaPistol = {}

PlasmaPistol.Motion = {
    LeftElbowAngle = 0,
    RightElbowAngle = 0,
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(0.4, 1.3, -2),
            ItemRotation = Vector3.new(0, 0.35, 0),
            NeckRotation = Vector3.new()
        }
    },
    Scope = {
        Springs = {
            ItemOffset = Vector3.new(0.3, 1.5, -1.75),
            ItemRotation = Vector3.new(0.2, 0.5, 0),
            NeckRotation = Vector3.new(0.1, 0, -0.1)
        }
    },
    LeftWristRotation = CFrame.Angles(0, 1.8849555921538759, 0),
    RightWristRotation = CFrame.new()
}
PlasmaPistol.Sound = {
    bullet_impact_bass = 2837091387
}
PlasmaPistol.MagSize = 20
PlasmaPistol.CamShakeMagnitude = 15
PlasmaPistol.FireAuto = true
PlasmaPistol.FireFreq = 13
PlasmaPistol.ReloadTime = 1
PlasmaPistol.Range = 200
PlasmaPistol.Damage = 6
PlasmaPistol.Price = 50000
PlasmaPistol.ImageId = Settings.Images.PlasmaPistol
PlasmaPistol.CustomDamageRemote = true

return PlasmaPistol
