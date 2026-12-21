local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local C4 = {}

C4.Motion = {
    LeftElbowAngle = 0,
    RightElbowAngle = 0,
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(1.3, 1.5, -1.5),
            ItemRotation = Vector3.new(0, 0, 0),
            NeckRotation = Vector3.new()
        }
    },
    Raise = {
        Springs = {
            ItemOffset = Vector3.new(1.3, 1.2, -1.5),
            ItemRotation = Vector3.new(-0.4, 0, 0),
            NeckRotation = Vector3.new(0.4, 0, 0)
        }
    },
    LeftWristRotation = CFrame.new(),
    RightWristRotation = CFrame.new()
}
C4.Sound = {
    explosion_large_02 = 2205008239,
    gun_pistol_dry_fire_01 = 2140551506
}
C4.MagSize = 10
C4.AmmoCurrent = 0
C4.FireAuto = false
C4.FireFreq = 10
C4.ReloadTime = 0.1
C4.Consumable = true
C4.Price = 0
C4.DoNotFillOnPurchase = true
C4.ImageId = Settings.Images.C4
C4.SortOrderPage = -2
C4.CustomShootRemote = true
C4.CustomDamageRemote = true
C4.EquipTime = 0

return C4
