local CameraShakeInstance = require(script.Parent.CameraShakeInstance)
local t1 = {
    Bump = function()
        local cameraShakeInstance = CameraShakeInstance.new(2.5, 4, 0.1, 0.75)

        cameraShakeInstance.PositionInfluence = Vector3.new(0.15, 0.15, 0.15)
        cameraShakeInstance.RotationInfluence = Vector3.new(1, 1, 1)

        return cameraShakeInstance
    end,
    Explosion = function()
        local cameraShakeInstance = CameraShakeInstance.new(5, 10, 0, 1.5)

        cameraShakeInstance.PositionInfluence = Vector3.new(0.25, 0.25, 0.25)
        cameraShakeInstance.RotationInfluence = Vector3.new(4, 1, 1)

        return cameraShakeInstance
    end,
    Earthquake = function()
        local cameraShakeInstance = CameraShakeInstance.new(0.6, 3.5, 2, 10)

        cameraShakeInstance.PositionInfluence = Vector3.new(0.25, 0.25, 0.25)
        cameraShakeInstance.RotationInfluence = Vector3.new(1, 1, 4)

        return cameraShakeInstance
    end,
    BadTrip = function()
        local cameraShakeInstance = CameraShakeInstance.new(10, 0.15, 5, 10)

        cameraShakeInstance.PositionInfluence = Vector3.new(0, 0, 0.15)
        cameraShakeInstance.RotationInfluence = Vector3.new(2, 1, 4)

        return cameraShakeInstance
    end,
    HandheldCamera = function()
        local cameraShakeInstance = CameraShakeInstance.new(1, 0.25, 5, 10)

        cameraShakeInstance.PositionInfluence = Vector3.new(0, 0, 0)
        cameraShakeInstance.RotationInfluence = Vector3.new(1, 0.5, 0.5)

        return cameraShakeInstance
    end,
    Vibration = function()
        local cameraShakeInstance = CameraShakeInstance.new(0.4, 20, 2, 2)

        cameraShakeInstance.PositionInfluence = Vector3.new(0, 0.15, 0)
        cameraShakeInstance.RotationInfluence = Vector3.new(1.25, 0, 4)

        return cameraShakeInstance
    end,
    RoughDriving = function()
        local cameraShakeInstance = CameraShakeInstance.new(1, 2, 1, 1)

        cameraShakeInstance.PositionInfluence = Vector3.new(0, 0, 0)
        cameraShakeInstance.RotationInfluence = Vector3.new(1, 1, 1)

        return cameraShakeInstance
    end
}

return (setmetatable({}, {
    __index = function(_, key)
        local v1 = t1[key]

        if type(v1) == "function" then
            return v1()
        end

        error("No preset found with index \"" .. key .. "\"")
    end
}))
