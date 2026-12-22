local Players = game:GetService("Players")
local VRService = game:GetService("VRService")
UserSettings():GetService("UserGameSettings")
require(script.Parent:WaitForChild("CameraInput"))
require(script.Parent:WaitForChild("CameraUtils"))
local VRBaseCamera = require(script.Parent:WaitForChild("VRBaseCamera"))
local self = setmetatable({}, VRBaseCamera)

self.__index = self

function self.new()
    local v1 = setmetatable(VRBaseCamera.new(), self)

    v1.lastUpdate = tick()
    v1.focusOffset = CFrame.new()
    v1:Reset()
    v1.controlModule = require(Players.LocalPlayer:WaitForChild("PlayerScripts").PlayerModule:WaitForChild("ControlModule"))
    v1.savedAutoRotate = true

    return v1
end

function self:Reset()
    self.needsReset = true
    self.needsBlackout = true
    self.motionDetTime = 0
    self.blackOutTimer = 0
    self.lastCameraResetPosition = nil
    VRBaseCamera.Reset(self)
end

function self:Update(p3)
    local CurrentCamera = workspace.CurrentCamera
    local CFrame = CurrentCamera.CFrame
    local Focus = CurrentCamera.Focus
    local LocalPlayer = Players.LocalPlayer
    self:GetHumanoid()

    if self.lastUpdate == nil or p3 > 1 then
        self.lastCameraTransform = nil
    end

    self:UpdateFadeFromBlack(p3)
    self:UpdateEdgeBlur(LocalPlayer, p3)

    local lastSubjectPosition = self.lastSubjectPosition
    local SubjectPosition = self:GetSubjectPosition()

    if self.needsBlackout then
        self:StartFadeFromBlack()
        self.blackOutTimer += math.clamp(p3, 0.0001, 0.1)

        if self.blackOutTimer > 0.1 and game:IsLoaded() then
            self.needsBlackout = false
            self.needsReset = true
        end
    end

    if SubjectPosition and LocalPlayer and CurrentCamera then
        local VRFocus = self:GetVRFocus(SubjectPosition, p3)

        if self:IsInFirstPerson() then
            if VRService.AvatarGestures then
                CFrame, Focus = self:UpdateImmersionCamera(p3, CFrame, VRFocus, lastSubjectPosition, SubjectPosition)
            else
                CFrame, Focus = self:UpdateFirstPersonTransform(
                    p3,
                    CFrame,
                    VRFocus,
                    lastSubjectPosition,
                    SubjectPosition
                )
            end
        elseif VRService.ThirdPersonFollowCamEnabled then
            CFrame, Focus = self:UpdateThirdPersonFollowTransform(
                p3,
                CFrame,
                VRFocus,
                lastSubjectPosition,
                SubjectPosition
            )
        else
            CFrame, Focus = self:UpdateThirdPersonComfortTransform(
                p3,
                CFrame,
                VRFocus,
                lastSubjectPosition,
                SubjectPosition
            )
        end

        self.lastCameraTransform = CFrame
        self.lastCameraFocus = Focus
    end

    self.lastUpdate = tick()

    return CFrame, Focus
end

function self.GetAvatarFeetWorldYValue(_)
    local CameraSubject = workspace.CurrentCamera.CameraSubject

    if not CameraSubject then
        return nil
    end

    if CameraSubject:IsA("Humanoid") and CameraSubject.RootPart then
        local RootPart = CameraSubject.RootPart

        return RootPart.Position.Y - RootPart.Size.Y / 2 - CameraSubject.HipHeight
    end

    return nil
end

function self:UpdateFirstPersonTransform(p6, cframe, vrFocus, lastSubjectPosition, subjectPosition)
    if self.needsReset then
        self:StartFadeFromBlack()
        self.needsReset = false
    end

    local LocalPlayer = Players.LocalPlayer

    if (lastSubjectPosition - subjectPosition).magnitude > 0.01 then
        self:StartVREdgeBlur(LocalPlayer)
    end

    local p = vrFocus.p
    local CameraLookVector = self:GetCameraLookVector()
    local direction = Vector3.new(CameraLookVector.X, 0, CameraLookVector.Z).Unit
    local rotation = self:getRotation(p6)
    local NewLookVector = self:CalculateNewLookVectorFromArg(direction, Vector2.new(rotation, 0))

    cframe = CFrame.new(p - 0.5 * NewLookVector, p)

    return cframe, vrFocus
end

