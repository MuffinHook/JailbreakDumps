local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Game.ItemSystem.GunSystemConsts)
local Settings = require(ReplicatedStorage.Resource.Settings)
local Sniper = {}

Sniper.Motion = {
    LeftElbowAngle = 0,
    RightElbowAngle = 0,
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(0.6, 1.5, -1.8),
            ItemRotation = Vector3.new(-0.15, 0.9, 0),
            NeckRotation = Vector3.new()
        }
    },
    Scope = {
        FOV = 10,
        Springs = {
            ItemOffset = Vector3.new(0.4, 1.7, -1.7),
            ItemRotation = Vector3.new(0.15, 1, 0),
            NeckRotation = Vector3.new(0, 0, -0.4)
        }
    },
    LeftWristRotation = CFrame.Angles(0, 1.8849555921538759, 0),
    RightWristRotation = CFrame.new()
}
Sniper.Sound = {
    shoot = 16652898664,
    scope = 4761314135,
    cock = 4761314769,
    mag_in = 4761315290,
    mag_out = 4761315536
}
Sniper.MagSize = 1
Sniper.CamShakeMagnitude = 80
Sniper.BulletSpeed = 5000
Sniper.FireAuto = false
Sniper.FireFreq = 1
Sniper.ReloadTime = 1.3
Sniper.LocalReloadOffset = 0.7
Sniper.MobileMouseHeightScalar = 0.5
Sniper.MaxDamageDist = 3072
Sniper.EquipTime = 0.5

function Sniper.DamageFun(p1)
    local v1 = math.clamp(p1 / 500, 0, 1)

    return (1 - v1) * 22 + v1 * 80
end

Sniper.Price = 50000
Sniper.ImageId = Settings.Images.Sniper

return Sniper
