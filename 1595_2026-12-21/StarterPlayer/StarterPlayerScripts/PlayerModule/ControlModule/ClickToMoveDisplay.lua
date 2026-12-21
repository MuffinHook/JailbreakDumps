local ClickToMoveDisplay = {}
local v1 = "rbxasset://textures/ui/traildot.png"
local v2 = "rbxasset://textures/ui/waypoint.png"
local waypointsAlwaysOnTop = false
local udim2 = UDim2.new(0, 42, 0, 50)
local vector2 = Vector2.new(0, 0.5)
local v3 = Vector2.new(0, 1)
local v4 = Vector2.new(0, 0.5)
local v5 = Vector2.new(0.1, 0.5)
local v6 = Vector2.new(-0.1, 0.5)
local v7 = Vector2.new(1.5, 1.5)
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local function CreateWaypointTemplates()
    local Part = Instance.new("Part")

    Part.Size = Vector3.new(1, 1, 1)
    Part.Anchored = true
    Part.CanCollide = false
    Part.Name = "TrailDot"
    Part.Transparency = 1

    local ImageHandleAdornment = Instance.new("ImageHandleAdornment")

    ImageHandleAdornment.Name = "TrailDotImage"
    ImageHandleAdornment.Size = v7
    ImageHandleAdornment.SizeRelativeOffset = Vector3.new(0, 0, -0.1)
    ImageHandleAdornment.AlwaysOnTop = waypointsAlwaysOnTop
    ImageHandleAdornment.Image = v1
    ImageHandleAdornment.Adornee = Part
    ImageHandleAdornment.Parent = Part

    local Part2 = Instance.new("Part")

    Part2.Size = Vector3.new(2, 2, 2)
    Part2.Anchored = true
    Part2.CanCollide = false
    Part2.Name = "EndWaypoint"
    Part2.Transparency = 1

    local ImageHandleAdornment2 = Instance.new("ImageHandleAdornment")

    ImageHandleAdornment2.Name = "TrailDotImage"
    ImageHandleAdornment2.Size = v7
    ImageHandleAdornment2.SizeRelativeOffset = Vector3.new(0, 0, -0.1)
    ImageHandleAdornment2.AlwaysOnTop = waypointsAlwaysOnTop
    ImageHandleAdornment2.Image = v1
    ImageHandleAdornment2.Adornee = Part2
    ImageHandleAdornment2.Parent = Part2

    local BillboardGui = Instance.new("BillboardGui")

    BillboardGui.Name = "EndWaypointBillboard"
    BillboardGui.Size = udim2
    BillboardGui.LightInfluence = 0
    BillboardGui.SizeOffset = vector2
    BillboardGui.AlwaysOnTop = true
    BillboardGui.Adornee = Part2
    BillboardGui.Parent = Part2

    local ImageLabel = Instance.new("ImageLabel")

    ImageLabel.Image = v2
    ImageLabel.BackgroundTransparency = 1
    ImageLabel.Size = UDim2.new(1, 0, 1, 0)
    ImageLabel.Parent = BillboardGui

    local Part3 = Instance.new("Part")

    Part3.Size = Vector3.new(2, 2, 2)
    Part3.Anchored = true
    Part3.CanCollide = false
    Part3.Name = "FailureWaypoint"
    Part3.Transparency = 1

    local ImageHandleAdornment3 = Instance.new("ImageHandleAdornment")

    ImageHandleAdornment3.Name = "TrailDotImage"
    ImageHandleAdornment3.Size = v7
    ImageHandleAdornment3.SizeRelativeOffset = Vector3.new(0, 0, -0.1)
    ImageHandleAdornment3.AlwaysOnTop = waypointsAlwaysOnTop
    ImageHandleAdornment3.Image = v1
    ImageHandleAdornment3.Adornee = Part3
    ImageHandleAdornment3.Parent = Part3

    local BillboardGui2 = Instance.new("BillboardGui")

    BillboardGui2.Name = "FailureWaypointBillboard"
    BillboardGui2.Size = udim2
    BillboardGui2.LightInfluence = 0
    BillboardGui2.SizeOffset = v4
    BillboardGui2.AlwaysOnTop = true
    BillboardGui2.Adornee = Part3
    BillboardGui2.Parent = Part3

    local Frame = Instance.new("Frame")

    Frame.BackgroundTransparency = 1
    Frame.Size = UDim2.new(0, 0, 0, 0)
    Frame.Position = UDim2.new(0.5, 0, 1, 0)
    Frame.Parent = BillboardGui2

    local ImageLabel2 = Instance.new("ImageLabel")

    ImageLabel2.Image = v2
    ImageLabel2.BackgroundTransparency = 1
    ImageLabel2.Position = UDim2.new(0, -udim2.X.Offset / 2, 0, -udim2.Y.Offset)
    ImageLabel2.Size = udim2
    ImageLabel2.Parent = Frame

    return Part, Part2, Part3
