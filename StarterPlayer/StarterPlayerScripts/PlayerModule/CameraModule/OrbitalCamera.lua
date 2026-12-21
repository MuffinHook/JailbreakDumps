local _ = {
    InitialDistance = 25,
    MinDistance = 10,
    MaxDistance = 100,
    InitialElevation = 35,
    MinElevation = 35,
    MaxElevation = 35,
    ReferenceAzimuth = -45,
    CWAzimuthTravel = 90,
    CCWAzimuthTravel = 90,
    UseAzimuthLimits = false
}
local CameraUtils = require(script.Parent:WaitForChild("CameraUtils"))
local CameraInput = require(script.Parent:WaitForChild("CameraInput"))
local Players = game:GetService("Players")
local BaseCamera = require(script.Parent:WaitForChild("BaseCamera"))
local self = setmetatable({}, BaseCamera)

self.__index = self

function self.new()
    local v1 = setmetatable(BaseCamera.new(), self)

    v1.lastUpdate = tick()
    v1.changedSignalConnections = {}
    v1.refAzimuthRad = nil
    v1.curAzimuthRad = nil
    v1.minAzimuthAbsoluteRad = nil
    v1.maxAzimuthAbsoluteRad = nil
    v1.useAzimuthLimits = nil
    v1.curElevationRad = nil
    v1.minElevationRad = nil
    v1.maxElevationRad = nil
    v1.curDistance = nil
    v1.minDistance = nil
    v1.maxDistance = nil
    v1.gamepadDollySpeedMultiplier = 1
    v1.lastUserPanCamera = tick()
    v1.externalProperties = {}
    v1.externalProperties.InitialDistance = 25
    v1.externalProperties.MinDistance = 10
    v1.externalProperties.MaxDistance = 100
    v1.externalProperties.InitialElevation = 35
    v1.externalProperties.MinElevation = 35
    v1.externalProperties.MaxElevation = 35
    v1.externalProperties.ReferenceAzimuth = -45
    v1.externalProperties.CWAzimuthTravel = 90
    v1.externalProperties.CCWAzimuthTravel = 90
    v1.externalProperties.UseAzimuthLimits = false
    v1:LoadNumberValueParameters()

    return v1
end

function self:LoadOrCreateNumberValueParameter(name: string, p2, p3)
    local child = script:FindFirstChild(name)

    if child and child:isA(p2) then
        self.externalProperties[name] = child.Value

        if p3 then
            if self.changedSignalConnections[name] then
                self.changedSignalConnections[name]:Disconnect()
            end

            self.changedSignalConnections[name] = child.Changed:Connect(function(externalProperty)
                self.externalProperties[name] = externalProperty
                p3(self)
            end)
        end
    elseif self.externalProperties[name] ~= nil then
        child = Instance.new(p2)
        child.Name = name
        child.Parent = script
        child.Value = self.externalProperties[name]

        if p3 then
            if self.changedSignalConnections[name] then
                self.changedSignalConnections[name]:Disconnect()
            end

            self.changedSignalConnections[name] = child.Changed:Connect(function(externalProperty)
                self.externalProperties[name] = externalProperty
                p3(self)
            end)
        end
    end
end

function self:SetAndBoundsCheckAzimuthValues()
    self.minAzimuthAbsoluteRad = math.rad(self.externalProperties.ReferenceAzimuth) - math.abs((math.rad(self.externalProperties.CWAzimuthTravel)))
    self.maxAzimuthAbsoluteRad = math.rad(self.externalProperties.ReferenceAzimuth) + math.abs((math.rad(self.externalProperties.CCWAzimuthTravel)))
    self.useAzimuthLimits = self.externalProperties.UseAzimuthLimits

    if self.useAzimuthLimits then
        self.curAzimuthRad = math.max(self.curAzimuthRad, self.minAzimuthAbsoluteRad)
        self.curAzimuthRad = math.min(self.curAzimuthRad, self.maxAzimuthAbsoluteRad)
    end
end

function self:SetAndBoundsCheckElevationValues()
    local v2 = math.max(self.externalProperties.MinElevation, -80)
    local v3 = math.min(self.externalProperties.MaxElevation, 80)

    self.minElevationRad = math.rad((math.min(v2, v3)))
    self.maxElevationRad = math.rad((math.max(v2, v3)))
    self.curElevationRad = math.max(self.curElevationRad, self.minElevationRad)
    self.curElevationRad = math.min(self.curElevationRad, self.maxElevationRad)
end

function self:SetAndBoundsCheckDistanceValues()
    self.minDistance = self.externalProperties.MinDistance
    self.maxDistance = self.externalProperties.MaxDistance
    self.curDistance = math.max(self.curDistance, self.minDistance)
    self.curDistance = math.min(self.curDistance, self.maxDistance)
end

