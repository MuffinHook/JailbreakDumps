local ok, result = pcall(function()
    return UserSettings():IsUserFeatureEnabled("UserVRVehicleCamera2")
end)
local v1 = ok and result
local VRService = game:GetService("VRService")
local LocalPlayer = game:GetService("Players").LocalPlayer
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local CameraInput = require(script.Parent:WaitForChild("CameraInput"))
local ZoomController = require(script.Parent:WaitForChild("ZoomController"))
local CommonUtils = script.Parent.Parent:WaitForChild("CommonUtils")
local UserCameraInputDt = require(CommonUtils:WaitForChild("FlagUtil")).getUserFlag("UserCameraInputDt")
local BaseCamera = require(script.Parent:WaitForChild("BaseCamera"))
local self = setmetatable({}, BaseCamera)

self.__index = self

function self.new()
    local v2 = setmetatable(BaseCamera.new(), self)

    v2.gamepadZoomLevels = { 0, 7 }
    v2.headScale = 1
    v2:SetCameraToSubjectDistance(7)
    v2.VRFadeResetTimer = 0
    v2.VREdgeBlurTimer = 0
    v2.gamepadResetConnection = nil
    v2.needsReset = true
    v2.recentered = false
    v2:Reset()

    return v2
end

function self:Reset()
    self.stepRotateTimeout = 0
end

function self.GetModuleName(_)
    return "VRBaseCamera"
end

function self:GamepadZoomPress()
    BaseCamera.GamepadZoomPress(self)
    self:GamepadReset()
    self:ResetZoom()
end

function self:GamepadReset()
    self.stepRotateTimeout = 0
    self.needsReset = true
end

function self:ResetZoom()
    ZoomController.SetZoomParameters(self.currentSubjectDistance, 0)
    ZoomController.ReleaseSpring()
end

function self:OnEnabledChanged()
    BaseCamera.OnEnabledChanged(self)

    if self.enabled then
        self.gamepadResetConnection = CameraInput.gamepadReset:Connect(function()
            self:GamepadReset()
        end)
        self.thirdPersonOptionChanged = VRService:GetPropertyChangedSignal("ThirdPersonFollowCamEnabled"):Connect(function()
            if v1 then
                self:Reset()
            elseif not self:IsInFirstPerson() then
                self:Reset()
            end
        end)
        self.vrRecentered = VRService.UserCFrameChanged:Connect(function(userCFrame, _)
            if userCFrame == Enum.UserCFrame.Floor then
                self.recentered = true
            end
        end)
    else
        if self.inFirstPerson then
            self:GamepadZoomPress()
        end

        if self.thirdPersonOptionChanged then
            self.thirdPersonOptionChanged:Disconnect()
            self.thirdPersonOptionChanged = nil
        end

        if self.vrRecentered then
            self.vrRecentered:Disconnect()
            self.vrRecentered = nil
        end

        if self.cameraHeadScaleChangedConn then
            self.cameraHeadScaleChangedConn:Disconnect()
            self.cameraHeadScaleChangedConn = nil
        end

        if self.gamepadResetConnection then
            self.gamepadResetConnection:Disconnect()
            self.gamepadResetConnection = nil
        end

        self.VREdgeBlurTimer = 0
        self:UpdateEdgeBlur(LocalPlayer, 1)

        local VRFade = Lighting:FindFirstChild("VRFade")

        if VRFade then
            VRFade.Brightness = 0
        end
    end
end

function self:OnCurrentCameraChanged()
    BaseCamera.OnCurrentCameraChanged(self)

    if self.cameraHeadScaleChangedConn then
        self.cameraHeadScaleChangedConn:Disconnect()
        self.cameraHeadScaleChangedConn = nil
    end

    local CurrentCamera = workspace.CurrentCamera

    if CurrentCamera then
        self.cameraHeadScaleChangedConn = CurrentCamera:GetPropertyChangedSignal("HeadScale"):Connect(function()
            self:OnHeadScaleChanged()
        end)
        self:OnHeadScaleChanged()
    end
end

