local LocalPlayer = game:GetService("Players").LocalPlayer
local RunService = game:GetService("RunService")
local CurrentCamera = workspace.CurrentCamera
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RayCast = require(ReplicatedStorage.Module.RayCast)
local Maid = require(ReplicatedStorage.Std.Maid)
local Spring = require(ReplicatedStorage.Std.Spring)
local Math = require(ReplicatedStorage.Module.Math)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)

local function ShortestAngle(p1, p2)
    return (p1 - p2 + 3.141592653589793) % 6.283185307179586 - 3.141592653589793 + p2
end

local function LookAt(position, lastMouseWorldPosition)
    local direction = (lastMouseWorldPosition - position).Unit
    local cross = direction:Cross(Vector3.new(1, 0, 0))
    local cross2 = cross:Cross(direction)

    return CFrame.fromMatrix(position, cross, cross2)
end

local SpotlightConstants = require(script.Parent.SpotlightConstants)
local Spotlight = {}

Spotlight.__index = Spotlight

function Spotlight.new(spotlightMotor)
    assert(spotlightMotor)

    local self = {}

    setmetatable(self, Spotlight)
    self.SpotlightMotor = spotlightMotor
    self.Maid = Maid.new()

    local Attachment = Instance.new("Attachment")

    self.Attachment = Attachment
    Attachment.Parent = self.SpotlightMotor.Part1

    local PointLight = Instance.new("PointLight")

    PointLight.Range = 32
    PointLight.Enabled = false
    PointLight.Parent = self.Attachment
    self.PointLight = PointLight

    local Beam = self.SpotlightMotor.Part0.Parent.Light.Beam

    Beam.Attachment1 = Attachment
    self.Beam = Beam
    self.SpringMouseLocation = Spring.new(Vector3.new(), Vector3.new(), 0.8, 20)
    self.SpringAngles = Spring.new(Vector3.new(), Vector3.new(), 0.8, 20)
    self.LastMouseWorldPosition = nil
    self.LastMouseWorldNormal = nil
    self:SetAngles((Vector3.new()))
    self:SetDistance(0)
    self:SetEnabled(false)
    self.LastUpdateAngleDistance = 0
    self.RemoteEvent = spotlightMotor:WaitForChild("RemoteEvent")

    local OnValue = spotlightMotor:WaitForChild("OnValue")

    self.OnValue = OnValue
    self.Maid:GiveTask(OnValue:GetPropertyChangedSignal("Value"):Connect(function()
        self:SetEnabled(OnValue.Value)
    end))

    local AngleValue = spotlightMotor:WaitForChild("AngleValue")

    self.Maid:GiveTask(AngleValue:GetPropertyChangedSignal("Value"):Connect(function()
        self:SetAngles(AngleValue.Value)
    end))

    local DistanceValue = spotlightMotor:WaitForChild("DistanceValue")

    self.Maid:GiveTask(DistanceValue:GetPropertyChangedSignal("Value"):Connect(function()
        self:SetDistance(DistanceValue.Value)
    end))
    self.PoliceValue = spotlightMotor:WaitForChild("PoliceValue")
    self.IgnoreList = { workspace.Vehicles, LocalPlayer.Character }

    return self
end

function Spotlight.TransformLocalMousePosition(self, position)
    return position
end

function Spotlight.ProjectMouseLocationToWorld(self, p5)
    local ray = CurrentCamera:ViewportPointToRay(p5.x, p5.y)
    local _, position, normal = RayCast.RayIgnoreNonCollideWithIgnoreList(
        ray.Origin,
        ray.Direction,
        999,
        self.IgnoreList
    )

    return self:TransformLocalMousePosition(position), normal
end

function Spotlight.GetMouseLocation(self)
    if InputUtils.isTouch() then
        local ViewportSize = CurrentCamera.ViewportSize

        return (Vector3.new(ViewportSize.X * 0.5, ViewportSize.Y * 0.875, 0))
    end

    return (UserInputService:GetMouseLocation())
end

function Spotlight.SetEnabled(self, enabled)
    if enabled then
        self.Maid.UpdateLoop = RunService.Heartbeat:Connect(function()
            self:Update()
        end)
    else
        self.Maid.UpdateLoop = nil
    end

    self.Beam.Enabled = enabled
    self.PointLight.Enabled = enabled
    self.Beam.Parent.Material = enabled and Enum.Material.Neon or Enum.Material.Plastic
end

function Spotlight.RequestToggle(self)
    if self.OnValue.Value then
        self.RemoteEvent:FireServer(SpotlightConstants.EVENT_DISABLE)
        self:UnhookLocal()
    else
        self.RemoteEvent:FireServer(SpotlightConstants.EVENT_ENABLE)
        self:HookLocal()
    end
end

