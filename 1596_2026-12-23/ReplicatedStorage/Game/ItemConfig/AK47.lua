local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local AK47 = {}

AK47.Motion = {
    LeftElbowAngle = 0,
    RightElbowAngle = 0,
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(0.6, 0.9, -1.3),
            ItemRotation = Vector3.new(-0.15, 0.6, 0),
            NeckRotation = Vector3.new()
        }
    },
    Scope = {
        Springs = {
            ItemOffset = Vector3.new(0.4, 1.1, -1.6),
            ItemRotation = Vector3.new(0.15, 0.7, 0),
            NeckRotation = Vector3.new(0, 0, -0.4)
        }
    },
    LeftWristRotation = CFrame.Angles(0, 1.8849555921538759, 0),
    RightWristRotation = CFrame.new()
}
AK47.Sound = {
    gun_semi_auto_rifle_dry_fire_01 = 2121005402,
    gun_semi_auto_rifle_shot_01 = 16652900272,
    gun_semi_auto_rifle_magazine_load_01 = 2121005623,
    gun_semi_auto_rifle_magazine_unload_01 = 2121005857
}
AK47.MagSize = 30
AK47.CamShakeMagnitude = 10
AK47.BulletSpeed = 1050
AK47.FireAuto = true
AK47.FireFreq = 12
AK47.ReloadTime = 1.5
AK47.Damage = 6
AK47.Price = 15000
AK47.ImageId = Settings.Images.AK47

return AK47
