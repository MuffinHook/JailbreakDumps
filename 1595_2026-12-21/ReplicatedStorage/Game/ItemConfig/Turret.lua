local Turret = {}

Turret.Motion = {
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(0.6, 1, -1.6),
            ItemRotation = Vector3.new(-0.15, 0.6, 0),
            NeckRotation = Vector3.new()
        }
    }
}
Turret.Sound = {}
Turret.ColorNormal = Color3.fromRGB(96, 117, 127)
Turret.ColorHeat = Color3.fromRGB(255, 20, 20)
Turret.MaxHeat = 3
Turret.Damage = 10
Turret.BulletSpeed = 600
Turret.FireFreq = 100
Turret.IgnoreVerifyFireFreq = true

return Turret