function Spotlight.HookLocal(self)
    assert(self.Maid.LocalMaid == nil)
    self.Maid.LocalMaid = Maid.new()

    local Part = Instance.new("Part")

    Part.Size = Vector3.new(64, 64, 0.1)
    Part.Anchored = true
    Part.Transparency = 1
    Part.CanCollide = false
    Part.Parent = workspace

    local Decal = Instance.new("Decal")

    Decal.Texture = "rbxassetid://5477999115"
    Decal.Face = Enum.NormalId.Front
    Decal.Transparency = 0.5
    Decal.Parent = Part
    self.FakeCircle = Part
    self.LastMouseWorldPosition, self.LastMouseWorldNormal = self:ProjectMouseLocationToWorld((self:GetMouseLocation()))
    self.Maid.LocalMaid:GiveTask(RunService.Heartbeat:Connect(function()
        self:UpdateMousePosition()
    end))
    self.Maid.LocalMaid:GiveTask(function()
        self.Attachment.Position = Vector3.new()
    end)
    self.Maid.LocalMaid:GiveTask(function()
        self.FakeCircle:Destroy()
        self.FakeCircle = nil
    end)
end

function Spotlight.UnhookLocal(self)
    if self.Maid.LocalMaid ~= nil then
        self.Maid.LocalMaid = nil
    end
end

function Spotlight.SetAngles(self, angles)
    self.SpringAngles:SetTarget(angles)
end

function Spotlight.SetDistance(self, distance)
    self.Distance = distance
end

function Spotlight.UpdateMousePosition(self)
    local isTouch = InputUtils.isTouch()
    local LastMouseWorldPosition, LastMouseWorldNormal

    if isTouch or InputUtils.isGamepad() then
        LastMouseWorldPosition, LastMouseWorldNormal = self:ProjectMouseLocationToWorld((self:GetMouseLocation()))
    elseif UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or not self.LastMouseWorldPosition then
        LastMouseWorldPosition, LastMouseWorldNormal = self:ProjectMouseLocationToWorld((self:GetMouseLocation()))
        self.LastMouseWorldPosition = LastMouseWorldPosition
        self.LastMouseWorldNormal = LastMouseWorldNormal
    else
        LastMouseWorldPosition = self.LastMouseWorldPosition
        LastMouseWorldNormal = self.LastMouseWorldNormal
    end

    local v1 = LastMouseWorldPosition - self.Beam.Attachment0.WorldPosition
    local Magnitude = v1.Magnitude

    if Magnitude > 160 then
        Magnitude = 160

        if self.FakeCircle.Parent ~= nil then
            self.FakeCircle.Parent = nil
        end

        LastMouseWorldPosition = self.Beam.Attachment0.WorldPosition + self.SpotlightMotor.Part1.CFrame.LookVector * 160
    else
        local v2 = v1.Unit * Magnitude + self.Beam.Attachment0.WorldPosition

        self.FakeCircle.CFrame = CFrame.new(v2, v2 + LastMouseWorldNormal)

        if self.FakeCircle.Parent ~= workspace then
            self.FakeCircle.Parent = workspace
        end
    end

    self:SetDistance(Magnitude)

    local rx, ry, rz = self.SpotlightMotor.Part1.CFrame:ToObjectSpace(LookAt(
        self.SpotlightMotor.Part1.Position,
        LastMouseWorldPosition
    )):ToEulerAnglesXYZ()
    local x = self.SpringAngles:Update().x
    local angles = Vector3.new((rx - x + 3.141592653589793) % 6.283185307179586 - 3.141592653589793 + x, ry, rz)

    self:SetAngles(angles)

    local now = tick()

    if now - self.LastUpdateAngleDistance > 0.125 then
        self.LastUpdateAngleDistance = now
        self.RemoteEvent:FireServer(SpotlightConstants.EVENT_UPDATE_ANGLE_DISTANCE, angles, Magnitude)
    end
end

function Spotlight.Update(self)
    local angles = self.SpringAngles:Update()
    local c1 = CFrame.fromEulerAnglesXYZ(angles.X, angles.Y, angles.Z)
    local Distance = self.Distance

    self.SpotlightMotor.C1 = c1

    local _CFrame = self.SpotlightMotor.Part0.CFrame

    self.Attachment.WorldPosition = _CFrame.p + _CFrame.LookVector * (Distance + 4)
    self.Beam.TextureLength = Distance + 4
    self.Beam.Width1 = Distance * 2 / 3

    if self.Maid.LocalMaid == nil and self.PoliceValue.Value then
        local Character = LocalPlayer.Character

        if Character ~= nil then
            local Humanoid = Character:FindFirstChild("Humanoid")

            if Humanoid ~= nil then
                local RootPart = Humanoid.RootPart

                if RootPart ~= nil then
                    local p = _CFrame.p
                    local LookVector = _CFrame.LookVector
                    local v3 = Distance + 4
                    local RootPartPosition = RootPart.Position

                    self.IsLocalInSpotlight = Math.DoesFixedConeIntersectSphere(
                        p,
                        LookVector,
                        v3,
                        0.23561944901923448,
                        RootPartPosition,
                        3
                    )
                end
            end
        end
    end
end

function Spotlight.Destroy(self)
    self.IsLocalInSpotlight = false
    self.Maid:Destroy()
    self.Maid = nil
end

return Spotlight