function self:LoadNumberValueParameters()
    self:LoadOrCreateNumberValueParameter("InitialElevation", "NumberValue", nil)
    self:LoadOrCreateNumberValueParameter("InitialDistance", "NumberValue", nil)
    self:LoadOrCreateNumberValueParameter("ReferenceAzimuth", "NumberValue", self.SetAndBoundsCheckAzimuthValue)
    self:LoadOrCreateNumberValueParameter("CWAzimuthTravel", "NumberValue", self.SetAndBoundsCheckAzimuthValues)
    self:LoadOrCreateNumberValueParameter("CCWAzimuthTravel", "NumberValue", self.SetAndBoundsCheckAzimuthValues)
    self:LoadOrCreateNumberValueParameter("MinElevation", "NumberValue", self.SetAndBoundsCheckElevationValues)
    self:LoadOrCreateNumberValueParameter("MaxElevation", "NumberValue", self.SetAndBoundsCheckElevationValues)
    self:LoadOrCreateNumberValueParameter("MinDistance", "NumberValue", self.SetAndBoundsCheckDistanceValues)
    self:LoadOrCreateNumberValueParameter("MaxDistance", "NumberValue", self.SetAndBoundsCheckDistanceValues)
    self:LoadOrCreateNumberValueParameter("UseAzimuthLimits", "BoolValue", self.SetAndBoundsCheckAzimuthValues)
    self.curAzimuthRad = math.rad(self.externalProperties.ReferenceAzimuth)
    self.curElevationRad = math.rad(self.externalProperties.InitialElevation)
    self.curDistance = self.externalProperties.InitialDistance
    self:SetAndBoundsCheckAzimuthValues()
    self:SetAndBoundsCheckElevationValues()
    self:SetAndBoundsCheckDistanceValues()
end

function self.GetModuleName(_)
    return "OrbitalCamera"
end

function self:SetInitialOrientation(p10)
    if not p10 or not p10.RootPart then
        warn("OrbitalCamera could not set initial orientation due to missing humanoid")

        return
    end

    assert(p10.RootPart, "")

    local direction = (p10.RootPart.CFrame.LookVector - Vector3.new(0, 0.23, 0)).Unit
    local AngleBetweenXZVectors = CameraUtils.GetAngleBetweenXZVectors(direction, self:GetCameraLookVector())
    local v4 = math.asin(self:GetCameraLookVector().Y) - math.asin(direction.Y)

    if not CameraUtils.IsFinite(AngleBetweenXZVectors) then
    end

    if not CameraUtils.IsFinite(v4) then
    end
end

function self:GetCameraToSubjectDistance()
    return self.curDistance
end

function self:SetCameraToSubjectDistance(currentSubjectDistance)
    if Players.LocalPlayer then
        self.currentSubjectDistance = math.clamp(currentSubjectDistance, self.minDistance, self.maxDistance)
        self.currentSubjectDistance = math.max(self.currentSubjectDistance, self.FIRST_PERSON_DISTANCE_THRESHOLD)
    end

    self.inFirstPerson = false
    self:UpdateMouseBehavior()

    return self.currentSubjectDistance
end

function self:CalculateNewLookVector(p14: vector, p15: Vector2)
    local v5 = p14 or self:GetCameraLookVector()
    local angle = math.asin(v5.Y)
    local y = math.clamp(p15.Y, angle - 1.3962634015954636, angle - -1.3962634015954636)
    local vector2 = Vector2.new(p15.X, y)
    local cframe = CFrame.new(Vector3.new(0, 0, 0), v5)

    return (CFrame.Angles(0, -vector2.X, 0) * cframe * CFrame.Angles(-vector2.Y, 0, 0)).LookVector
end

function self:Update(p17: number)
    local now = tick()
    local dt = now - self.lastUpdate
    local v6 = CameraInput.getRotation() ~= Vector2.new()
    local CurrentCamera = workspace.CurrentCamera
    local _CFrame = CurrentCamera.CFrame
    local Focus = CurrentCamera.Focus
    local LocalPlayer = Players.LocalPlayer
    local instance = CurrentCamera and CurrentCamera.CameraSubject
    local v7 = instance and (instance:IsA("VehicleSeat") or instance:GetAttribute("VehicleSeatCam"))
    local v8 = instance and instance:IsA("SkateboardPlatform")

    if self.lastUpdate == nil or dt > 1 then
        self.lastCameraTransform = nil
    end

    if v6 then
        self.lastUserPanCamera = tick()
    end

    local SubjectPosition = self:GetSubjectPosition()

    if SubjectPosition and LocalPlayer and CurrentCamera then
        if self.gamepadDollySpeedMultiplier ~= 1 then
            self:SetCameraToSubjectDistance(self.currentSubjectDistance * self.gamepadDollySpeedMultiplier)
        end

        Focus = CFrame.new(SubjectPosition)

        local rotation = CameraInput.getRotation(p17)

        self.curAzimuthRad -= rotation.X

        if self.useAzimuthLimits then
            self.curAzimuthRad = math.clamp(self.curAzimuthRad, self.minAzimuthAbsoluteRad, self.maxAzimuthAbsoluteRad)
        else
            self.curAzimuthRad = self.curAzimuthRad ~= 0
                and math.sign(self.curAzimuthRad) * (math.abs(self.curAzimuthRad) % 6.283185307179586)
                or 0
        end

        self.curElevationRad = math.clamp(self.curElevationRad + rotation.Y, self.minElevationRad, self.maxElevationRad)

        local v9 = SubjectPosition + self.currentSubjectDistance * (CFrame.fromEulerAnglesYXZ(
            -self.curElevationRad,
            self.curAzimuthRad,
            0
        ) * Vector3.new(0, 0, 1))

        _CFrame = CFrame.new(v9, SubjectPosition)
        self.lastCameraTransform = _CFrame
        self.lastCameraFocus = Focus

        if (v7 or v8) and instance:IsA("BasePart") then
            self.lastSubjectCFrame = instance.CFrame
        else
            self.lastSubjectCFrame = nil
        end
    end

    self.lastUpdate = now

    return _CFrame, Focus
end

return self
