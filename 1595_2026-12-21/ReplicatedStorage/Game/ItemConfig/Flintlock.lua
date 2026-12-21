local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Game.ItemSystem.GunSystemConsts)
local Settings = require(ReplicatedStorage.Resource.Settings)
local Flintlock = {}

Flintlock.Motion = {
    RightElbowAngle = 0,
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(1, 1.4, -2),
            ItemRotation = Vector3.new(0, -0.1, 0),
            NeckRotation = Vector3.new()
        }
    },
    Scope = {
        Springs = {
            ItemOffset = Vector3.new(1, 1.4, -2.7),
            ItemRotation = Vector3.new(0.2, -0.4, 0),
            NeckRotation = Vector3.new()
        }
    },
    RightWristRotation = CFrame.new()
}
Flintlock.Sound = {
    flintlock_shoot = 16652899011,
    flintlock_reload_open = 4801841525,
    flintlock_reload_close = 4801841881,
    flintlock_hammer = 4801842101
}
Flintlock.MagSize = 1
Flintlock.CamShakeMagnitude = 150
Flintlock.BulletSpeed = 900
Flintlock.FireAutoMobile = true
Flintlock.FireAuto = false
Flintlock.FireFreq = 4
Flintlock.ReloadTime = 4

function Flintlock.DamageFun(p1)
    if p1 <= 20 then
        return 40
    end

    if p1 >= 100 then
        return 20
    end

    return 40 + -20 * ((p1 - 20) / 80)
end

Flintlock.Price = 10000
Flintlock.ImageId = Settings.Images.Flintlock
Flintlock.EquipTime = 0.5

return Flintlock
