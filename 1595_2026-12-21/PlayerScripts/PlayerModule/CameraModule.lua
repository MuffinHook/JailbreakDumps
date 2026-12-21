local t1 = {}

t1.__index = t1

local t2 = {
    "CameraMinZoomDistance",
    "CameraMaxZoomDistance",
    "CameraMode",
    "DevCameraOcclusionMode",
    "DevComputerCameraMode",
    "DevTouchCameraMode",
    "DevComputerMovementMode",
    "DevTouchMovementMode",
    "DevEnableMouseLock"
}
local t3 = {
    "ComputerCameraMovementMode",
    "ComputerMovementMode",
    "ControlMode",
    "GamepadCameraSensitivity",
    "MouseSensitivity",
    "RotationType",
    "TouchCameraMovementMode",
    "TouchMovementMode"
}
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VRService = game:GetService("VRService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local CameraUtils = require(script:WaitForChild("CameraUtils"))
local CameraInput = require(script:WaitForChild("CameraInput"))
local ClassicCamera = require(script:WaitForChild("ClassicCamera"))
local OrbitalCamera = require(script:WaitForChild("OrbitalCamera"))
local LegacyCamera = require(script:WaitForChild("LegacyCamera"))
local VehicleCamera = require(script:WaitForChild("VehicleCamera"))
local VRCamera = require(script:WaitForChild("VRCamera"))
local VRVehicleCamera = require(script:WaitForChild("VRVehicleCamera"))
local Invisicam = require(script:WaitForChild("Invisicam"))
local Poppercam = require(script:WaitForChild("Poppercam"))
local TransparencyController = require(script:WaitForChild("TransparencyController"))
local MouseLockController = require(script:WaitForChild("MouseLockController"))
local t4 = {}
local t5 = {}
local PlayerScripts = Players.LocalPlayer:WaitForChild("PlayerScripts")

PlayerScripts:RegisterTouchCameraMovementMode(Enum.TouchCameraMovementMode.Default)
PlayerScripts:RegisterTouchCameraMovementMode(Enum.TouchCameraMovementMode.Follow)
PlayerScripts:RegisterTouchCameraMovementMode(Enum.TouchCameraMovementMode.Classic)
PlayerScripts:RegisterComputerCameraMovementMode(Enum.ComputerCameraMovementMode.Default)
PlayerScripts:RegisterComputerCameraMovementMode(Enum.ComputerCameraMovementMode.Follow)
PlayerScripts:RegisterComputerCameraMovementMode(Enum.ComputerCameraMovementMode.Classic)
PlayerScripts:RegisterComputerCameraMovementMode(Enum.ComputerCameraMovementMode.CameraToggle)

function t1.new()
    local self = setmetatable({}, t1)

    self.activeCameraController = nil
    self.activeOcclusionModule = nil
    self.activeTransparencyController = nil
    self.activeMouseLockController = nil
    self.currentComputerCameraMovementMode = nil
    self.cameraSubjectChangedConn = nil
    self.cameraTypeChangedConn = nil

    for _, player in pairs(Players:GetPlayers()) do
        self:OnPlayerAdded(player)
    end

    Players.PlayerAdded:Connect(function(player)
        self:OnPlayerAdded(player)
    end)
    self.activeTransparencyController = TransparencyController.new()
    self.activeTransparencyController:Enable(true)
    self.activeMouseLockController = MouseLockController.new()

    local BindableToggleEvent = self.activeMouseLockController:GetBindableToggleEvent()

    if BindableToggleEvent then
        BindableToggleEvent:Connect(function()
            self:OnMouseLockToggled()
        end)
    end

    self:ActivateCameraController(self:GetCameraControlChoice())
    self:ActivateOcclusionModule(Players.LocalPlayer.DevCameraOcclusionMode)
    self:OnCurrentCameraChanged()
    RunService:BindToRenderStep("cameraRenderUpdate", Enum.RenderPriority.Camera.Value, function(dt)
        self:Update(dt)
    end)

    for _, property in pairs(t2) do
        Players.LocalPlayer:GetPropertyChangedSignal(property):Connect(function()
            self:OnLocalPlayerCameraPropertyChanged(property)
        end)
    end

    for _, property2 in pairs(t3) do
        UserGameSettings:GetPropertyChangedSignal(property2):Connect(function()
            self:OnUserGameSettingsPropertyChanged(property2)
        end)
    end

    game.Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
        self:OnCurrentCameraChanged()
    end)

    return self
