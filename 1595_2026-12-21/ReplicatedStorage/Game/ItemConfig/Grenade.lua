local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local Grenade = {}

Grenade.Motion = {
    LeftElbowAngle = 0,
    RightElbowAngle = 0,
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(1.3, -0.2, -1),
            ItemRotation = Vector3.new(0, 0, 0),
            NeckRotation = Vector3.new()
        }
    },
    Raise = {
        Springs = {
            ItemOffset = Vector3.new(1.3, 2.5, 0.6),
            ItemRotation = Vector3.new(-0.4, 0, 0),
            NeckRotation = Vector3.new(0.4, 0, 0)
        }
    },
    Launch = {
        Springs = {
            ItemOffset = Vector3.new(1.3, 2.4, -1),
            ItemRotation = Vector3.new(0, 0, 0),
            NeckRotation = Vector3.new()
        }
    },
    LeftWristRotation = CFrame.new(),
    RightWristRotation = CFrame.new()
}
Grenade.Sound = {
    explosion_large_02 = 2205008239,
    gun_pistol_dry_fire_01 = 2140551506
}
Grenade.MagSize = 10
Grenade.AmmoCurrent = 0
Grenade.FireAuto = false
Grenade.FireFreq = 10
Grenade.ReloadTime = 0.5
Grenade.FuseTime = 3
Grenade.Damage = 76
Grenade.Radius = 32
Grenade.ImageId = Settings.Images.Grenade
Grenade.ImageColor = Color3.new(0, 0, 0)
Grenade.Consumable = true
Grenade.Price = 0
Grenade.DoNotFillOnPurchase = true
Grenade.SortOrderPage = -0.5
Grenade.CustomDamageRemote = true

return Grenade
