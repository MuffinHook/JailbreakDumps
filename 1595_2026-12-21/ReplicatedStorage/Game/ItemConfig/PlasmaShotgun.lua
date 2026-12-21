local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local PlasmaShotgun = {}

PlasmaShotgun.Motion = {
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
PlasmaShotgun.Sound = {
    bullet_impact_bass = 2837091387
}
PlasmaShotgun.MagSize = 4
PlasmaShotgun.CamShakeMagnitude = 80
PlasmaShotgun.FireAuto = false
PlasmaShotgun.FireFreq = 1.6666666666666667
PlasmaShotgun.BulletsPerShot = 15
PlasmaShotgun.BulletSpread = 0.2
PlasmaShotgun.ReloadTime = 1.5
PlasmaShotgun.Range = 50
PlasmaShotgun.Damage = 4
PlasmaShotgun.Price = 50000
PlasmaShotgun.ImageId = Settings.Images.PlasmaShotgun
PlasmaShotgun.CustomDamageRemote = true
PlasmaShotgun.EquipTime = 0.35

return PlasmaShotgun
