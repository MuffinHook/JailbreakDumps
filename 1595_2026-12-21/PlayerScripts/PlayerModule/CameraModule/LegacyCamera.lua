Vector2.new()
require(script.Parent:WaitForChild("CameraUtils"))
local CameraInput = require(script.Parent:WaitForChild("CameraInput"))
local Players = game:GetService("Players")
local BaseCamera = require(script.Parent:WaitForChild("BaseCamera"))
local self = setmetatable({}, BaseCamera)

self.__index = self

function self.new()
    local v1 = setmetatable(BaseCamera.new(), self)

    v1.cameraType = Enum.CameraType.Fixed
    v1.lastUpdate = tick()
    v1.lastDistanceToSubject = nil

    return v1
end

function self.GetModuleName(_)
    return "LegacyCamera"
end

function self.SetCameraToSubjectDistance(self, magnitude)
    return BaseCamera.SetCameraToSubjectDistance(self, magnitude)
end

function self:Update(p4: number)
    if not self.cameraType then
        return nil, nil
    end

    local now = tick()
    local dt = now - self.lastUpdate
    local CurrentCamera = workspace.CurrentCamera
    local _CFrame = CurrentCamera.CFrame
    local Focus = CurrentCamera.Focus
    local LocalPlayer = Players.LocalPlayer
    local rotation = CameraInput.getRotation(p4)

    if self.lastUpdate == nil or dt > 1 then
        self.lastDistanceToSubject = nil
    end

    local SubjectPosition = self:GetSubjectPosition()

    if self.cameraType == Enum.CameraType.Fixed then
        if SubjectPosition and LocalPlayer and CurrentCamera then
            local CameraToSubjectDistance = self:GetCameraToSubjectDistance()
            local NewLookVector = self:CalculateNewLookVectorFromArg(nil, rotation)

            Focus = CurrentCamera.Focus
            _CFrame = CFrame.new(
                CurrentCamera.CFrame.p,
                CurrentCamera.CFrame.p + CameraToSubjectDistance * NewLookVector
            )
        end
    elseif self.cameraType == Enum.CameraType.Attach then
        local SubjectCFrame = self:GetSubjectCFrame()
        local v2 = CurrentCamera.CFrame:ToEulerAnglesYXZ()
        local _, ry = SubjectCFrame:ToEulerAnglesYXZ()
        local v3 = math.clamp(v2 - rotation.Y, -1.3962634015954636, 1.3962634015954636)

        Focus = CFrame.new(SubjectCFrame.p) * CFrame.fromEulerAnglesYXZ(v3, ry, 0)
        _CFrame = Focus * CFrame.new(0, 0, self:StepZoom())
    elseif self.cameraType == Enum.CameraType.Watch then
        if SubjectPosition and LocalPlayer and CurrentCamera then
            local unit

            if SubjectPosition == CurrentCamera.CFrame.p then
                warn("Camera cannot watch subject in same position as itself")

                return CurrentCamera.CFrame, CurrentCamera.Focus
            end

            local Humanoid = self:GetHumanoid()

            if Humanoid and Humanoid.RootPart then
                local v4 = SubjectPosition - CurrentCamera.CFrame.p

                unit = v4.unit

                if self.lastDistanceToSubject and self.lastDistanceToSubject == self:GetCameraToSubjectDistance() then
                    local magnitude = v4.magnitude

                    self:SetCameraToSubjectDistance(magnitude)
                end
            end

            local CameraToSubjectDistance = self:GetCameraToSubjectDistance()
            local NewLookVector = self:CalculateNewLookVectorFromArg(unit, rotation)

            Focus = CFrame.new(SubjectPosition)
            _CFrame = CFrame.new(SubjectPosition - CameraToSubjectDistance * NewLookVector, SubjectPosition)
            self.lastDistanceToSubject = CameraToSubjectDistance
        end
    else
        return CurrentCamera.CFrame, CurrentCamera.Focus
    end

    self.lastUpdate = now

    return _CFrame, Focus
end

return self
