local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local NerfRevolver = {}

NerfRevolver.Motion = {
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
NerfRevolver.Sound = {
    shoot = 6924804083,
    reload_open = 4761340292,
    reload_close = 6924804347,
    bullet_insert = 4761342304,
    bullet_case = 4761342492,
    cylinder_spin = 4761343424
}
NerfRevolver.MagSize = 6
NerfRevolver.CamShakeMagnitude = 150
NerfRevolver.BulletSpeed = 800
NerfRevolver.FireAutoMobile = true
NerfRevolver.FireAuto = false
NerfRevolver.FireFreq = 2.5
NerfRevolver.GravityMultiplier = 2
NerfRevolver.ReloadTime = 0.7
NerfRevolver.Damage = 25
NerfRevolver.Price = 1000
NerfRevolver.SortOrderPage = -1
NerfRevolver.ImageId = Settings.Images.NerfRevolver
NerfRevolver.ShopHidden = true
NerfRevolver.EquipTime = 0.4

return NerfRevolver
