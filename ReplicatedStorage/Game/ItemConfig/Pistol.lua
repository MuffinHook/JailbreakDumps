local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local Pistol = {}

Pistol.Motion = {
    LeftElbowAngle = 0,
    RightElbowAngle = 0,
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(0.2, 1.3, -1.4),
            ItemRotation = Vector3.new(0, 0.35, 0),
            NeckRotation = Vector3.new()
        }
    },
    Scope = {
        Springs = {
            ItemOffset = Vector3.new(0.1, 1.5, -1.5),
            ItemRotation = Vector3.new(0.2, 0.5, 0),
            NeckRotation = Vector3.new(0.1, 0, -0.1)
        }
    },
    LeftWristRotation = CFrame.Angles(0, 1.8849555921538759, 0),
    RightWristRotation = CFrame.new()
}
Pistol.Sound = {
    gun_pistol_shot_04 = 2140554034,
    pistol_shot_silenced = 16663716300,
    gun_pistol_dry_fire_01 = 2140551506,
    gun_pistol_slide_fast_01 = 2140552275,
    gun_pistol_cock_01 = 2140550180,
    gun_pistol_insert_mag_01 = 2140552733,
    gun_pistol_remove_mag_01 = 2140552990
}
Pistol.MagSize = 8
Pistol.CamShakeMagnitude = 10
Pistol.BulletSpeed = 1000
Pistol.FireAutoMobile = true
Pistol.FireAuto = false
Pistol.FireFreq = 5
Pistol.ReloadTime = 1
Pistol.Damage = 15
Pistol.Price = 0
Pistol.ImageId = Settings.Images.Pistol

return Pistol
