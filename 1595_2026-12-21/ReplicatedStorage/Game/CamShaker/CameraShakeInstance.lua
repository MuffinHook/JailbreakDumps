local CameraShakeInstance = {}

CameraShakeInstance.__index = CameraShakeInstance

local new = Vector3.new
local noise = math.noise

CameraShakeInstance.CameraShakeState = {
    FadingIn = 0,
    FadingOut = 1,
    Sustained = 2,
    Inactive = 3
}

function CameraShakeInstance.new(magnitude, roughness, fadeInTime, fadeOutTime)
    if fadeInTime == nil then
        fadeInTime = 0
    end

    if fadeOutTime == nil then
        fadeOutTime = 0
    end

    assert(type(magnitude) == "number", "Magnitude must be a number")
    assert(type(roughness) == "number", "Roughness must be a number")
    assert(type(fadeInTime) == "number", "FadeInTime must be a number")
    assert(type(fadeOutTime) == "number", "FadeOutTime must be a number")

    return (setmetatable({
        DeleteOnInactive = true,
        roughMod = 1,
        magnMod = 1,
        _camShakeInstance = true,
        Magnitude = magnitude,
        Roughness = roughness,
        PositionInfluence = new(),
        RotationInfluence = new(),
        fadeOutDuration = fadeOutTime,
        fadeInDuration = fadeInTime,
        sustain = fadeInTime > 0,
        currentFadeTime = if fadeInTime > 0 then 0 else 1,
        tick = Random.new():NextNumber(-100, 100)
    }, CameraShakeInstance))
end

function CameraShakeInstance.UpdateShake(self, p2)
    local tick = self.tick
    local currentFadeTime = self.currentFadeTime
    local vector = new(noise(tick, 0) * 0.5, noise(0, tick) * 0.5, noise(tick, tick) * 0.5)

    if self.fadeInDuration > 0 and self.sustain then
        if currentFadeTime < 1 then
            currentFadeTime += p2 / self.fadeInDuration
        elseif self.fadeOutDuration > 0 then
            self.sustain = false
        end
    end

    if not self.sustain then
        currentFadeTime -= p2 / self.fadeOutDuration
    end

    if self.sustain then
        self.tick = tick + p2 * self.Roughness * self.roughMod
    else
        self.tick = tick + p2 * self.Roughness * self.roughMod * currentFadeTime
    end

    self.currentFadeTime = currentFadeTime

    return vector * self.Magnitude * self.magnMod * currentFadeTime
end

function CameraShakeInstance.StartFadeOut(self, fadeOutDuration)
    if fadeOutDuration == 0 then
        self.currentFadeTime = 0
    end

    self.fadeOutDuration = fadeOutDuration
    self.fadeInDuration = 0
    self.sustain = false
end

function CameraShakeInstance.StartFadeIn(self, p5)
    if p5 == 0 then
        self.currentFadeTime = 1
    end

    self.fadeInDuration = p5 or self.fadeInDuration
    self.fadeOutDuration = 0
    self.sustain = true
end

function CameraShakeInstance.GetScaleRoughness(self)
    return self.roughMod
end

function CameraShakeInstance.SetScaleRoughness(self, roughMod)
    self.roughMod = roughMod
end

function CameraShakeInstance.GetScaleMagnitude(self)
    return self.magnMod
end

function CameraShakeInstance.SetScaleMagnitude(self, magnMod)
    self.magnMod = magnMod
end

function CameraShakeInstance.GetNormalizedFadeTime(self)
    return self.currentFadeTime
end

function CameraShakeInstance.IsShaking(self)
    return self.currentFadeTime > 0 or self.sustain
end

function CameraShakeInstance.IsFadingOut(self)
    return not self.sustain and self.currentFadeTime > 0
end

function CameraShakeInstance.IsFadingIn(self)
    return self.currentFadeTime < 1 and self.sustain and self.fadeInDuration > 0
end

function CameraShakeInstance.GetState(self)
    if self:IsFadingIn() then
        return CameraShakeInstance.CameraShakeState.FadingIn
    end

    if self:IsFadingOut() then
        return CameraShakeInstance.CameraShakeState.FadingOut
    end

    if self:IsShaking() then
        return CameraShakeInstance.CameraShakeState.Sustained
    end

    return CameraShakeInstance.CameraShakeState.Inactive
end

return CameraShakeInstance
