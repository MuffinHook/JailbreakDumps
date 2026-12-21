local Handcuffs = {}

Handcuffs.Motion = {
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(),
            ItemRotation = Vector3.new(),
            NeckRotation = Vector3.new(),
            WaistRotation = Vector3.new()
        }
    },
    RightWristRotation = CFrame.new(),
    LeftWristRotation = CFrame.new()
}
Handcuffs.ArrestDistance = 10
Handcuffs.VerticalDistMult = 1.4
Handcuffs.ContentionDistMult = 0.5
Handcuffs.Duration = 0.5
Handcuffs.ContentionDuration = 1

return Handcuffs