end

function t1.GetCameraMovementModeFromSettings(self)
    if Players.LocalPlayer.CameraMode == Enum.CameraMode.LockFirstPerson then
        return CameraUtils.ConvertCameraModeEnumToStandard(Enum.ComputerCameraMovementMode.Classic)
    end

    local devComputerCameraMovementMode, v1

    if UserInputService.TouchEnabled then
        devComputerCameraMovementMode = CameraUtils.ConvertCameraModeEnumToStandard(Players.LocalPlayer.DevTouchCameraMode)
        v1 = CameraUtils.ConvertCameraModeEnumToStandard(UserGameSettings.TouchCameraMovementMode)
    else
        devComputerCameraMovementMode = CameraUtils.ConvertCameraModeEnumToStandard(Players.LocalPlayer.DevComputerCameraMode)
        v1 = CameraUtils.ConvertCameraModeEnumToStandard(UserGameSettings.ComputerCameraMovementMode)
    end

    if devComputerCameraMovementMode == Enum.DevComputerCameraMovementMode.UserChoice then
        return v1
    end

    return devComputerCameraMovementMode
end

function t1:ActivateOcclusionModule(devCameraOcclusionMode)
    local v2

    if devCameraOcclusionMode == Enum.DevCameraOcclusionMode.Zoom then
        v2 = Poppercam
    elseif devCameraOcclusionMode == Enum.DevCameraOcclusionMode.Invisicam then
        v2 = Invisicam
    else
        warn("CameraScript ActivateOcclusionModule called with unsupported mode")

        return
    end

    self.occlusionMode = devCameraOcclusionMode

    if self.activeOcclusionModule and self.activeOcclusionModule:GetOcclusionMode() == devCameraOcclusionMode then
        if not self.activeOcclusionModule:GetEnabled() then
            self.activeOcclusionModule:Enable(true)
        end
    else
        local activeOcclusionModule = self.activeOcclusionModule

        self.activeOcclusionModule = t5[v2]

        if not self.activeOcclusionModule then
            self.activeOcclusionModule = v2.new()

            if self.activeOcclusionModule then
                t5[v2] = self.activeOcclusionModule
            end
        end

        if self.activeOcclusionModule then
            if self.activeOcclusionModule:GetOcclusionMode() ~= devCameraOcclusionMode then
                warn(
                    "CameraScript ActivateOcclusionModule mismatch: ",
                    self.activeOcclusionModule:GetOcclusionMode(),
                    "~=",
                    devCameraOcclusionMode
                )
            end

            if activeOcclusionModule then
                if activeOcclusionModule ~= self.activeOcclusionModule then
                    activeOcclusionModule:Enable(false)
                else
                    warn("CameraScript ActivateOcclusionModule failure to detect already running correct module")
                end
            end

            if devCameraOcclusionMode == Enum.DevCameraOcclusionMode.Invisicam then
                if Players.LocalPlayer.Character then
                    self.activeOcclusionModule:CharacterAdded(Players.LocalPlayer.Character, Players.LocalPlayer)
                end
            else
                for _, player in pairs(Players:GetPlayers()) do
                    if player and player.Character then
                        self.activeOcclusionModule:CharacterAdded(player.Character, player)
                    end
                end

                self.activeOcclusionModule:OnCameraSubjectChanged(game.Workspace.CurrentCamera.CameraSubject)
            end

            self.activeOcclusionModule:Enable(true)
        end
    end
