local ReplicatedStorage = game:GetService("ReplicatedStorage")
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local HapticEffect = {}

function HapticEffect.basic(p1: number, duration: number)
    if not InputUtils.isGamepad() then
        return
    end

    assert(p1)
    assert(duration)

    local HapticEffect = Instance.new("HapticEffect")

    HapticEffect.Radius = 3
    HapticEffect.Looped = true
    HapticEffect.Type = Enum.HapticEffectType.Custom
    HapticEffect:SetWaveformKeys({ FloatCurveKey.new(0, p1) })
    HapticEffect.Parent = workspace
    HapticEffect:Play()

    if duration ~= (1/0) then
        task.delay(duration, HapticEffect.Destroy, HapticEffect)
    end

    return HapticEffect
end

return HapticEffect
