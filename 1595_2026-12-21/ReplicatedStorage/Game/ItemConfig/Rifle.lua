local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GamepassUtils = require(ReplicatedStorage.Gamepass.GamepassUtils)
local Settings = require(ReplicatedStorage.Resource.Settings)
local Rifle = {}

Rifle.Motion = {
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
Rifle.Sound = {
    gun_semi_auto_rifle_dry_fire_01 = 2121005402,
    gun_semi_auto_rifle_shot_01 = 16652900701,
    gun_semi_auto_rifle_magazine_load_01 = 2121005623,
    gun_semi_auto_rifle_magazine_unload_01 = 2121005857
}
Rifle.MagSize = 30
Rifle.CamShakeMagnitude = 10
Rifle.BulletSpeed = 1500
Rifle.FireAuto = true
Rifle.FireFreq = 13
Rifle.ReloadTime = 1.5
Rifle.Damage = 5
Rifle.Price = 0
Rifle.ImageId = Settings.Images.Rifle
Rifle.RequireAnyGamepass = { GamepassUtils.EnumGamepass.SWAT, GamepassUtils.EnumGamepass.BOSS }

return Rifle