function self:UpdateImmersionCamera(p8, cframe, _, _, subjectPosition)
    local SubjectCFrame = self:GetSubjectCFrame()
    local CurrentCamera = workspace.CurrentCamera
    local Character = Players.LocalPlayer.Character
    local Humanoid = self:GetHumanoid()

    if not Humanoid then
        return CurrentCamera.CFrame, CurrentCamera.Focus
    end

    local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")

    if not HumanoidRootPart then
        return CurrentCamera.CFrame, CurrentCamera.Focus
    end

    self.characterOrientation = HumanoidRootPart:FindFirstChild("CharacterAlignOrientation")

    if not self.characterOrientation then
        local RootAttachment = HumanoidRootPart:FindFirstChild("RootAttachment")

        if not RootAttachment then
            return
        end

        self.characterOrientation = Instance.new("AlignOrientation")
        self.characterOrientation.Name = "CharacterAlignOrientation"
        self.characterOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
        self.characterOrientation.Attachment0 = RootAttachment
        self.characterOrientation.RigidityEnabled = true
        self.characterOrientation.Parent = HumanoidRootPart
    end

    if self.characterOrientation.Enabled == false then
        self.characterOrientation.Enabled = true
    end

    if self.needsReset then
        self.needsReset = false
        self.savedAutoRotate = Humanoid.AutoRotate
        Humanoid.AutoRotate = false

        if self.NoRecenter then
            self.NoRecenter = false
            VRService:RecenterUserHeadCFrame()
        end

        self:StartFadeFromBlack()
        cframe = SubjectCFrame
    elseif Humanoid.Sit then
        cframe = SubjectCFrame

        if (cframe.Position - CurrentCamera.CFrame.Position).Magnitude > 0.01 then
            self:StartVREdgeBlur(Players.LocalPlayer)
        end
    else
        local EstimatedVRTorsoFrame = self.controlModule:GetEstimatedVRTorsoFrame()

        self.characterOrientation.CFrame = CurrentCamera.CFrame * EstimatedVRTorsoFrame

        if self.controlModule.inputMoveVector.Magnitude > 0 then
            self.motionDetTime = 0.1
        end

        if self.controlModule.inputMoveVector.Magnitude > 0 or self.motionDetTime > 0 then
            self.motionDetTime -= p8
            self:StartVREdgeBlur(Players.LocalPlayer)

            local UserCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
            local v2 = UserCFrame.Rotation + UserCFrame.Position * CurrentCamera.HeadScale
            local HumanoidRootPart = Character.HumanoidRootPart
            local v3 = -0.7 * HumanoidRootPart.Size.Y / 2
            local v4 = CurrentCamera.CFrame * v2 * CFrame.new(0, v3, 0)
            local LookVector = HumanoidRootPart.CFrame.LookVector
            local v5 = subjectPosition - (v4 - Vector3.new(LookVector.X, 0, LookVector.Z).Unit * HumanoidRootPart.Size.Y * 0.125).Position + CurrentCamera.CFrame.Position
            local vector = Vector3.new(v5.X, subjectPosition.Y, v5.Z)

            cframe = CurrentCamera.CFrame.Rotation + vector
        else
            cframe = CurrentCamera.CFrame.Rotation + Vector3.new(
                CurrentCamera.CFrame.Position.X,
                subjectPosition.Y,
                CurrentCamera.CFrame.Position.Z
            )
        end

        local rotation = self:getRotation(p8)

        if math.abs(rotation) > 0 then
            local UserCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
            local cframe2 = UserCFrame.Rotation + UserCFrame.Position * CurrentCamera.HeadScale
            local v6 = cframe * cframe2

            cframe = CFrame.new(v6.Position) * CFrame.Angles(0, -math.rad(rotation * 90), 0) * v6.Rotation * cframe2:Inverse()
        end
    end

    return cframe, cframe * CFrame.new(0, 0, -0.5)
end

