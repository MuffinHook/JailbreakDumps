Vector2.new(0, 0)
local n1 = 0
local DisableAutoRotate = script.Parent:WaitForChild("DisableAutoRotate")
local cframe = CFrame.fromOrientation(-0.2617993877991494, 0, 0)
local CommonUtils = script.Parent.Parent:WaitForChild("CommonUtils")
local FlagUtil = require(CommonUtils:WaitForChild("FlagUtil"))
local UserFixCameraOffsetJitter2 = FlagUtil.getUserFlag("UserFixCameraOffsetJitter2")
local UserCameraInputDt = FlagUtil.getUserFlag("UserCameraInputDt")
local Players = game:GetService("Players")
local CameraInput = require(script.Parent:WaitForChild("CameraInput"))
local CameraUtils = require(script.Parent:WaitForChild("CameraUtils"))
local BaseCamera = require(script.Parent:WaitForChild("BaseCamera"))
local self = setmetatable({}, BaseCamera)

self.__index = self

function self.new()
    local v1 = setmetatable(BaseCamera.new(), self)

    v1.isFollowCamera = false
    v1.isCameraToggle = false
    v1.lastUpdate = tick()
    v1.cameraToggleSpring = CameraUtils.Spring.new(5, 0)

    return v1
end

function self:GetCameraToggleOffset(p2: number)
    if not self.isCameraToggle then
        return Vector3.new()
    end

    local currentSubjectDistance = self.currentSubjectDistance

    if CameraInput.getTogglePan() then
        self.cameraToggleSpring.goal = math.clamp(
            CameraUtils.map(currentSubjectDistance, 0.5, self.FIRST_PERSON_DISTANCE_THRESHOLD, 0, 1),
            0,
            1
        )
    else
        self.cameraToggleSpring.goal = 0
    end

    local v2 = math.clamp(CameraUtils.map(currentSubjectDistance, 0.5, 64, 0, 1), 0, 1) + 1

    return (Vector3.new(0, self.cameraToggleSpring:step(p2) * v2, 0))
end

function self:SetCameraMovementMode(computerCameraMovementMode)
    BaseCamera.SetCameraMovementMode(self, computerCameraMovementMode)
    self.isFollowCamera = computerCameraMovementMode == Enum.ComputerCameraMovementMode.Follow
    self.isCameraToggle = computerCameraMovementMode == Enum.ComputerCameraMovementMode.CameraToggle
end

local function spherecastCollidable(position: vector, p4: number, direction: vector, length: number, raycastParams)
    assert(position, "missing position")
    assert(direction.Magnitude - 1 <= 0.001, "direction is not unit length")
    assert(length > 0, "length is not non zero")

    if not raycastParams then
        raycastParams = RaycastParams.new()
    end

    if not raycastParams then
        return
    end

    local FilterDescendantsInstances = raycastParams.FilterDescendantsInstances
    local n2 = 0
    local raycastResult

    while length >= 0.001 and n2 <= 10 do
        raycastResult = workspace:Spherecast(position, p4, direction * length, raycastParams)

        if not raycastResult or raycastResult.Instance.CanCollide and raycastResult.Instance.Transparency < 0.99 then
            break
        end

        length -= (position - raycastResult.Position).Magnitude
        position = raycastResult.Position
        table.insert(FilterDescendantsInstances, raycastResult.Instance)
        raycastParams.FilterDescendantsInstances = FilterDescendantsInstances
        n2 += 1
    end

    return raycastResult
end