end

local WaypointTemplates, WaypointTemplates2, WaypointTemplates3 = CreateWaypointTemplates()

local function getTrailDotParent()
    local CurrentCamera = Workspace.CurrentCamera
    local ClickToMoveDisplay = CurrentCamera:FindFirstChild("ClickToMoveDisplay")

    if not ClickToMoveDisplay then
        ClickToMoveDisplay = Instance.new("Model")
        ClickToMoveDisplay.Name = "ClickToMoveDisplay"
        ClickToMoveDisplay.Parent = CurrentCamera
    end

    return ClickToMoveDisplay
end

local function placePathWaypoint(clone, p1: vector)
    local hit, position, normal = Workspace:FindPartOnRayWithIgnoreList(Ray.new(
        p1 + Vector3.new(0, 2.5, 0),
        Vector3.new(0, -10, 0)
    ), { Workspace.CurrentCamera, LocalPlayer.Character })

    if hit then
        clone.CFrame = CFrame.new(position, position + normal)

        local CurrentCamera = Workspace.CurrentCamera
        local ClickToMoveDisplay = CurrentCamera:FindFirstChild("ClickToMoveDisplay")

        if not ClickToMoveDisplay then
            ClickToMoveDisplay = Instance.new("Model")
            ClickToMoveDisplay.Name = "ClickToMoveDisplay"
            ClickToMoveDisplay.Parent = CurrentCamera
        end

        clone.Parent = ClickToMoveDisplay
    end
end

local t1 = {}

t1.__index = t1

function t1:Destroy()
    self.DisplayModel:Destroy()
end

function t1.NewDisplayModel(self, p4)
    local clone = WaypointTemplates:Clone()

    placePathWaypoint(clone, p4)

    return clone
end

function t1.new(p5, closestWayPoint)
    local self = setmetatable({}, t1)

    self.DisplayModel = self:NewDisplayModel(p5)
    self.ClosestWayPoint = closestWayPoint

    return self
end

local t2 = {}

t2.__index = t2

function t2:Destroy()
    self.Destroyed = true
    self.Tween:Cancel()
    self.DisplayModel:Destroy()
end

function t2.NewDisplayModel(self, p8)
    local clone = WaypointTemplates2:Clone()

    placePathWaypoint(clone, p8)

    return clone
end

function t2:CreateTween()
    local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, -1, true)
    local tween = TweenService:Create(self.DisplayModel.EndWaypointBillboard, tweenInfo, {
        SizeOffset = v3
    })

    tween:Play()

    return tween
end

function t2:TweenInFrom(p11: vector)
    self.DisplayModel.EndWaypointBillboard.StudsOffset = Vector3.new(0, (p11 - self.DisplayModel.Position).Y, 0)

    local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
    local tween = TweenService:Create(self.DisplayModel.EndWaypointBillboard, tweenInfo, {
        StudsOffset = Vector3.new(0, 0, 0)
    })

    tween:Play()

    return tween
end

function t2.new(p12: vector, closestWayPoint: number?, p13: vector?)
    local self = setmetatable({}, t2)

    self.DisplayModel = self:NewDisplayModel(p12)
    self.Destroyed = false

    if p13 and (p13 - p12).Magnitude > 5 then
        self.Tween = self:TweenInFrom(p13)
        coroutine.wrap(function()
            self.Tween.Completed:Wait()

            if not self.Destroyed then
                self.Tween = self:CreateTween()
            end
        end)()
    else
        self.Tween = self:CreateTween()
    end

    self.ClosestWayPoint = closestWayPoint

    return self
