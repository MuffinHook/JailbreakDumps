local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local SmokeGrenade = {}

SmokeGrenade.Motion = {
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
SmokeGrenade.Sound = {
    explosion_large_02 = 2205008239,
    gun_pistol_dry_fire_01 = 2140551506
}
SmokeGrenade.MagSize = 3
SmokeGrenade.AmmoCurrent = 0
SmokeGrenade.FireAuto = false
SmokeGrenade.FireFreq = 10
SmokeGrenade.ReloadTime = 2
SmokeGrenade.Consumable = true
SmokeGrenade.Price = 0
SmokeGrenade.DoNotFillOnPurchase = true
SmokeGrenade.ImageId = Settings.Images.SmokeGrenade
SmokeGrenade.SortOrderPage = -1
SmokeGrenade.CustomShootRemote = true
SmokeGrenade.CustomReloadRemote = true
SmokeGrenade.CustomDamageRemote = true

return SmokeGrenade