function self:Update(p6)
    local now = tick()
    local v3 = now - self.lastUpdate

    if UserCameraInputDt then
        v3 = p6
    end

    local CurrentCamera = workspace.CurrentCamera
    local _CFrame = CurrentCamera.CFrame
    local Focus = CurrentCamera.Focus
    local lookVector

    if self.resetCameraAngle then
        local HumanoidRootPart = self:GetHumanoidRootPart()

        lookVector = if HumanoidRootPart then (HumanoidRootPart.CFrame * cframe).lookVector else cframe.lookVector
        self.resetCameraAngle = false
    end

    local LocalPlayer = Players.LocalPlayer
    local Humanoid = self:GetHumanoid()
    local CameraSubject = CurrentCamera.CameraSubject
    local v4 = CameraSubject and (CameraSubject:IsA("VehicleSeat") or CameraSubject:GetAttribute("VehicleSeatCam"))
    local v5 = CameraSubject and CameraSubject:IsA("SkateboardPlatform")
    local v6 = Humanoid and Humanoid:GetState() == Enum.HumanoidStateType.Climbing

    if self.lastUpdate == nil or v3 > 1 then
        self.lastCameraTransform = nil
    end

    local rotation = CameraInput.getRotation(v3)

    self:StepZoom()

    local CameraHeight = self:GetCameraHeight()

    if rotation ~= Vector2.new() or DisableAutoRotate.Value then
        n1 = 0
        self.lastUserPanCamera = tick()
    end

    local v7 = now - self.lastUserPanCamera < 2
    local SubjectPosition = self:GetSubjectPosition()

    if SubjectPosition and LocalPlayer and CurrentCamera then
        local CameraToSubjectDistance = self:GetCameraToSubjectDistance()

        if CameraToSubjectDistance < 0.5 then
            CameraToSubjectDistance = 0.5
        end

        if self:GetIsMouseLocked() and not self:IsInFirstPerson() then
            local NewLookCFrame = self:CalculateNewLookCFrameFromArg(lookVector, rotation)
            local MouseLockOffset = self:GetMouseLockOffset()

            if UserFixCameraOffsetJitter2 and Humanoid then
                MouseLockOffset += Humanoid.CameraOffset
            end

            local v9 = MouseLockOffset.X * NewLookCFrame.RightVector + MouseLockOffset.Y * NewLookCFrame.UpVector + MouseLockOffset.Z * NewLookCFrame.LookVector

            if CameraUtils.IsFiniteVector3(v9) then
                local raycastParams = RaycastParams.new()

                raycastParams.FilterDescendantsInstances = { LocalPlayer.Character }
                raycastParams.RespectCanCollide = true

                local v10 = spherecastCollidable(SubjectPosition, 0.5, v9.Unit, v9.Magnitude, raycastParams)

                if v10 then
                    SubjectPosition = SubjectPosition + NewLookCFrame:VectorToObjectSpace(v10.Position - SubjectPosition + v10.Normal * 0.5).X * NewLookCFrame.RightVector + MouseLockOffset.Y * NewLookCFrame.UpVector + MouseLockOffset.Z * NewLookCFrame.LookVector
                else
                    SubjectPosition += v9
                end
            end
        elseif rotation == Vector2.new() and self.lastCameraTransform then
            local v11 = self:IsInFirstPerson()

            if (v4 or v5 or self.isFollowCamera and v6) and self.lastUpdate and Humanoid and Humanoid.Torso then
                if v11 then
                    if self.lastSubjectCFrame and (v4 or v5) and CameraSubject:IsA("BasePart") then
                        local x = -CameraUtils.GetAngleBetweenXZVectors(
                            self.lastSubjectCFrame.lookVector,
                            CameraSubject.CFrame.lookVector
                        )

                        if CameraUtils.IsFinite(x) then
                            rotation += Vector2.new(x, 0)
                        end

                        n1 = 0
                    end
                elseif not v7 then
                    local lookVector = Humanoid.Torso.CFrame.lookVector

                    n1 = math.clamp(n1 + 3.839724354387525 * v3, 0, 4.363323129985824)

                    local v12 = math.clamp(n1 * v3, 0, 1)

                    if self:IsInFirstPerson() and (not self.isFollowCamera or not self.isClimbing) then
                        v12 = 1
                    end

                    local AngleBetweenXZVectors = CameraUtils.GetAngleBetweenXZVectors(lookVector, self:GetCameraLookVector())

                    if CameraUtils.IsFinite(AngleBetweenXZVectors) and math.abs(AngleBetweenXZVectors) > 0.0001 then
                        rotation += Vector2.new(AngleBetweenXZVectors * v12, 0)
                    end
                end
            elseif self.isFollowCamera and not v11 and not v7 then
                local v13 = -(self.lastCameraTransform.p - SubjectPosition)
                local AngleBetweenXZVectors = CameraUtils.GetAngleBetweenXZVectors(v13, self:GetCameraLookVector())

                if CameraUtils.IsFinite(AngleBetweenXZVectors)
                    and math.abs(AngleBetweenXZVectors) > 0.0001
                    and math.abs(AngleBetweenXZVectors) > 0.4 * v3 then
                    rotation += Vector2.new(AngleBetweenXZVectors, 0)
                end
            end
        end

        local v8, v14

        if not self.isFollowCamera then
            v14 = CFrame.new(SubjectPosition)

            local p = v14.p
            local NewLookVector = self:CalculateNewLookVectorFromArg(lookVector, rotation)

            v8 = CFrame.new(p - CameraToSubjectDistance * NewLookVector, p)
        else
            local NewLookVector = self:CalculateNewLookVectorFromArg(lookVector, rotation)

            v14 = CFrame.new(SubjectPosition)
            v8 = CFrame.new(v14.p - CameraToSubjectDistance * NewLookVector, v14.p) + Vector3.new(0, CameraHeight, 0)
        end

        local CameraToggleOffset = self:GetCameraToggleOffset(v3)

        Focus = v14 + CameraToggleOffset
        _CFrame = v8 + CameraToggleOffset
        self.lastCameraTransform = _CFrame
        self.lastCameraFocus = Focus

        if (v4 or v5) and CameraSubject:IsA("BasePart") then
            self.lastSubjectCFrame = CameraSubject.CFrame
        else
            self.lastSubjectCFrame = nil
        end
    end

    self.lastUpdate = now

    return _CFrame, Focus
end

return self