function self:OnHeadScaleChanged()
    local HeadScale = workspace.CurrentCamera.HeadScale

    for key, gamepadZoomLevel in self.gamepadZoomLevels do
        self.gamepadZoomLevels[key] = gamepadZoomLevel * HeadScale / self.headScale
    end

    self:SetCameraToSubjectDistance(self:GetCameraToSubjectDistance() * HeadScale / self.headScale)
    self.headScale = HeadScale
end

function self:GetVRFocus(p11, p12)
    local lastCameraFocus = self.lastCameraFocus or p11

    self.cameraTranslationConstraints = Vector3.new(
        self.cameraTranslationConstraints.x,
        math.min(1, self.cameraTranslationConstraints.y + p12),
        self.cameraTranslationConstraints.z
    )

    local vector = Vector3.new(0, self:GetCameraHeight(), 0)

    return (CFrame.new(Vector3.new(p11.x, lastCameraFocus.y, p11.z):Lerp(
        p11 + vector,
        self.cameraTranslationConstraints.y
    )))
end

function self:StartFadeFromBlack()
    if UserGameSettings.VignetteEnabled == false then
        return
    end

    local VRFade = Lighting:FindFirstChild("VRFade")

    if not VRFade then
        VRFade = Instance.new("ColorCorrectionEffect")
        VRFade.Name = "VRFade"
        VRFade.Parent = Lighting
    end

    VRFade.Brightness = -1
    self.VRFadeResetTimer = 0.1
end

function self:UpdateFadeFromBlack(black: number)
    local VRFade = Lighting:FindFirstChild("VRFade")

    if self.VRFadeResetTimer > 0 then
        self.VRFadeResetTimer = math.max(self.VRFadeResetTimer - black, 0)

        local VRFade = Lighting:FindFirstChild("VRFade")

        if VRFade and VRFade.Brightness < 0 then
            VRFade.Brightness = math.min(VRFade.Brightness + black * 10, 0)
        end
    elseif VRFade then
        VRFade.Brightness = 0
    end
end

function self:StartVREdgeBlur(player)
    if UserGameSettings.VignetteEnabled == false then
        return
    end

    local VRBlurPart = workspace.CurrentCamera:FindFirstChild("VRBlurPart")

    if not VRBlurPart then
        VRBlurPart = Instance.new("Part")
        VRBlurPart.Name = "VRBlurPart"
        VRBlurPart.Parent = workspace.CurrentCamera
        VRBlurPart.CanTouch = false
        VRBlurPart.CanCollide = false
        VRBlurPart.CanQuery = false
        VRBlurPart.Anchored = true
        VRBlurPart.Size = Vector3.new(0.44, 0.47, 1)
        VRBlurPart.Transparency = 1
        VRBlurPart.CastShadow = false
        RunService.RenderStepped:Connect(function(_)
            local UserCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
            local cframe = workspace.CurrentCamera.CFrame * (CFrame.new(UserCFrame.p * workspace.CurrentCamera.HeadScale) * (UserCFrame - UserCFrame.p))

            VRBlurPart.CFrame = cframe * CFrame.Angles(0, 3.141592653589793, 0) + cframe.LookVector * (1.05 * workspace.CurrentCamera.HeadScale)
            VRBlurPart.Size = Vector3.new(0.44, 0.47, 1) * workspace.CurrentCamera.HeadScale
        end)
    end

    local VRBlurScreen = player.PlayerGui:FindFirstChild("VRBlurScreen")
    local VRBlur = if VRBlurScreen then VRBlurScreen:FindFirstChild("VRBlur") else nil

    if not VRBlur then
        if not VRBlurScreen then
            VRBlurScreen = Instance.new("SurfaceGui") or Instance.new("ScreenGui")
        end

        VRBlurScreen.Name = "VRBlurScreen"
        VRBlurScreen.Parent = player.PlayerGui
        VRBlurScreen.Adornee = VRBlurPart
        VRBlur = Instance.new("ImageLabel")
        VRBlur.Name = "VRBlur"
        VRBlur.Parent = VRBlurScreen
        VRBlur.Image = "rbxasset://textures/ui/VR/edgeBlur.png"
        VRBlur.AnchorPoint = Vector2.new(0.5, 0.5)
        VRBlur.Position = UDim2.new(0.5, 0, 0.5, 0)

        local xScale = workspace.CurrentCamera.ViewportSize.X * 2.3 / 512
        local yScale = workspace.CurrentCamera.ViewportSize.Y * 2.3 / 512

        VRBlur.Size = UDim2.fromScale(xScale, yScale)
        VRBlur.BackgroundTransparency = 1
        VRBlur.Active = true
        VRBlur.ScaleType = Enum.ScaleType.Stretch
    end

    VRBlur.Visible = true
    VRBlur.ImageTransparency = 0
    self.VREdgeBlurTimer = 0.14
