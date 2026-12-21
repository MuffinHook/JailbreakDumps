local CamShaker = {}

CamShaker.__index = CamShaker

local profilebegin = debug.profilebegin
local profileend = debug.profileend
local new = CFrame.new
local Angles = CFrame.Angles
local rad = math.rad
local vector = Vector3.new()
local CameraShakeInstance = require(script.Parent.CameraShakeInstance)
local CameraShakeState = CameraShakeInstance.CameraShakeState

CamShaker.CameraShakeInstance = CameraShakeInstance
CamShaker.Presets = require(script.Parent.CameraShakePresets)

function CamShaker.new(renderPriority, callback)
    assert(type(renderPriority) == "number", "RenderPriority must be a number (e.g.: Enum.RenderPriority.Camera.Value)")
    assert(type(callback) == "function", "Callback must be a function")

    return (setmetatable({
        _running = false,
        _renderName = "CameraShaker",
        _renderPriority = renderPriority,
        _posAddShake = vector,
        _rotAddShake = vector,
        _camShakeInstances = {},
        _removeInstances = {},
        _callback = callback
    }, CamShaker))
end

function CamShaker.Start(self)
    if self._running then
        return
    end

    self._running = true

    local _callback = self._callback

    game:GetService("RunService"):BindToRenderStep(self._renderName, self._renderPriority, function(dt)
        profilebegin("CameraShakerUpdate")

        local v1 = self:Update(dt)

        profileend()
        _callback(v1)
    end)
end

function CamShaker.Stop(self)
    if not self._running then
        return
    end

    game:GetService("RunService"):UnbindFromRenderStep(self._renderName)
    self._running = false
end

function CamShaker.StopSustained(self, p5)
    for _, camShakeInstance in pairs(self._camShakeInstances) do
        if camShakeInstance.fadeOutDuration == 0 then
            camShakeInstance:StartFadeOut(p5 or camShakeInstance.fadeInDuration)
        end
    end
end

function CamShaker.Update(self, dt)
    local v2 = vector
    local v3 = vector
    local _camShakeInstances = self._camShakeInstances

    for i = 1, #_camShakeInstances do
        local camShakeInstance = _camShakeInstances[i]
        local State = camShakeInstance:GetState()

        if State == CameraShakeState.Inactive and camShakeInstance.DeleteOnInactive then
            self._removeInstances[#self._removeInstances + 1] = i
        elseif State ~= CameraShakeState.Inactive then
            local v4 = camShakeInstance:UpdateShake(dt)

            v2 += v4 * camShakeInstance.PositionInfluence
            v3 += v4 * camShakeInstance.RotationInfluence
        end
    end

    for i = #self._removeInstances, 1, -1 do
        local removeInstance = self._removeInstances[i]

        table.remove(_camShakeInstances, removeInstance)
        self._removeInstances[i] = nil
    end

    return new(v2) * Angles(0, rad(v3.Y), 0) * Angles(rad(v3.X), 0, (rad(v3.Z)))
end

function CamShaker.Shake(self, shakeInstance)
    assert(
        type(shakeInstance) == "table" and shakeInstance._camShakeInstance,
        "ShakeInstance must be of type CameraShakeInstance"
    )
    self._camShakeInstances[#self._camShakeInstances + 1] = shakeInstance

    return shakeInstance
end

function CamShaker.ShakeSustain(self, shakeInstance)
    assert(
        type(shakeInstance) == "table" and shakeInstance._camShakeInstance,
        "ShakeInstance must be of type CameraShakeInstance"
    )
    self._camShakeInstances[#self._camShakeInstances + 1] = shakeInstance
    shakeInstance:StartFadeIn(shakeInstance.fadeInDuration)

    return shakeInstance
end

function CamShaker.ShakeOnce(self, p10, p11, p12, p13, p14, p15)
    local cameraShakeInstance = CameraShakeInstance.new(p10, p11, p12, p13)

    cameraShakeInstance.PositionInfluence = typeof(p14) == "Vector3" and p14 or Vector3.new(0.15, 0.15, 0.15)
    cameraShakeInstance.RotationInfluence = typeof(p15) == "Vector3" and p15 or Vector3.new(1, 1, 1)
    self._camShakeInstances[#self._camShakeInstances + 1] = cameraShakeInstance

    return cameraShakeInstance
end

function CamShaker.StartShake(self, p17, p18, p19, p20, p21)
    local cameraShakeInstance = CameraShakeInstance.new(p17, p18, p19)

    cameraShakeInstance.PositionInfluence = typeof(p20) == "Vector3" and p20 or Vector3.new(0.15, 0.15, 0.15)
    cameraShakeInstance.RotationInfluence = typeof(p21) == "Vector3" and p21 or Vector3.new(1, 1, 1)
    cameraShakeInstance:StartFadeIn(p19)
    self._camShakeInstances[#self._camShakeInstances + 1] = cameraShakeInstance

    return cameraShakeInstance
end

return CamShaker
