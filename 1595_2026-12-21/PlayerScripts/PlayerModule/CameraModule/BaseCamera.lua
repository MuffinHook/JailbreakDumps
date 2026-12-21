local CommonUtils = script.Parent.Parent:WaitForChild("CommonUtils")
local FlagUtil = require(CommonUtils:WaitForChild("FlagUtil"))
local ok, result = pcall(function()
    return UserSettings():IsUserFeatureEnabled("UserFixGamepadMaxZoom")
end)
local v1 = ok and result
local UserFixCameraOffsetJitter2 = FlagUtil.getUserFlag("UserFixCameraOffsetJitter2")
Vector2.new(0.2617993877991494, 0)
Vector2.new(0.7853981633974483, 0)
Vector2.new(0, 0)
local CameraUtils = require(script.Parent:WaitForChild("CameraUtils"))
local ZoomController = require(script.Parent:WaitForChild("ZoomController"))
local CameraToggleStateController = require(script.Parent:WaitForChild("CameraToggleStateController"))
local CameraInput = require(script.Parent:WaitForChild("CameraInput"))
local CameraUI = require(script.Parent:WaitForChild("CameraUI"))
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
game:GetService("StarterGui")
local VRService = game:GetService("VRService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local LocalPlayer = Players.LocalPlayer
local BaseCamera = {}

BaseCamera.__index = BaseCamera

function BaseCamera.new()
    local self = setmetatable({}, BaseCamera)

    self.gamepadZoomLevels = { 0, 10, 20 }
    self.FIRST_PERSON_DISTANCE_THRESHOLD = 1
    self.cameraType = nil
    self.cameraMovementMode = nil
    self.lastCameraTransform = nil
    self.lastUserPanCamera = tick()
    self.humanoidRootPart = nil
    self.humanoidCache = {}
    self.lastSubject = nil
    self.lastSubjectPosition = Vector3.new(0, 5, 0)
    self.lastSubjectCFrame = CFrame.new(self.lastSubjectPosition)
    self.currentSubjectDistance = math.clamp(12.5, LocalPlayer.CameraMinZoomDistance, LocalPlayer.CameraMaxZoomDistance)
    self.inFirstPerson = false
    self.inMouseLockedMode = false
    self.portraitMode = false
    self.isSmallTouchScreen = false
    self.resetCameraAngle = true
    self.enabled = false
    self.PlayerGui = nil
    self.cameraChangedConn = nil
    self.viewportSizeChangedConn = nil
    self.shouldUseVRRotation = false
    self.VRRotationIntensityAvailable = false
    self.lastVRRotationIntensityCheckTime = 0
    self.lastVRRotationTime = 0
    self.vrRotateKeyCooldown = {}
    self.cameraTranslationConstraints = Vector3.new(1, 1, 1)
    self.humanoidJumpOrigin = nil
    self.trackingHumanoid = nil
    self.cameraFrozen = false
    self.subjectStateChangedConn = nil
    self.gamepadZoomPressConnection = nil
    self.mouseLockOffset = Vector3.new(0, 0, 0)

    if LocalPlayer.Character then
        self:OnCharacterAdded(LocalPlayer.Character)
    end

    LocalPlayer.CharacterAdded:Connect(function(character)
        self:OnCharacterAdded(character)
    end)

    if self.playerCameraModeChangeConn then
        self.playerCameraModeChangeConn:Disconnect()
    end

    self.playerCameraModeChangeConn = LocalPlayer:GetPropertyChangedSignal("CameraMode"):Connect(function()
        self:OnPlayerCameraPropertyChange()
    end)

    if self.minDistanceChangeConn then
        self.minDistanceChangeConn:Disconnect()
    end

    self.minDistanceChangeConn = LocalPlayer:GetPropertyChangedSignal("CameraMinZoomDistance"):Connect(function()
        self:OnPlayerCameraPropertyChange()
    end)

    if self.maxDistanceChangeConn then
        self.maxDistanceChangeConn:Disconnect()
    end

    self.maxDistanceChangeConn = LocalPlayer:GetPropertyChangedSignal("CameraMaxZoomDistance"):Connect(function()
        self:OnPlayerCameraPropertyChange()
    end)

    if self.playerDevTouchMoveModeChangeConn then
        self.playerDevTouchMoveModeChangeConn:Disconnect()
    end

    self.playerDevTouchMoveModeChangeConn = LocalPlayer:GetPropertyChangedSignal("DevTouchMovementMode"):Connect(function()
        self:OnDevTouchMovementModeChanged()
    end)
    self:OnDevTouchMovementModeChanged()

    if self.gameSettingsTouchMoveMoveChangeConn then
        self.gameSettingsTouchMoveMoveChangeConn:Disconnect()
    end

    self.gameSettingsTouchMoveMoveChangeConn = UserGameSettings:GetPropertyChangedSignal("TouchMovementMode"):Connect(function()
        self:OnGameSettingsTouchMovementModeChanged()
    end)
    self:OnGameSettingsTouchMovementModeChanged()
    UserGameSettings:SetCameraYInvertVisible()
    UserGameSettings:SetGamepadCameraSensitivityVisible()
    self.hasGameLoaded = game:IsLoaded()

    if not self.hasGameLoaded then
        self.gameLoadedConn = game.Loaded:Connect(function()
            self.hasGameLoaded = true
            self.gameLoadedConn:Disconnect()
            self.gameLoadedConn = nil
        end)
    end

    self:OnPlayerCameraPropertyChange()

    return self
end

function BaseCamera.GetModuleName(_)
    return "BaseCamera"
end

function BaseCamera:OnCharacterAdded(character)
    self.resetCameraAngle = self.resetCameraAngle or self:GetEnabled()
    self.humanoidRootPart = nil

    if UserInputService.TouchEnabled then
        self.PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("Tool") then
                self.isAToolEquipped = true
            end
        end

        character.ChildAdded:Connect(function(child)
            if child:IsA("Tool") then
                self.isAToolEquipped = true
            end
        end)
        character.ChildRemoved:Connect(function(child)
            if child:IsA("Tool") then
                self.isAToolEquipped = false
            end
        end)
    end
end

function BaseCamera:GetHumanoidRootPart()
    if not self.humanoidRootPart and LocalPlayer.Character then
        local Humanoid = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")

        if Humanoid then
            self.humanoidRootPart = Humanoid.RootPart
        end
    end

    return self.humanoidRootPart
end

function BaseCamera.GetBodyPartToFollow(_: table, humanoid, _: boolean)
    if humanoid:GetState() == Enum.HumanoidStateType.Dead then
        local Parent = humanoid.Parent

        if Parent and Parent:IsA("Model") then
            return Parent:FindFirstChild("Head") or humanoid.RootPart
        end
    end

    return humanoid.RootPart
end

function BaseCamera:GetSubjectCFrame()
    local lastSubjectCFrame = self.lastSubjectCFrame
    local CurrentCamera = workspace.CurrentCamera
    local instance = CurrentCamera and CurrentCamera.CameraSubject

    if not instance then
        return lastSubjectCFrame
    end

    if instance:IsA("Humanoid") then
        local v2 = instance:GetState() == Enum.HumanoidStateType.Dead
        local CameraOffset = instance.CameraOffset

        if UserFixCameraOffsetJitter2 and self:GetIsMouseLocked() then
            CameraOffset = Vector3.new()
        end

        local RootPart = instance.RootPart

        if v2 and instance.Parent and instance.Parent:IsA("Model") then
            RootPart = instance.Parent:FindFirstChild("Head") or RootPart
        end

        if RootPart and RootPart:IsA("BasePart") then
            local v3

            if instance.RigType == Enum.HumanoidRigType.R15 then
                if instance.AutomaticScalingEnabled then
                    v3 = Vector3.new(0, 1.5, 0)

                    local RootPart2 = instance.RootPart

                    if RootPart == RootPart2 then
                        local y = (RootPart2.Size.Y - 2) / 2

                        v3 += Vector3.new(0, y, 0)
                    end
                else
                    v3 = Vector3.new(0, 2, 0)
                end
            else
                v3 = Vector3.new(0, 1.5, 0)
            end

            if v2 then
                v3 = Vector3.new(0, 0, 0)
            end

            lastSubjectCFrame = RootPart.CFrame * CFrame.new(v3 + CameraOffset)
        end
    elseif instance:IsA("BasePart") then
        lastSubjectCFrame = instance.CFrame
    elseif instance:IsA("Model") then
        lastSubjectCFrame = if instance.PrimaryPart then instance:GetPrimaryPartCFrame() else CFrame.new()
    end

    if lastSubjectCFrame then
        self.lastSubjectCFrame = lastSubjectCFrame
    end

    return lastSubjectCFrame
end

function BaseCamera.GetSubjectVelocity(_)
    local CurrentCamera = workspace.CurrentCamera
    local model = CurrentCamera and CurrentCamera.CameraSubject

    if not model then
        return Vector3.new(0, 0, 0)
    end

    if model:IsA("BasePart") then
        return model.Velocity
    end

    if model:IsA("Humanoid") then
        local RootPart = model.RootPart

        if RootPart then
            return RootPart.Velocity
        end
    elseif model:IsA("Model") then
        local PrimaryPart = model.PrimaryPart

        if PrimaryPart then
            return PrimaryPart.Velocity
        end
    end

    return Vector3.new(0, 0, 0)
end

function BaseCamera.GetSubjectRotVelocity(_)
    local CurrentCamera = workspace.CurrentCamera
    local model = CurrentCamera and CurrentCamera.CameraSubject

    if not model then
        return Vector3.new(0, 0, 0)
    end

    if model:IsA("BasePart") then
        return model.RotVelocity
    end

    if model:IsA("Humanoid") then
        local RootPart = model.RootPart

        if RootPart then
            return RootPart.RotVelocity
        end
    elseif model:IsA("Model") then
        local PrimaryPart = model.PrimaryPart

        if PrimaryPart then
            return PrimaryPart.RotVelocity
        end
    end

    return Vector3.new(0, 0, 0)
end

function BaseCamera:StepZoom()
    local currentSubjectDistance = self.currentSubjectDistance
    local zoomDelta = CameraInput.getZoomDelta()

    if math.abs(zoomDelta) > 0 then
        local cameraToSubjectDistance

        if zoomDelta > 0 then
            local v4 = currentSubjectDistance + zoomDelta * (currentSubjectDistance * 0.5 + 1)

            cameraToSubjectDistance = math.max(v4, self.FIRST_PERSON_DISTANCE_THRESHOLD)
        else
            local v5 = (currentSubjectDistance + zoomDelta) / (1 - zoomDelta * 0.5)

            cameraToSubjectDistance = math.max(v5, 0.5)
        end

        if cameraToSubjectDistance < self.FIRST_PERSON_DISTANCE_THRESHOLD then
            cameraToSubjectDistance = 0.5
        end

        self:SetCameraToSubjectDistance(cameraToSubjectDistance)
    end

    return ZoomController.GetZoomRadius()
end

function BaseCamera:GetSubjectPosition()
    local lastSubjectPosition = self.lastSubjectPosition
    local CurrentCamera = game.Workspace.CurrentCamera
    local lastSubject = CurrentCamera and CurrentCamera.CameraSubject

    if not lastSubject then
        return nil
    end

    if lastSubject:IsA("Humanoid") then
        local v6 = lastSubject:GetState() == Enum.HumanoidStateType.Dead
        local CameraOffset = lastSubject.CameraOffset

        if UserFixCameraOffsetJitter2 and self:GetIsMouseLocked() then
            CameraOffset = Vector3.new()
        end

        local RootPart = lastSubject.RootPart

        if v6 and lastSubject.Parent and lastSubject.Parent:IsA("Model") then
            RootPart = lastSubject.Parent:FindFirstChild("Head") or RootPart
        end

        if RootPart and RootPart:IsA("BasePart") then
            local v7

            if lastSubject.RigType == Enum.HumanoidRigType.R15 then
                if lastSubject.AutomaticScalingEnabled then
                    v7 = Vector3.new(0, 1.5, 0)

                    if RootPart == lastSubject.RootPart then
                        local y = lastSubject.RootPart.Size.Y / 2 - 1

                        v7 += Vector3.new(0, y, 0)
                    end
                else
                    v7 = Vector3.new(0, 2, 0)
                end
            else
                v7 = Vector3.new(0, 1.5, 0)
            end

            if v6 then
                v7 = Vector3.new(0, 0, 0)
            end

            lastSubjectPosition = RootPart.CFrame.p + RootPart.CFrame:vectorToWorldSpace(v7 + CameraOffset)
        end
    elseif lastSubject:IsA("VehicleSeat") or lastSubject:GetAttribute("VehicleSeatCam") then
        lastSubjectPosition = lastSubject.CFrame.p + lastSubject.CFrame:vectorToWorldSpace(Vector3.new(0, 5, 0))
    elseif lastSubject:IsA("SkateboardPlatform") then
        lastSubjectPosition = lastSubject.CFrame.p + Vector3.new(0, 5, 0)
    elseif lastSubject:IsA("BasePart") then
        lastSubjectPosition = lastSubject.CFrame.p
    elseif lastSubject:IsA("Model") then
        lastSubjectPosition = if lastSubject.PrimaryPart then lastSubject:GetPrimaryPartCFrame().p else lastSubject:GetModelCFrame().p
    end

    self.lastSubject = lastSubject
    self.lastSubjectPosition = lastSubjectPosition

    return lastSubjectPosition
end

function BaseCamera:OnViewportSizeChanged()
    local ViewportSize = game.Workspace.CurrentCamera.ViewportSize

    self.portraitMode = ViewportSize.X < ViewportSize.Y
    self.isSmallTouchScreen = UserInputService.TouchEnabled and (ViewportSize.Y < 500 or ViewportSize.X < 700)
end

function BaseCamera:OnCurrentCameraChanged()
    if UserInputService.TouchEnabled then
        if self.viewportSizeChangedConn then
            self.viewportSizeChangedConn:Disconnect()
            self.viewportSizeChangedConn = nil
        end

        local CurrentCamera = game.Workspace.CurrentCamera

        if CurrentCamera then
            self:OnViewportSizeChanged()
            self.viewportSizeChangedConn = CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
                self:OnViewportSizeChanged()
            end)
        end
    end

    if self.cameraSubjectChangedConn then
        self.cameraSubjectChangedConn:Disconnect()
        self.cameraSubjectChangedConn = nil
    end

    local CurrentCamera = game.Workspace.CurrentCamera

    if CurrentCamera then
        self.cameraSubjectChangedConn = CurrentCamera:GetPropertyChangedSignal("CameraSubject"):Connect(function()
            self:OnNewCameraSubject()
        end)
        self:OnNewCameraSubject()
    end
