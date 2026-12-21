local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local Revolver = {}

Revolver.Motion = {
    LeftElbowAngle = 0,
    RightElbowAngle = 0,
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(0.23, 1.4, -2),
            ItemRotation = Vector3.new(0, 0.4, 0),
            NeckRotation = Vector3.new()
        }
    },
    Scope = {
        Springs = {
            ItemOffset = Vector3.new(0.2, 1.6, -1.7),
            ItemRotation = Vector3.new(0.2, 0.5, 0),
            NeckRotation = Vector3.new(0.1, 0, -0.3)
        }
    },
    LeftWristRotation = CFrame.Angles(0, 1.8849555921538759, 0),
    RightWristRotation = CFrame.new()
}
Revolver.Sound = {
    shoot = 16663714645,
    reload_open = 4761340292,
    reload_close = 4761342002,
    bullet_insert = 4761342304,
    bullet_case = 4761342492,
    cylinder_spin = 4761343424
}
Revolver.MagSize = 6
Revolver.CamShakeMagnitude = 150
Revolver.BulletSpeed = 800
Revolver.FireAutoMobile = true
Revolver.FireAuto = false
Revolver.FireFreq = 2.5
Revolver.GravityMultiplier = 2
Revolver.ReloadTime = 0.7
Revolver.Damage = 25
Revolver.Price = 10000
Revolver.ImageId = Settings.Images.Revolver
Revolver.EquipTime = 0.4

return Revolver