function self:UpdateThirdPersonComfortTransform(p12, cframe, cframe2, lastSubjectPosition, lastCameraResetPosition)
    local CameraToSubjectDistance = self:GetCameraToSubjectDistance()

    if CameraToSubjectDistance < 0.5 then
        CameraToSubjectDistance = 0.5
    end

    if lastSubjectPosition ~= nil and self.lastCameraFocus ~= nil then
        local v7 = lastSubjectPosition - lastCameraResetPosition
        local MoveVector = self.controlModule:GetMoveVector()
        local v8 = v7.magnitude > 0.01 or MoveVector.magnitude > 0.01

        if v8 then
            self.motionDetTime = 0.1
        end

        self.motionDetTime -= p12

        if self.motionDetTime > 0 then
            v8 = true
        end

        if v8 and not self.needsReset then
            cframe2 = self.lastCameraFocus
            self.VRCameraFocusFrozen = true

            return cframe, cframe2
        end

        local v9 = self.lastCameraResetPosition == nil
            or (lastCameraResetPosition - self.lastCameraResetPosition).Magnitude > 1
        local rotation = self:getRotation(p12)

        if math.abs(rotation) > 0 then
            local v10 = cframe2:ToObjectSpace(cframe)

            cframe = cframe2 * CFrame.Angles(0, -rotation, 0) * v10
        end

        if self.VRCameraFocusFrozen and v9 or self.needsReset then
            VRService:RecenterUserHeadCFrame()
            self.VRCameraFocusFrozen = false
            self.needsReset = false
            self.lastCameraResetPosition = lastCameraResetPosition
            self:ResetZoom()
            self:StartFadeFromBlack()

            local Humanoid = self:GetHumanoid()
            local lookVector = Humanoid.Torso and Humanoid.Torso.CFrame.lookVector or Vector3.new(1, 0, 0)
            local vector = Vector3.new(lookVector.X, 0, lookVector.Z)
            local v11 = cframe2.Position - vector * CameraToSubjectDistance
            local vector2 = Vector3.new(cframe2.Position.X, v11.Y, cframe2.Position.Z)

            cframe = CFrame.new(v11, vector2)
        end
    end

    return cframe, cframe2
end

function self:UpdateThirdPersonFollowTransform(p14, cframe, vrFocus, lastSubjectPosition, subjectPosition)
    local CurrentCamera = workspace.CurrentCamera
    local CameraToSubjectDistance = self:GetCameraToSubjectDistance()
    local VRFocus = self:GetVRFocus(subjectPosition, p14)

    if self.needsReset then
        self.needsReset = false
        VRService:RecenterUserHeadCFrame()
        self:ResetZoom()
        self:StartFadeFromBlack()
    end

    if self.recentered then
        local SubjectCFrame = self:GetSubjectCFrame()

        if not SubjectCFrame then
            return CurrentCamera.CFrame, CurrentCamera.Focus
        end

        cframe = VRFocus * SubjectCFrame.Rotation * CFrame.new(0, 0, CameraToSubjectDistance)
        self.focusOffset = VRFocus:ToObjectSpace(cframe)
        self.recentered = false

        return cframe, VRFocus
    end

    local start = VRFocus:ToWorldSpace(self.focusOffset)
    local v12 = lastSubjectPosition - subjectPosition
    local controlModule = self.controlModule
    local MoveVector = controlModule:GetMoveVector()

    if v12.magnitude > 0.01 or MoveVector.magnitude > 0 then
        local EstimatedVRTorsoFrame = controlModule:GetEstimatedVRTorsoFrame()
        local v13 = EstimatedVRTorsoFrame.Rotation + EstimatedVRTorsoFrame.Position * CurrentCamera.HeadScale
        local cframe2 = CurrentCamera.CFrame * v13
        local LookVector = cframe2.LookVector
        local v14 = Vector3.new(LookVector.X, 0, LookVector.Z).Unit * CameraToSubjectDistance
        local v15 = VRFocus.Position - v14

        cframe = start:Lerp(CFrame.new(CurrentCamera.CFrame.Position + v15 - cframe2.Position) * start.Rotation, 0.01)
    else
        cframe = start
    end

    local rotation = self:getRotation(p14)

    if math.abs(rotation) > 0 then
        local v16 = VRFocus:ToObjectSpace(cframe)

        cframe = VRFocus * CFrame.Angles(0, -rotation, 0) * v16
    end

    self.focusOffset = VRFocus:ToObjectSpace(cframe)
    vrFocus = cframe * CFrame.new(0, 0, -CameraToSubjectDistance)

    if (vrFocus.Position - CurrentCamera.Focus.Position).Magnitude > 0.01 then
        self:StartVREdgeBlur(Players.LocalPlayer)
    end

    return cframe, vrFocus
end

function self:LeaveFirstPerson()
    VRBaseCamera.LeaveFirstPerson(self)
    self.needsReset = true

    if self.VRBlur then
        self.VRBlur.Visible = false
    end

    if self.characterOrientation then
        self.characterOrientation.Enabled = false
    end

    local Humanoid = self:GetHumanoid()

    if Humanoid then
        Humanoid.AutoRotate = self.savedAutoRotate
    end
end

return self