end

local t3 = {}

t3.__index = t3

function t3:Hide()
    self.DisplayModel.Parent = nil
end

function t3:Destroy()
    self.DisplayModel:Destroy()
end

function t3.NewDisplayModel(self, p17)
    local clone = WaypointTemplates3:Clone()

    placePathWaypoint(clone, p17)

    local hit, position, normal = Workspace:FindPartOnRayWithIgnoreList(
        Ray.new(p17 + Vector3.new(0, 2.5, 0), Vector3.new(0, -10, 0)),
        { Workspace.CurrentCamera, LocalPlayer.Character }
    )

    if hit then
        clone.CFrame = CFrame.new(position, position + normal)

        local CurrentCamera = Workspace.CurrentCamera
        local ClickToMoveDisplay = CurrentCamera:FindFirstChild("ClickToMoveDisplay")

        if not ClickToMoveDisplay then
            ClickToMoveDisplay = Instance.new("Model")
            ClickToMoveDisplay.Name = "ClickToMoveDisplay"
            ClickToMoveDisplay.Parent = CurrentCamera
        end

        clone.Parent = ClickToMoveDisplay
    end

    return clone
end

function t3:RunFailureTween()
    wait(0.125)

    local tweenInfo = TweenInfo.new(0.0625, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
    local tween = TweenService:Create(self.DisplayModel.FailureWaypointBillboard, tweenInfo, {
        SizeOffset = v5
    })

    tween:Play()
    TweenService:Create(self.DisplayModel.FailureWaypointBillboard.Frame, tweenInfo, {
        Rotation = 10
    }):Play()
    tween.Completed:wait()

    local tweenInfo2 = TweenInfo.new(0.125, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 3, true)
    local tween2 = TweenService:Create(self.DisplayModel.FailureWaypointBillboard, tweenInfo2, {
        SizeOffset = v6
    })

    tween2:Play()

    local tweenInfo3 = TweenInfo.new(0.125, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 3, true)

    TweenService:Create(self.DisplayModel.FailureWaypointBillboard.Frame.ImageLabel, tweenInfo3, {
        ImageColor3 = Color3.new(0.75, 0.75, 0.75)
    }):Play()
    TweenService:Create(self.DisplayModel.FailureWaypointBillboard.Frame, tweenInfo3, {
        Rotation = -10
    }):Play()
    tween2.Completed:wait()

    local tweenInfo4 = TweenInfo.new(0.0625, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
    local tween3 = TweenService:Create(self.DisplayModel.FailureWaypointBillboard, tweenInfo4, {
        SizeOffset = v4
    })

    tween3:Play()
    TweenService:Create(self.DisplayModel.FailureWaypointBillboard.Frame, tweenInfo4, {
        Rotation = 0
    }):Play()
    tween3.Completed:wait()
    wait(0.125)
end

function t3.new(p19)
    local self = setmetatable({}, t3)

    self.DisplayModel = self:NewDisplayModel(p19)

    return self
end

local Animation = Instance.new("Animation")

Animation.AnimationId = "rbxassetid://2874840706"

local track

local function getFailureAnimationTrack(p20)
    if p20 == nil then
        return track
    end

    track = p20:LoadAnimation(Animation)
    assert(track, "")
    track.Priority = Enum.AnimationPriority.Action
    track.Looped = false

    return track
end

local function findPlayerHumanoid()
    local Character = LocalPlayer.Character

    if Character then
        return Character:FindFirstChildOfClass("Humanoid")
    end
end

local function createTrailDots(p21: table, p22: vector)
    local t4 = {}
    local n2 = 1

    for i = 1, #p21 - 1 do
        local v9 = (p21[i].Position - p21[#p21].Position).Magnitude < 3

        if i % 2 == 0 and not v9 then
            t4[n2] = t1.new(p21[i].Position, i)
            n2 += 1
        end
    end

    table.insert(t4, (t2.new(p21[#p21].Position, #p21, p22)))

    local trailDots = {}
    local n3 = 1

    for i = #t4, 1, -1 do
        trailDots[n3] = t4[i]
        n3 += 1
    end

    return trailDots
end

local function getTrailDotScale(p23: number, p24: Vector2)
    return p24 * (math.clamp(p23 - 10, 0, 90) / 90 * 1.5 + 1)
end

local n1 = 0

function ClickToMoveDisplay.CreatePathDisplay(p25, p26)
    n1 += 1

    local trailDots = createTrailDots(p25, p26)

    local function removePathBeforePoint(pathBeforePoint)
        for i = #trailDots, 1, -1 do
            local trailDot = trailDots[i]

            if not (trailDot.ClosestWayPoint <= pathBeforePoint) then
                break
            end

            trailDot:Destroy()
            trailDots[i] = nil
        end
    end

    local name = "ClickToMoveResizeTrail" .. n1

    local function resizeTrailDots()
        if #trailDots == 0 then
            RunService:UnbindFromRenderStep(name)
        else
            local p = Workspace.CurrentCamera.CFrame.p

            for i = 1, #trailDots do
                local TrailDotImage = trailDots[i].DisplayModel:FindFirstChild("TrailDotImage")

                if TrailDotImage then
                    TrailDotImage.Size = v7 * (math.clamp(
                        (trailDots[i].DisplayModel.Position - p).Magnitude - 10,
                        0,
                        90
                    ) / 90 * 1.5 + 1)
                end
            end
        end
    end

    RunService:BindToRenderStep(name, Enum.RenderPriority.Camera.Value - 1, resizeTrailDots)

    local function removePath()
        removePathBeforePoint(#p25)
    end

    return removePath, removePathBeforePoint
end

local v8

function ClickToMoveDisplay.DisplayFailureWaypoint(p27)
    if v8 then
        v8:Hide()
    end

    local v10 = t3.new(p27)

    v8 = v10
    coroutine.wrap(function()
        v10:RunFailureTween()
        v10:Destroy()
        v10 = nil
    end)()
end

function ClickToMoveDisplay.CreateEndWaypoint(p28)
    return t2.new(p28)
end

function ClickToMoveDisplay.PlayFailureAnimation()
    local Character = LocalPlayer.Character
    local Humanoid = if Character then Character:FindFirstChildOfClass("Humanoid") else nil

    if Humanoid then
        if Humanoid ~= nil then
            track = Humanoid:LoadAnimation(Animation)
            assert(track, "")
            track.Priority = Enum.AnimationPriority.Action
            track.Looped = false
        end

        track:Play()
    end
end

function ClickToMoveDisplay.CancelFailureAnimation()
    if track ~= nil and track.IsPlaying then
        track:Stop()
    end
end

function ClickToMoveDisplay.SetWaypointTexture(waypointTexture)
    v1 = waypointTexture
    WaypointTemplates, WaypointTemplates2, WaypointTemplates3 = CreateWaypointTemplates()
end

function ClickToMoveDisplay.GetWaypointTexture()
    return v1
end

function ClickToMoveDisplay.SetWaypointRadius(waypointRadius)
    v7 = Vector2.new(waypointRadius, waypointRadius)
    WaypointTemplates, WaypointTemplates2, WaypointTemplates3 = CreateWaypointTemplates()
end

function ClickToMoveDisplay.GetWaypointRadius()
    return v7.X
end

function ClickToMoveDisplay.SetEndWaypointTexture(endWaypointTexture)
    v2 = endWaypointTexture
    WaypointTemplates, WaypointTemplates2, WaypointTemplates3 = CreateWaypointTemplates()
end

function ClickToMoveDisplay.GetEndWaypointTexture()
    return v2
end

function ClickToMoveDisplay.SetWaypointsAlwaysOnTop(waypointsAlwaysOnTop2)
    waypointsAlwaysOnTop = waypointsAlwaysOnTop2
    WaypointTemplates, WaypointTemplates2, WaypointTemplates3 = CreateWaypointTemplates()
end

function ClickToMoveDisplay.GetWaypointsAlwaysOnTop()
    return waypointsAlwaysOnTop
end

return ClickToMoveDisplay
