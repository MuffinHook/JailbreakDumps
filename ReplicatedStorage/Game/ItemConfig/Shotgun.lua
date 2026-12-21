local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local Shotgun = {}

Shotgun.Motion = {
    LeftElbowAngle = 0.7853981633974483,
    RightElbowAngle = 0,
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(0.6, 1, -1.2),
            ItemRotation = Vector3.new(-0.15, 0.9, 0),
            NeckRotation = Vector3.new(0, 0, 0),
            PumpOffset = Vector3.new(0, 0, 0),
            PumpDamp = 0.9,
            PumpFreq = 20
        }
    },
    Scope = {
        Springs = {
            ItemOffset = Vector3.new(0.4, 1.3, -1.6),
            ItemRotation = Vector3.new(0.15, 1, 0),
            NeckRotation = Vector3.new(0, 0, -0.55)
        }
    },
    LeftWristRotation = CFrame.Angles(0, 2.199114857512855, 0),
    RightWristRotation = CFrame.new()
}
Shotgun.Sound = {
    gun_shotgun_cock_01 = 2123411077,
    gun_shotgun_shot_01 = 2123415004,
    gun_shotgun_dry_fire_01 = 2123411460
}
Shotgun.MagSize = 5
Shotgun.CamShakeMagnitude = 80
Shotgun.BulletSpeed = 950
Shotgun.FireAuto = false
Shotgun.FireAutoMobile = true
Shotgun.FireFreq = 1.6666666666666667
Shotgun.IgnoreVerifyFireFreq = true
Shotgun.BulletsPerShot = 20
Shotgun.BulletSpread = 0.15
Shotgun.LeftArmRelative = "Pump"
Shotgun.ReloadTime = 1.7200000000000002
Shotgun.LocalReloadOffset = 1.6
Shotgun.Damage = 3
Shotgun.Price = 0
Shotgun.ImageId = Settings.Images.Shotgun
Shotgun.EquipTime = 0.35

return Shotgun