end

function BaseCamera:OnDynamicThumbstickEnabled()
    if UserInputService.TouchEnabled then
        self.isDynamicThumbstickEnabled = true
    end
end

function BaseCamera:OnDynamicThumbstickDisabled()
    self.isDynamicThumbstickEnabled = false
end

function BaseCamera:OnGameSettingsTouchMovementModeChanged()
    if LocalPlayer.DevTouchMovementMode == Enum.DevTouchMovementMode.UserChoice then
        if UserGameSettings.TouchMovementMode == Enum.TouchMovementMode.DynamicThumbstick
            or UserGameSettings.TouchMovementMode == Enum.TouchMovementMode.Default then
            self:OnDynamicThumbstickEnabled()
        else
            self:OnDynamicThumbstickDisabled()
        end
    end
end

function BaseCamera:OnDevTouchMovementModeChanged()
    if LocalPlayer.DevTouchMovementMode == Enum.DevTouchMovementMode.DynamicThumbstick then
        self:OnDynamicThumbstickEnabled()
    else
        self:OnGameSettingsTouchMovementModeChanged()
    end
end

function BaseCamera:OnPlayerCameraPropertyChange()
    self:SetCameraToSubjectDistance(self.currentSubjectDistance)
end

function BaseCamera.InputTranslationToCameraAngleChange(_, p19, p20)
    return p19 * p20
