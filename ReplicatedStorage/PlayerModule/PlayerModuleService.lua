local PlayerModule = game:GetService("Players").LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")
local ManualJump = PlayerModule:WaitForChild("ControlModule"):WaitForChild("ManualJump")
local CameraSensitivity = PlayerModule:WaitForChild("CameraModule"):WaitForChild("CameraSensitivity")
local module = require(PlayerModule)
local Controls = module:GetControls()
local PlayerModuleService = {}

function PlayerModuleService.setIsJumping(value: boolean)
    ManualJump.Value = value
end

function PlayerModuleService.setCameraSensitivity(value: number)
    CameraSensitivity.Value = value
end

local function getCameraController()
    local Cameras = module:GetCameras()

    if Cameras then
        local activeCameraController = Cameras.activeCameraController

        if activeCameraController then
            return activeCameraController
        end
    end

    return nil
end

function PlayerModuleService.getCameraToSubjectDistance()
    local Cameras = module:GetCameras()
    local activeCameraController = Cameras and Cameras.activeCameraController or nil

    if activeCameraController then
        return activeCameraController:GetCameraToSubjectDistance()
    end

    return nil
end

function PlayerModuleService.setCameraToSubjectDistance(cameraToSubjectDistance: number)
    local Cameras = module:GetCameras()
    local activeCameraController = Cameras and Cameras.activeCameraController or nil

    if activeCameraController then
        activeCameraController:SetCameraToSubjectDistance(cameraToSubjectDistance)

        return true
    end

    return false
end

function PlayerModuleService.getMoveVector()
    return Controls:GetMoveVector()
end

return PlayerModuleService
