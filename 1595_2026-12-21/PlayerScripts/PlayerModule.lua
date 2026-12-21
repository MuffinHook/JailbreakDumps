local t1 = {}

t1.__index = t1

function t1.new()
    local self = setmetatable({}, t1)

    self.cameras = require(script:WaitForChild("CameraModule"))
    self.controls = require(script:WaitForChild("ControlModule"))

    return self
end

function t1:GetCameras()
    return self.cameras
end

function t1:GetControls()
    return self.controls
end

function t1:GetClickToMoveController()
    return self.controls:GetClickToMoveController()
end

return t1.new()