end

function self:UpdateEdgeBlur(player, p18)
    local VRBlurScreen = player.PlayerGui:FindFirstChild("VRBlurScreen")
    local VRBlur = if VRBlurScreen then VRBlurScreen:FindFirstChild("VRBlur") else nil

    if VRBlur then
        if self.VREdgeBlurTimer > 0 then
            self.VREdgeBlurTimer -= p18

            local VRBlurScreen = player.PlayerGui:FindFirstChild("VRBlurScreen")

            if VRBlurScreen then
                local VRBlur = VRBlurScreen:FindFirstChild("VRBlur")

                if VRBlur then
                    VRBlur.ImageTransparency = 1 - math.clamp(self.VREdgeBlurTimer, 0.01, 0.14) * 7.142857142857142
                end
            end
        else
            VRBlur.Visible = false
        end
    end
end

function self:GetCameraHeight()
    if not self.inFirstPerson then
        return 0.25881904510252074 * self.currentSubjectDistance
    end

    return 0
end

function self:GetSubjectCFrame()
    local SubjectCFrame = BaseCamera.GetSubjectCFrame(self)
    local CurrentCamera = workspace.CurrentCamera
    local lastSubject = CurrentCamera and CurrentCamera.CameraSubject

    if not lastSubject then
        return SubjectCFrame
    end

    if lastSubject:IsA("Humanoid")
        and lastSubject:GetState() == Enum.HumanoidStateType.Dead
        and lastSubject == self.lastSubject then
        SubjectCFrame = self.lastSubjectCFrame
    end

    if SubjectCFrame then
        self.lastSubjectCFrame = SubjectCFrame
    end

    return SubjectCFrame
end

function self:GetSubjectPosition()
    local SubjectPosition = BaseCamera.GetSubjectPosition(self)
    local CurrentCamera = game.Workspace.CurrentCamera
    local lastSubject = CurrentCamera and CurrentCamera.CameraSubject

    if not lastSubject then
        return nil
    end

    if lastSubject:IsA("Humanoid") then
        if lastSubject:GetState() == Enum.HumanoidStateType.Dead and lastSubject == self.lastSubject then
            SubjectPosition = self.lastSubjectPosition
        end
    elseif lastSubject:IsA("VehicleSeat") or lastSubject:GetAttribute("VehicleSeatCam") then
        SubjectPosition = lastSubject.CFrame.p + lastSubject.CFrame:vectorToWorldSpace(Vector3.new(0, 4, 0))
    end

    self.lastSubjectPosition = SubjectPosition

    return SubjectPosition
end

function self:getRotation(p23)
    local rotation = CameraInput.getRotation(p23)

    if UserGameSettings.VRSmoothRotationEnabled then
        if UserCameraInputDt then
            return rotation.X
        end

        return rotation.X * 40 * p23
    end

    if math.abs(rotation.X) > 0.03 then
        if self.stepRotateTimeout > 0 then
            self.stepRotateTimeout -= p23
        end

        if self.stepRotateTimeout <= 0 then
            local v3 = (if rotation.X < 0 then -1 else 1) * 0.5235987755982988

            self:StartFadeFromBlack()
            self.stepRotateTimeout = 0.25

            return v3
        end
    elseif math.abs(rotation.X) < 0.02 then
        self.stepRotateTimeout = 0
    end

    return 0
end

return self