end

function t1:ShouldUseVehicleCamera()
    local CurrentCamera = workspace.CurrentCamera

    if not CurrentCamera then
        return false
    end

    local CameraType = CurrentCamera.CameraType
    local CameraSubject = CurrentCamera.CameraSubject
    local v3 = CameraType == Enum.CameraType.Custom or CameraType == Enum.CameraType.Follow
    local v4 = CameraSubject and (CameraSubject:IsA("VehicleSeat") or CameraSubject:GetAttribute("VehicleSeatCam"))
        or false
    local v5 = self.occlusionMode ~= Enum.DevCameraOcclusionMode.Invisicam

    return v4 and v3 and v5
end

function t1:ActivateCameraController(CameraMovementMode, cameraType)
    local v6

    if cameraType ~= nil then
        if cameraType == Enum.CameraType.Scriptable then
            if self.activeCameraController then
                self.activeCameraController:Enable(false)
                self.activeCameraController = nil
            end

            return
        end

        if cameraType == Enum.CameraType.Custom then
            CameraMovementMode = self:GetCameraMovementModeFromSettings()
        elseif cameraType == Enum.CameraType.Track then
            CameraMovementMode = Enum.ComputerCameraMovementMode.Classic
        elseif cameraType == Enum.CameraType.Follow then
            CameraMovementMode = Enum.ComputerCameraMovementMode.Follow
        elseif cameraType == Enum.CameraType.Orbital then
            CameraMovementMode = Enum.ComputerCameraMovementMode.Orbital
        elseif cameraType == Enum.CameraType.Attach
            or cameraType == Enum.CameraType.Watch
            or cameraType == Enum.CameraType.Fixed then
            v6 = LegacyCamera
        else
            warn("CameraScript encountered an unhandled Camera.CameraType value: ", cameraType)
        end
    end

    if not v6 then
        if VRService.VREnabled then
            v6 = VRCamera
        else
            if CameraMovementMode ~= Enum.ComputerCameraMovementMode.Classic
                and CameraMovementMode ~= Enum.ComputerCameraMovementMode.Follow
                and CameraMovementMode ~= Enum.ComputerCameraMovementMode.Default
                and CameraMovementMode ~= Enum.ComputerCameraMovementMode.CameraToggle then
                if CameraMovementMode == Enum.ComputerCameraMovementMode.Orbital then
                    v6 = OrbitalCamera

                    if self:ShouldUseVehicleCamera() then
                        v6 = if VRService.VREnabled then VRVehicleCamera else VehicleCamera
                    end

                    local v7 = t4[v6]
                    local activeCameraController

                    if not v7 then
                        activeCameraController = v6.new()
                        t4[v6] = activeCameraController
                    else
                        activeCameraController = t4[v6]

                        if activeCameraController.Reset then
                            activeCameraController:Reset()
                        end
                    end

                    if self.activeCameraController then
                        if self.activeCameraController ~= activeCameraController then
                            self.activeCameraController:Enable(false)
                            self.activeCameraController = activeCameraController
                            self.activeCameraController:Enable(true)
                        elseif not self.activeCameraController:GetEnabled() then
                            self.activeCameraController:Enable(true)
                        end
                    elseif activeCameraController ~= nil then
                        self.activeCameraController = activeCameraController
                        self.activeCameraController:Enable(true)
                    end

                    if self.activeCameraController then
                        if CameraMovementMode ~= nil then
                            self.activeCameraController:SetCameraMovementMode(CameraMovementMode)
                        elseif cameraType ~= nil then
                            self.activeCameraController:SetCameraType(cameraType)
                        end
                    end

                    self:OnMouseLockToggled()

                    return
                end

                warn("ActivateCameraController did not select a module.")

                return
            end

            v6 = ClassicCamera
        end
    end

    if self:ShouldUseVehicleCamera() then
        v6 = if VRService.VREnabled then VRVehicleCamera else VehicleCamera
    end

    local v7 = t4[v6]
    local activeCameraController

    if not v7 then
        activeCameraController = v6.new()
        t4[v6] = activeCameraController
    else
        activeCameraController = t4[v6]

        if activeCameraController.Reset then
            activeCameraController:Reset()
        end
    end

    if self.activeCameraController then
        if self.activeCameraController ~= activeCameraController then
            self.activeCameraController:Enable(false)
            self.activeCameraController = activeCameraController
            self.activeCameraController:Enable(true)
        elseif not self.activeCameraController:GetEnabled() then
            self.activeCameraController:Enable(true)
        end
    elseif activeCameraController ~= nil then
        self.activeCameraController = activeCameraController
        self.activeCameraController:Enable(true)
    end

    if self.activeCameraController then
        if CameraMovementMode ~= nil then
            self.activeCameraController:SetCameraMovementMode(CameraMovementMode)
        elseif cameraType ~= nil then
            self.activeCameraController:SetCameraType(cameraType)
        end
    end

    self:OnMouseLockToggled()
