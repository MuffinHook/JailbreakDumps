local t1 = { 0, 15, 30 }
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local BaseCamera = require(script.Parent:WaitForChild("BaseCamera"))
local CameraInput = require(script.Parent:WaitForChild("CameraInput"))
local CameraUtils = require(script.Parent:WaitForChild("CameraUtils"))
require(script.Parent:WaitForChild("ZoomController"))
local VehicleCameraCore = require(script:WaitForChild("VehicleCameraCore"))
local VehicleCameraConfig = require(script:WaitForChild("VehicleCameraConfig"))
local LocalPlayer = Players.LocalPlayer
local Spring = CameraUtils.Spring
local mapClamp = CameraUtils.mapClamp
local sanitizeAngle = CameraUtils.sanitizeAngle

local function pitchVelocity(p1, p2)
    return (math.abs((p2.XVector:Dot(p1))))
end

local function yawVelocity(p3, p4)
    return (math.abs((p4.YVector:Dot(p3))))
end

local n1 = 0.016666666666666666

RunService.Stepped:Connect(function(_, dt)
    n1 = dt
end)

local self = setmetatable({}, BaseCamera)

self.__index = self

function self.new()
    local v1 = setmetatable(BaseCamera.new(), self)

    v1:Reset()

    return v1
end

function self:Reset()
    self.vehicleCameraCore = VehicleCameraCore.new(self:GetSubjectCFrame())
    self.pitchSpring = Spring.new(0, -math.rad(VehicleCameraConfig.pitchBaseAngle))
    self.yawSpring = Spring.new(0, 0)
    self.lastPanTick = 0

    local CurrentCamera = workspace.CurrentCamera
    local instance = CurrentCamera and CurrentCamera.CameraSubject

    assert(CurrentCamera)
    assert(instance)
    assert(instance:IsA("VehicleSeat") or instance:GetAttribute("VehicleSeatCam"))

    local ConnectedParts = instance:GetConnectedParts(true)
    local v2, v3 = CameraUtils.getLooseBoundingSphere(ConnectedParts)

    self.assemblyRadius = math.max(v3, 5)
    self.assemblyOffset = instance.CFrame:Inverse() * v2
    self.gamepadZoomLevels = {}

    for _, value in t1 do
        table.insert(self.gamepadZoomLevels, value * self.assemblyRadius / 10)
    end

    self:SetCameraToSubjectDistance(self.gamepadZoomLevels[#self.gamepadZoomLevels])
end

function self:_StepRotation(p8, p9)
    local yawSpring = self.yawSpring
    local pitchSpring = self.pitchSpring
    local rotation = CameraInput.getRotation(p8, true)
    local v4 = -rotation.X
    local v5 = -rotation.Y

    yawSpring.pos = sanitizeAngle(yawSpring.pos + v4)
    pitchSpring.pos = sanitizeAngle((math.clamp(pitchSpring.pos + v5, -1.3962634015954636, 1.3962634015954636)))

    if CameraInput.getRotationActivated() then
        self.lastPanTick = os.clock()
    end

    local goal = -math.rad(VehicleCameraConfig.pitchBaseAngle)
    local v6 = math.rad(VehicleCameraConfig.pitchDeadzoneAngle)

    if os.clock() - self.lastPanTick > VehicleCameraConfig.autocorrectDelay then
        local freq = mapClamp(
            p9,
            VehicleCameraConfig.autocorrectMinCarSpeed,
            VehicleCameraConfig.autocorrectMaxCarSpeed,
            0,
            VehicleCameraConfig.autocorrectResponse
        )

        yawSpring.freq = freq
        pitchSpring.freq = freq

        if yawSpring.freq < 0.001 then
            yawSpring.vel = 0
        end

        if pitchSpring.freq < 0.001 then
            pitchSpring.vel = 0
        end

        if math.abs((sanitizeAngle(goal - pitchSpring.pos))) <= v6 then
            pitchSpring.goal = pitchSpring.pos
        else
            pitchSpring.goal = goal
        end
    else
        yawSpring.freq = 0
        yawSpring.vel = 0
        pitchSpring.freq = 0
        pitchSpring.vel = 0
        pitchSpring.goal = goal
    end

    return CFrame.fromEulerAnglesYXZ(pitchSpring:step(p8), yawSpring:step(p8), 0)
end

function self._GetThirdPersonLocalOffset(self)
    return Vector3.new(0, 0, 0)
end

function self:_GetFirstPersonLocalOffset(cframe: CFrame)
    local Character = LocalPlayer.Character

    if Character and Character.Parent then
        local Head = Character:FindFirstChild("Head")

        if Head and Head:IsA("BasePart") then
            return cframe:Inverse() * Head.Position
        end
    end

    return self:_GetThirdPersonLocalOffset()
end

function self:Update()
    local CurrentCamera = workspace.CurrentCamera
    local instance = CurrentCamera and CurrentCamera.CameraSubject
    local vehicleCameraCore = self.vehicleCameraCore

    assert(CurrentCamera)
    assert(instance)
    assert(instance:IsA("VehicleSeat") or instance:GetAttribute("VehicleSeatCam"))

    local v7 = n1

    n1 = 0

    local SubjectCFrame = self:GetSubjectCFrame()
    local SubjectVelocity = self:GetSubjectVelocity()
    local SubjectRotVelocity = self:GetSubjectRotVelocity()
    local v8 = math.abs((SubjectVelocity:Dot(SubjectCFrame.ZVector)))
    local v9 = math.abs((SubjectCFrame.YVector:Dot(SubjectRotVelocity)))
    local v10 = math.abs((SubjectCFrame.XVector:Dot(SubjectRotVelocity)))
    local v11 = self:StepZoom()
    local v12 = self:_StepRotation(v7, v8)
    local alpha = mapClamp(v11, 0.5, self.assemblyRadius, 1, 0)
    local v13 = self:_GetThirdPersonLocalOffset():Lerp(self:_GetFirstPersonLocalOffset(SubjectCFrame), alpha)

    vehicleCameraCore:setTransform(SubjectCFrame)

    local v14 = os.clock() - self.lastPanTick < VehicleCameraConfig.autocorrectDelay
    local v15 = vehicleCameraCore:step(v7, v10, v9, alpha, v14)
    local v16 = CFrame.new(SubjectCFrame * v13) * v15 * v12

    return v16 * CFrame.new(0, 0, v11), v16
end

function self.ApplyVRTransform(_)
end

return self
