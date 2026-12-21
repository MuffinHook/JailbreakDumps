local Taser = {}

Taser.Motion = {
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(1, 0.8, -1.5),
            ItemRotation = Vector3.new(),
            NeckRotation = Vector3.new(),
            WaistRotation = Vector3.new()
        }
    },
    RightWristRotation = CFrame.new(),
    LeftWristRotation = CFrame.new()
}
Taser.Sound = {
    taser_buzz = 754972373
}
Taser.ReloadTime = 4
Taser.ReloadTimeHit = 10
Taser.Range = 85

return Taser