end

function t1:OnCameraSubjectChanged()
    local CurrentCamera = workspace.CurrentCamera
    local subject = CurrentCamera and CurrentCamera.CameraSubject

    if self.activeTransparencyController then
        self.activeTransparencyController:SetSubject(subject)
    end

    if self.activeOcclusionModule then
        self.activeOcclusionModule:OnCameraSubjectChanged(subject)
    end

    self:ActivateCameraController(nil, CurrentCamera.CameraType)
end

function t1:OnCameraTypeChanged(cameraType)
    if cameraType == Enum.CameraType.Scriptable and UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
        CameraUtils.restoreMouseBehavior()
    end

    self:ActivateCameraController(nil, cameraType)
end

function t1:OnCurrentCameraChanged()
    local CurrentCamera = game.Workspace.CurrentCamera

    if not CurrentCamera then
        return
    end

    if self.cameraSubjectChangedConn then
        self.cameraSubjectChangedConn:Disconnect()
    end

    if self.cameraTypeChangedConn then
        self.cameraTypeChangedConn:Disconnect()
    end

    self.cameraSubjectChangedConn = CurrentCamera:GetPropertyChangedSignal("CameraSubject"):Connect(function()
        self:OnCameraSubjectChanged(CurrentCamera.CameraSubject)
    end)
    self.cameraTypeChangedConn = CurrentCamera:GetPropertyChangedSignal("CameraType"):Connect(function()
        self:OnCameraTypeChanged(CurrentCamera.CameraType)
    end)
    self:OnCameraSubjectChanged(CurrentCamera.CameraSubject)
    self:OnCameraTypeChanged(CurrentCamera.CameraType)
end

function t1:OnLocalPlayerCameraPropertyChanged(property: string)
    if property == "CameraMode" then
        if Players.LocalPlayer.CameraMode == Enum.CameraMode.LockFirstPerson then
            if not self.activeCameraController or self.activeCameraController:GetModuleName() ~= "ClassicCamera" then
                self:ActivateCameraController(CameraUtils.ConvertCameraModeEnumToStandard(Enum.DevComputerCameraMovementMode.Classic))
            end

            if self.activeCameraController then
                self.activeCameraController:UpdateForDistancePropertyChange()
            end
        elseif Players.LocalPlayer.CameraMode == Enum.CameraMode.Classic then
            local CameraMovementMode = self:GetCameraMovementModeFromSettings()

            self:ActivateCameraController(CameraUtils.ConvertCameraModeEnumToStandard(CameraMovementMode))
        else
            warn("Unhandled value for property player.CameraMode: ", Players.LocalPlayer.CameraMode)
        end
    elseif property == "DevComputerCameraMode" or property == "DevTouchCameraMode" then
        local CameraMovementMode = self:GetCameraMovementModeFromSettings()

        self:ActivateCameraController(CameraUtils.ConvertCameraModeEnumToStandard(CameraMovementMode))
    elseif property == "DevCameraOcclusionMode" then
        self:ActivateOcclusionModule(Players.LocalPlayer.DevCameraOcclusionMode)
    elseif property ~= "CameraMinZoomDistance" and property ~= "CameraMaxZoomDistance" then
        if property == "DevTouchMovementMode" or property == "DevComputerMovementMode" then
            return
        end

        if property ~= "DevEnableMouseLock" then
        end
    elseif self.activeCameraController then
        self.activeCameraController:UpdateForDistancePropertyChange()
    end