end

function BaseCamera:GamepadZoomPress()
    local CameraToSubjectDistance = self:GetCameraToSubjectDistance()
    local CameraMaxZoomDistance = LocalPlayer.CameraMaxZoomDistance

    for i = #self.gamepadZoomLevels, 1, -1 do
        local CameraMinZoomDistance = self.gamepadZoomLevels[i]

        if not (CameraMaxZoomDistance < CameraMinZoomDistance) then
            if CameraMinZoomDistance < LocalPlayer.CameraMinZoomDistance then
                CameraMinZoomDistance = LocalPlayer.CameraMinZoomDistance

                if v1 and CameraMaxZoomDistance == CameraMinZoomDistance then
                    break
                end
            end

            if not v1 and CameraMaxZoomDistance == CameraMinZoomDistance then
                break
            end

            if CameraMinZoomDistance + (CameraMaxZoomDistance - CameraMinZoomDistance) / 2 < CameraToSubjectDistance then
                self:SetCameraToSubjectDistance(CameraMinZoomDistance)

                return
            end

            CameraMaxZoomDistance = CameraMinZoomDistance
        end
    end

    self:SetCameraToSubjectDistance(self.gamepadZoomLevels[#self.gamepadZoomLevels])
end

function BaseCamera:Enable(enabled: boolean)
    if self.enabled ~= enabled then
        self.enabled = enabled
        self:OnEnabledChanged()
    end
end

function BaseCamera:OnEnabledChanged()
    if self.enabled then
        CameraInput.setInputEnabled(true)
        self.gamepadZoomPressConnection = CameraInput.gamepadZoomPress:Connect(function()
            self:GamepadZoomPress()
        end)

        if LocalPlayer.CameraMode == Enum.CameraMode.LockFirstPerson then
            self.currentSubjectDistance = 0.5

            if not self.inFirstPerson then
                self:EnterFirstPerson()
            end
        end

        if self.cameraChangedConn then
            self.cameraChangedConn:Disconnect()
            self.cameraChangedConn = nil
        end

        self.cameraChangedConn = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
            self:OnCurrentCameraChanged()
        end)
        self:OnCurrentCameraChanged()
    else
        CameraInput.setInputEnabled(false)

        if self.gamepadZoomPressConnection then
            self.gamepadZoomPressConnection:Disconnect()
            self.gamepadZoomPressConnection = nil
        end

        self:Cleanup()
    end
end

function BaseCamera:GetEnabled()
    return self.enabled
end

function BaseCamera:Cleanup()
    if self.subjectStateChangedConn then
        self.subjectStateChangedConn:Disconnect()
        self.subjectStateChangedConn = nil
    end

    if self.viewportSizeChangedConn then
        self.viewportSizeChangedConn:Disconnect()
        self.viewportSizeChangedConn = nil
    end

    if self.cameraChangedConn then
        self.cameraChangedConn:Disconnect()
        self.cameraChangedConn = nil
    end

    self.lastCameraTransform = nil
    self.lastSubjectCFrame = nil
    CameraUtils.restoreMouseBehavior()
end

function BaseCamera:UpdateMouseBehavior()
    local v8 = UserGameSettings.ComputerMovementMode == Enum.ComputerMovementMode.ClickToMove

    if self.isCameraToggle and v8 == false then
        CameraUI.setCameraModeToastEnabled(true)
        CameraInput.enableCameraToggleInput()
        CameraToggleStateController(self.inFirstPerson)
    else
        CameraUI.setCameraModeToastEnabled(false)
        CameraInput.disableCameraToggleInput()

        if self.inFirstPerson or self.inMouseLockedMode then
            CameraUtils.setRotationTypeOverride(Enum.RotationType.CameraRelative)
            CameraUtils.setMouseBehaviorOverride(Enum.MouseBehavior.LockCenter)
        else
            CameraUtils.restoreRotationType()

            if CameraInput.getRotationActivated() then
                CameraUtils.setMouseBehaviorOverride(Enum.MouseBehavior.LockCurrentPosition)
            else
                CameraUtils.restoreMouseBehavior()
            end
        end
    end
end

function BaseCamera:UpdateForDistancePropertyChange()
    self:SetCameraToSubjectDistance(self.currentSubjectDistance)
end

function BaseCamera:SetCameraToSubjectDistance(cameraToSubjectDistance: number)
    local currentSubjectDistance = self.currentSubjectDistance

    if LocalPlayer.CameraMode == Enum.CameraMode.LockFirstPerson then
        self.currentSubjectDistance = 0.5

        if not self.inFirstPerson then
            self:EnterFirstPerson()
        end
    else
        local clampedCameraToSubjectDistance = math.clamp(
            cameraToSubjectDistance,
            LocalPlayer.CameraMinZoomDistance,
            LocalPlayer.CameraMaxZoomDistance
        )

        if clampedCameraToSubjectDistance < 1 then
            self.currentSubjectDistance = 0.5

            if not self.inFirstPerson then
                self:EnterFirstPerson()
            end
        else
            self.currentSubjectDistance = clampedCameraToSubjectDistance

            if self.inFirstPerson then
                self:LeaveFirstPerson()
            end
        end
    end

    ZoomController.SetZoomParameters(
        self.currentSubjectDistance,
        (math.sign(cameraToSubjectDistance - currentSubjectDistance))
    )

    return self.currentSubjectDistance
end

function BaseCamera:SetCameraType(cameraType)
    self.cameraType = cameraType
end

function BaseCamera:GetCameraType()
    return self.cameraType
end

function BaseCamera:SetCameraMovementMode(cameraMovementMode)
    self.cameraMovementMode = cameraMovementMode
end

function BaseCamera:GetCameraMovementMode()
    return self.cameraMovementMode
end

function BaseCamera:SetIsMouseLocked(inMouseLockedMode: boolean)
    self.inMouseLockedMode = inMouseLockedMode
end

function BaseCamera:GetIsMouseLocked()
    return self.inMouseLockedMode
end

function BaseCamera:SetMouseLockOffset(mouseLockOffset)
    self.mouseLockOffset = mouseLockOffset
end

function BaseCamera:GetMouseLockOffset()
    return self.mouseLockOffset
end

function BaseCamera:InFirstPerson()
    return self.inFirstPerson
end

function BaseCamera:EnterFirstPerson()
    self.inFirstPerson = true
    self:UpdateMouseBehavior()
end

function BaseCamera:LeaveFirstPerson()
    self.inFirstPerson = false
    self:UpdateMouseBehavior()
end

function BaseCamera:GetCameraToSubjectDistance()
    return self.currentSubjectDistance
end

function BaseCamera.GetMeasuredDistanceToFocus(_)
    local CurrentCamera = game.Workspace.CurrentCamera

    return if CurrentCamera then (CurrentCamera.CoordinateFrame.p - CurrentCamera.Focus.p).magnitude else nil
end

function BaseCamera.GetCameraLookVector(self)
    return game.Workspace.CurrentCamera and game.Workspace.CurrentCamera.CFrame.LookVector or Vector3.new(0, 0, 1)
end

function BaseCamera:CalculateNewLookCFrameFromArg(p44: vector?, p45: Vector2)
    local v9 = p44 or self:GetCameraLookVector()
    local angle = math.asin(v9.Y)
    local y = math.clamp(p45.Y, angle + -1.3962634015954636, angle + 1.3962634015954636)
    local vector2 = Vector2.new(p45.X, y)
    local cframe = CFrame.new(Vector3.new(0, 0, 0), v9)

    return CFrame.Angles(0, -vector2.X, 0) * cframe * CFrame.Angles(-vector2.Y, 0, 0)
end

function BaseCamera:CalculateNewLookVectorFromArg(p47: vector?, p48: Vector2)
    return self:CalculateNewLookCFrameFromArg(p47, p48).LookVector
end

function BaseCamera:CalculateNewLookVectorVRFromArg(arg: Vector2)
    local direction = ((self:GetSubjectPosition() - game.Workspace.CurrentCamera.CFrame.p) * Vector3.new(1, 0, 1)).unit
    local vector2 = Vector2.new(arg.X, 0)
    local cframe = CFrame.new(Vector3.new(0, 0, 0), direction)

    return ((CFrame.Angles(0, -vector2.X, 0) * cframe * CFrame.Angles(-vector2.Y, 0, 0)).LookVector * Vector3.new(1, 0, 1)).unit
end

function BaseCamera:GetHumanoid()
    local v10 = LocalPlayer and LocalPlayer.Character

    if not v10 then
        return nil
    end

    local v11 = self.humanoidCache[LocalPlayer]

    if v11 and v11.Parent == v10 then
        return v11
    end

    self.humanoidCache[LocalPlayer] = nil

    local Humanoid = v10:FindFirstChildOfClass("Humanoid")

    if Humanoid then
        self.humanoidCache[LocalPlayer] = Humanoid
    end

    return Humanoid
end

function BaseCamera.GetHumanoidPartToFollow(_: table, p52, humanoidStateType)
    if humanoidStateType ~= Enum.HumanoidStateType.Dead then
        return p52.Torso
    end

    local Parent = p52.Parent

    if Parent then
        return Parent:FindFirstChild("Head") or p52.Torso
    end

    return p52.Torso
end

function BaseCamera:OnNewCameraSubject()
    if self.subjectStateChangedConn then
        self.subjectStateChangedConn:Disconnect()
        self.subjectStateChangedConn = nil
    end
end

function BaseCamera:IsInFirstPerson()
    return self.inFirstPerson
end

function BaseCamera.Update(_, _)
    error("BaseCamera:Update() This is a virtual function that should never be getting called.", 2)
end

function BaseCamera:GetCameraHeight()
    if VRService.VREnabled and not self.inFirstPerson then
        return 0.25881904510252074 * self.currentSubjectDistance
    end

    return 0
end

return BaseCamera
