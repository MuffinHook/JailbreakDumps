local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local Uzi = {}

Uzi.Motion = {
    LeftElbowAngle = 0,
    RightElbowAngle = 0,
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(0.6, 1, -1.6),
            ItemRotation = Vector3.new(-0.15, 0.6, 0),
            NeckRotation = Vector3.new()
        }
    },
    Scope = {
        Springs = {
            ItemOffset = Vector3.new(0.4, 1.3, -1.9),
            ItemRotation = Vector3.new(0.15, 0.7, 0),
            NeckRotation = Vector3.new(0, 0, -0.4)
        }
    },
    LeftWristRotation = CFrame.Angles(0, 1.8849555921538759, 0),
    RightWristRotation = CFrame.new()
}
Uzi.Sound = {
    dry_fire01 = 2911957199,
    shot_01 = 16652902493,
    gun_semi_auto_rifle_magazine_load_01 = 2121005623,
    gun_semi_auto_rifle_magazine_unload_01 = 2121005857
}
Uzi.MagSize = 15
Uzi.CamShakeMagnitude = 15
Uzi.BulletSpeed = 1000
Uzi.FireAuto = true
Uzi.FireFreq = 13
Uzi.ReloadTime = 1.2
Uzi.Damage = 7
Uzi.Price = 25000
Uzi.ImageId = Settings.Images.Uzi

return Uzi