end

function t1:OnUserGameSettingsPropertyChanged(property: string)
    if property == "ComputerCameraMovementMode" then
        local CameraMovementMode = self:GetCameraMovementModeFromSettings()

        self:ActivateCameraController(CameraUtils.ConvertCameraModeEnumToStandard(CameraMovementMode))
    end
end

function t1:Update(p11)
    if self.activeCameraController then
        self.activeCameraController:UpdateMouseBehavior()

        local cframe, focus = self.activeCameraController:Update(p11)

        if self.activeOcclusionModule then
            cframe, focus = self.activeOcclusionModule:Update(p11, cframe, focus)
        end

        local CurrentCamera = game.Workspace.CurrentCamera

        CurrentCamera.CFrame = cframe
        CurrentCamera.Focus = focus

        if self.activeTransparencyController then
            self.activeTransparencyController:Update(p11)
        end

        if CameraInput.getInputEnabled() then
            CameraInput.resetInputForFrameEnd()
        end
    end
end

function t1.GetCameraControlChoice(self)
    local LocalPlayer = Players.LocalPlayer

    if LocalPlayer then
        if UserInputService:GetLastInputType() == Enum.UserInputType.Touch or UserInputService.TouchEnabled then
            if LocalPlayer.DevTouchCameraMode == Enum.DevTouchCameraMovementMode.UserChoice then
                return CameraUtils.ConvertCameraModeEnumToStandard(UserGameSettings.TouchCameraMovementMode)
            end

            return CameraUtils.ConvertCameraModeEnumToStandard(LocalPlayer.DevTouchCameraMode)
        end

        if LocalPlayer.DevComputerCameraMode == Enum.DevComputerCameraMovementMode.UserChoice then
            local v8 = CameraUtils.ConvertCameraModeEnumToStandard(UserGameSettings.ComputerCameraMovementMode)

            return CameraUtils.ConvertCameraModeEnumToStandard(v8)
        end

        return CameraUtils.ConvertCameraModeEnumToStandard(LocalPlayer.DevComputerCameraMode)
    end
end

function t1:OnCharacterAdded(character, player)
    if self.activeOcclusionModule then
        self.activeOcclusionModule:CharacterAdded(character, player)
    end
end

function t1:OnCharacterRemoving(character, player)
    if self.activeOcclusionModule then
        self.activeOcclusionModule:CharacterRemoving(character, player)
    end
end

function t1.OnPlayerAdded(self, player)
    player.CharacterAdded:Connect(function(character)
        self:OnCharacterAdded(character, player)
    end)
    player.CharacterRemoving:Connect(function(character)
        self:OnCharacterRemoving(character, player)
    end)
end

function t1:OnMouseLockToggled()
    if self.activeMouseLockController then
        local IsMouseLocked = self.activeMouseLockController:GetIsMouseLocked()
        local MouseLockOffset = self.activeMouseLockController:GetMouseLockOffset()

        if self.activeCameraController then
            self.activeCameraController:SetIsMouseLocked(IsMouseLocked)
            self.activeCameraController:SetMouseLockOffset(MouseLockOffset)
        end
    end
end

return (t1.new())
