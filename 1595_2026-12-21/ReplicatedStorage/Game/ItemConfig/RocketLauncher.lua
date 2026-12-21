local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local Settings = require(ReplicatedStorage.Resource.Settings)
local RocketLauncher = {}

RocketLauncher.Motion = {
    LeftElbowAngle = 0,
    RightElbowAngle = 0,
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(0.8, 1.4, -0.8),
            ItemRotation = Vector3.new(0, 0.7853982, 0),
            NeckRotation = Vector3.new()
        }
    },
    Scope = {
        Springs = {
            ItemOffset = Vector3.new(0.8, 1.4, -0.8),
            ItemRotation = Vector3.new(0, 0.7853982, 0),
            NeckRotation = Vector3.new(0, 0, 0)
        }
    },
    LeftWristRotation = CFrame.new(),
    RightWristRotation = CFrame.new()
}
RocketLauncher.Sound = {
    weapon_cannon_shot_04 = 2205008075,
    gun_pistol_dry_fire_01 = 2140551506
}
RocketLauncher.MagSize = 10
RocketLauncher.AmmoCurrent = 0
RocketLauncher.FireAuto = false
RocketLauncher.FireFreq = if RunUtils.isStudio() then 3 else 0.4
RocketLauncher.ReloadTime = 1.5
RocketLauncher.RocketSpeed = 200
RocketLauncher.Damage = 70
RocketLauncher.Radius = 20
RocketLauncher.Price = 40000
RocketLauncher.ImageId = Settings.Images.RocketLauncher
RocketLauncher.CustomShootRemote = true
RocketLauncher.CustomDamageRemote = true
RocketLauncher.EquipTime = 1
RocketLauncher.EquipTimeForced = true

return RocketLauncher
