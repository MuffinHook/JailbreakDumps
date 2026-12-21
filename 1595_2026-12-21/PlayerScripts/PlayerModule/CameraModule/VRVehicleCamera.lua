local ok, result = pcall(function()
    return UserSettings():IsUserFeatureEnabled("UserVRVehicleCamera2")
end)
local v1 = ok and result
local t1 = { 0, 30 }
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local VRBaseCamera = require(script.Parent:WaitForChild("VRBaseCamera"))
local CameraInput = require(script.Parent:WaitForChild("CameraInput"))
local CameraUtils = require(script.Parent:WaitForChild("CameraUtils"))
require(script.Parent:WaitForChild("VehicleCamera"))
local VehicleCameraCore = require(script.Parent.VehicleCamera:FindFirstChild("VehicleCameraCore"))
local VehicleCameraConfig = require(script.Parent.VehicleCamera:FindFirstChild("VehicleCameraConfig"))
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VRService = game:GetService("VRService")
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
local self = setmetatable({}, VRBaseCamera)

self.__index = self

function self.new()
    local v2 = setmetatable(VRBaseCamera.new(), self)

    v2:Reset()
    RunService.Stepped:Connect(function(_, dt)
        n1 = dt
    end)

    return v2
end

function self:Reset()
    self.vehicleCameraCore = VehicleCameraCore.new(self:GetSubjectCFrame())

    if v1 then
        self.pitchSpring = Spring.new(0, 0)
    else
        self.pitchSpring = Spring.new(0, -math.rad(VehicleCameraConfig.pitchBaseAngle))
    end

    self.yawSpring = Spring.new(0, 0)

    if v1 then
        self.lastPanTick = 0
        self.currentDriftAngle = 0
        self.needsReset = true
    end

    local CurrentCamera = workspace.CurrentCamera
    local instance = CurrentCamera and CurrentCamera.CameraSubject

    assert(CurrentCamera, "VRVehicleCamera initialization error")
    assert(instance)
    assert(instance:IsA("VehicleSeat") or instance:GetAttribute("VehicleSeatCam"))

    local ConnectedParts = instance:GetConnectedParts(true)
    local v3, v4 = CameraUtils.getLooseBoundingSphere(ConnectedParts)

    self.assemblyRadius = math.max(v4, 5)
    self.assemblyOffset = instance.CFrame:Inverse() * v3
    self.gamepadZoomLevels = {}

    for _, value in t1 do
        table.insert(self.gamepadZoomLevels, value * self.headScale * self.assemblyRadius / 10)
    end

    self.lastCameraFocus = nil
    self:SetCameraToSubjectDistance(self.gamepadZoomLevels[#self.gamepadZoomLevels])
end

function self:_StepRotation(p8, p9)
    local yawSpring = self.yawSpring
    local pitchSpring = self.pitchSpring
    local v5 = -self:getRotation(p8)

    yawSpring.pos = sanitizeAngle(yawSpring.pos + v5)
    pitchSpring.pos = sanitizeAngle((math.clamp(pitchSpring.pos, -1.3962634015954636, 1.3962634015954636)))

    if CameraInput.getRotationActivated() then
        self.lastPanTick = os.clock()
    end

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

        if math.abs((sanitizeAngle(0 - pitchSpring.pos))) <= v6 then
            pitchSpring.goal = pitchSpring.pos
        else
            pitchSpring.goal = 0
        end
    else
        yawSpring.freq = 0
        yawSpring.vel = 0
        pitchSpring.freq = 0
        pitchSpring.vel = 0
        pitchSpring.goal = 0
    end

    return CFrame.fromEulerAnglesYXZ(pitchSpring:step(p8), yawSpring:step(p8), 0)
end

function self:_GetThirdPersonLocalOffset()
    return self.assemblyOffset + Vector3.new(0, self.assemblyRadius * VehicleCameraConfig.verticalCenterOffset, 0)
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
    if not v1 then
        return self:UpdateComfortCamera()
    end

    local v7 = n1

    n1 = 0
    self:UpdateFadeFromBlack(v7)
    self:UpdateEdgeBlur(LocalPlayer, v7)

    if VRService.ThirdPersonFollowCamEnabled then
        local v9, v10 = self:UpdateStepRotation(v7)

        return v9, v10
    end

    local v8, v11 = self:UpdateComfortCamera(v7)

    return v8, v11
end

function self:addDrift(start, vrFocus)
    local function NormalizeAngle(angle)
        angle = (angle + 12.566370614359172) % 6.283185307179586

        if angle > 3.141592653589793 then
            angle -= 6.283185307179586
        end

        return angle
    end

    local CurrentCamera = workspace.CurrentCamera
    local CameraToSubjectDistance = self:GetCameraToSubjectDistance()
    local SubjectVelocity = self:GetSubjectVelocity()
    local SubjectCFrame = self:GetSubjectCFrame()
    require(LocalPlayer:WaitForChild("PlayerScripts").PlayerModule:WaitForChild("ControlModule"))

    if SubjectVelocity.Magnitude > 0.1 then
        local UserCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
        local v12 = UserCFrame.Rotation + UserCFrame.Position * CurrentCamera.HeadScale
        local cframe = CurrentCamera.CFrame * v12
        local _, ry = cframe:ToEulerAnglesYXZ()
        local _, ry2 = SubjectCFrame:ToEulerAnglesYXZ()
        local v13 = (ry - self.currentDriftAngle + 12.566370614359172) % 6.283185307179586

        if v13 > 3.141592653589793 then
            v13 -= 6.283185307179586
        end

        local v14 = (ry2 - self.currentDriftAngle + 12.566370614359172) % 6.283185307179586

        if v14 > 3.141592653589793 then
            v14 -= 6.283185307179586
        end

        local v15 = math.min(v14, v13)
        local v16 = math.max(v14, v13)
        local n2 = 0

        if v15 > 0 then
            n2 = v15
        elseif v16 < 0 then
            n2 = v16
        end

        self.currentDriftAngle = n2 + self.currentDriftAngle

        local LookVector = CFrame.fromEulerAnglesYXZ(0, self.currentDriftAngle, 0).LookVector
        local v17 = Vector3.new(LookVector.X, 0, LookVector.Z).Unit * CameraToSubjectDistance
        local v18 = vrFocus.Position - v17
        local goal = CFrame.new(CurrentCamera.CFrame.Position + v18 - cframe.Position) * CurrentCamera.CFrame.Rotation

        start = start:Lerp(goal, 0.01)
    end

    return start, vrFocus
end

function self:UpdateRotationCamera(p15)
    local CurrentCamera = workspace.CurrentCamera
    local instance = CurrentCamera and CurrentCamera.CameraSubject
    local vehicleCameraCore = self.vehicleCameraCore

    assert(CurrentCamera)
    assert(instance)
    assert(instance:IsA("VehicleSeat") or instance:GetAttribute("VehicleSeatCam"))

    local SubjectCFrame = self:GetSubjectCFrame()
    local SubjectVelocity = self:GetSubjectVelocity()
    local SubjectRotVelocity = self:GetSubjectRotVelocity()
    local v19 = math.abs((SubjectVelocity:Dot(SubjectCFrame.ZVector)))
    local v20 = math.abs((SubjectCFrame.YVector:Dot(SubjectRotVelocity)))
    local v21 = math.abs((SubjectCFrame.XVector:Dot(SubjectRotVelocity)))
    local CameraToSubjectDistance = self:GetCameraToSubjectDistance()
    local alpha = mapClamp(CameraToSubjectDistance, 0.5, self.assemblyRadius, 1, 0)
    local v22 = self:_GetThirdPersonLocalOffset():Lerp(self:_GetFirstPersonLocalOffset(SubjectCFrame), alpha)

    vehicleCameraCore:setTransform(SubjectCFrame)

    local v23 = vehicleCameraCore:step(p15, v21, v20, alpha)
    local v24 = self:_StepRotation(p15, v19)
    local v25 = self:GetVRFocus(SubjectCFrame * v22, p15) * v23 * v24
    local v26 = v25 * CFrame.new(0, 0, CameraToSubjectDistance)

    if SubjectVelocity.Magnitude > 0.1 then
        self:StartVREdgeBlur(LocalPlayer)
    end

    return v26, v25
end

function self:UpdateStepRotation(p17)
    local CurrentCamera = workspace.CurrentCamera
    local lastSubjectCFrame = self.lastSubjectCFrame
    local SubjectCFrame = self:GetSubjectCFrame()
    local SubjectVelocity = self:GetSubjectVelocity()
    local CameraToSubjectDistance = self:GetCameraToSubjectDistance()
    local alpha = mapClamp(CameraToSubjectDistance, 0.5, self.assemblyRadius, 1, 0)
    local v27 = self:_GetThirdPersonLocalOffset():Lerp(self:_GetFirstPersonLocalOffset(SubjectCFrame), alpha)
    local v28 = SubjectCFrame * v27
    local VRFocus = self:GetVRFocus(v28, p17)
    local start = VRFocus:ToWorldSpace(self:GetVRFocus(lastSubjectCFrame * v27, p17):ToObjectSpace(CurrentCamera.CFrame))
    local v29, v32 = self:addDrift(start, VRFocus)
    local v30 = v29
    local v31 = v32
    local rotation = self:getRotation(p17)

    if math.abs(rotation) > 0 then
        local v33 = v31:ToObjectSpace(v30)
        local v34 = v31 * CFrame.Angles(0, -rotation, 0) * v33

        if not UserGameSettings.VRSmoothRotationEnabled then
            local UserCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
            local v35 = UserCFrame.Rotation + UserCFrame.Position * CurrentCamera.HeadScale
            local cframe = v31 * SubjectCFrame.Rotation
            local v36 = cframe:ToObjectSpace(v30 * v35)
            local angle = math.acos((Vector3.new(v36.X, 0, v36.Z).Unit:Dot(Vector3.new(0, 0, 1))))
            local v37 = cframe:ToObjectSpace(v34 * v35)

            if math.acos((Vector3.new(v37.X, 0, v37.Z).Unit:Dot(Vector3.new(0, 0, 1)))) < angle then
                if rotation < 0 then
                    angle *= -1
                end

                v34 = v31 * CFrame.Angles(0, -angle, 0) * v33
            end
        end

        v30 = v34
    end

    if SubjectVelocity.Magnitude > 0.1 then
        self:StartVREdgeBlur(LocalPlayer)
    end

    if self.needsReset then
        self.needsReset = false
        VRService:RecenterUserHeadCFrame()
        self:StartFadeFromBlack()
        self:ResetZoom()
    end

    if self.recentered then
        v31 *= SubjectCFrame.Rotation
        v30 = v31 * CFrame.new(0, 0, CameraToSubjectDistance)
        self.recentered = false
    end

    return v30, v30 * CFrame.new(0, 0, -CameraToSubjectDistance)
end

function self:UpdateComfortCamera(p19)
    local CurrentCamera = workspace.CurrentCamera
    local instance = CurrentCamera and CurrentCamera.CameraSubject
    local vehicleCameraCore = self.vehicleCameraCore

    assert(CurrentCamera)
    assert(instance)
    assert(instance:IsA("VehicleSeat") or instance:GetAttribute("VehicleSeatCam"))

    if not v1 then
        p19 = n1
        n1 = 0
    end

    local SubjectCFrame = self:GetSubjectCFrame()
    local SubjectVelocity = self:GetSubjectVelocity()
    local SubjectRotVelocity = self:GetSubjectRotVelocity()
    math.abs((SubjectVelocity:Dot(SubjectCFrame.ZVector)))
    local v38 = math.abs((SubjectCFrame.YVector:Dot(SubjectRotVelocity)))
    local v39 = math.abs((SubjectCFrame.XVector:Dot(SubjectRotVelocity)))
    local v40 = self:StepZoom()
    local alpha = mapClamp(v40, 0.5, self.assemblyRadius, 1, 0)
    local v41 = self:_GetThirdPersonLocalOffset():Lerp(self:_GetFirstPersonLocalOffset(SubjectCFrame), alpha)

    vehicleCameraCore:setTransform(SubjectCFrame)

    local cframe = vehicleCameraCore:step(p19, v39, v38, alpha)

    if not v1 then
        self:UpdateFadeFromBlack(p19)
    end

    local v42 = self:IsInFirstPerson()
    local v43, lastCameraFocus

    if not v42 then
        lastCameraFocus = CFrame.new(SubjectCFrame * v41) * cframe
        v43 = lastCameraFocus * CFrame.new(0, 0, v40)

        if not self.lastCameraFocus then
            self.lastCameraFocus = lastCameraFocus
            self.needsReset = true
        end

        local Unit = lastCameraFocus.Position - CurrentCamera.CFrame.Position
        local magnitude = Unit.magnitude

        Unit = Unit.Unit

        if Unit:Dot(CurrentCamera.CFrame.LookVector) > 0.56 and magnitude < 200 and not self.needsReset then
            lastCameraFocus = self.lastCameraFocus

            local p = lastCameraFocus.p
            local CameraLookVector = self:GetCameraLookVector()
            local direction = Vector3.new(CameraLookVector.X, 0, CameraLookVector.Z).Unit
            local NewLookVector = self:CalculateNewLookVectorFromArg(direction, Vector2.new(0, 0))

            v43 = CFrame.new(p - v40 * NewLookVector, p)
        else
            self.lastCameraFocus = self:GetVRFocus(SubjectCFrame.Position, p19)
            self.needsReset = false
            self:StartFadeFromBlack()
            self:ResetZoom()
        end

        if not v1 then
            self:UpdateEdgeBlur(LocalPlayer, p19)

            return v43, lastCameraFocus
        end
    else
        local direction = Vector3.new(cframe.LookVector.X, 0, cframe.LookVector.Z).Unit
        local cframe2 = CFrame.new(cframe.Position, direction)

        lastCameraFocus = CFrame.new(SubjectCFrame * v41) * cframe2
        v43 = lastCameraFocus * CFrame.new(0, 0, v40)

        if v1 then
            if SubjectVelocity.Magnitude > 0.1 then
                self:StartVREdgeBlur(LocalPlayer)

                return v43, lastCameraFocus
            end
        else
            self:StartVREdgeBlur(LocalPlayer)
        end
    end

    return v43, lastCameraFocus
end

return self
