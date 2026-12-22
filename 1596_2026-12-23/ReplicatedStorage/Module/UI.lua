local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local CurrentCamera = workspace.CurrentCamera
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local Signal = require(ReplicatedStorage.Std.Signal)
local Raycast = require(ReplicatedStorage.Std.Raycast)
local Octree = require(ReplicatedStorage.Std.Octree)
local ActionButtonKeybindService = require(ReplicatedStorage.GameSettings.ActionButtonKeybindService)
local animation = {
    MakeGroup = function()
        return {
            Running = nil
        }
    end,
    MakeSpec = function()
        return {
            Duration = nil,
            Start = nil,
            End = nil,
            Cancel = nil,
            Update = nil
        }
    end,
    Cancel = function(p1)
        local Running = p1.Running

        if Running then
            Running:Cancel()
            p1.Running = nil
        end
    end
}

function animation.Push(group, running)
    animation.Cancel(group)
    assert(running.Duration)
    assert(running.Start)
    assert(running.End)
    assert(running.Update)

    if not running.Cancel then
        running.Cancel = running.End
    end

    group.Running = running
end

function animation.Update(group, p2)
    local Running = group.Running

    if not Running then
        return
    end

    local now = os.clock()

    if not Running.Started then
        Running.Started = now
        Running:Start()
    end

    local v8 = now - Running.Started

    if Running.Elapsed then
        v8 += Running.Elapsed
    end

    local v9 = v8 / Running.Duration

    if v9 >= 1 then
        v9 = 1
    end

    Running:Update(v9, p2)

    if v9 >= 1 then
        Running:End()
        group.Running = nil
    end
end

local circleAction = {
    onVisibilityChanged = Signal.new()
}
local Group = animation.MakeGroup()
local specs = {}

circleAction.Specs = specs

local vector = Vector3.new()
local octree = Octree.new(Vector3.new(0, 50, 0), 8192, 8, 8)

circleAction.SpecOctree = octree

local t1 = {}
local lastTime = 0

function circleAction.Add(p3, tag)
    assert(tag, "No key found, second param to Add must be nil")
    p3.Tag = tag
    p3.Removed = nil

    if not p3.Enabled then
        p3.Enabled = true
    end

    if not p3.Priority then
        p3.Priority = 1
    end

    table.insert(specs, p3)

    local WorldPosition = p3.WorldPosition
        or p3.Attachment and p3.Attachment.WorldPosition
        or p3.Part and p3.Part.Position
        or vector

    octree:Insert(p3, WorldPosition)

    return function()
        return circleAction.Remove(tag)
    end
end

function circleAction.Remove(tag)
    for i = #specs, 1, -1 do
        local spec = specs[i]

        if spec.Tag == tag then
            spec.Removed = true

            if circleAction.Spec == spec then
                if spec.HideFun then
                    spec:HideFun()
                end

                circleAction.Spec = nil
            end

            octree:Remove(spec)
            table.remove(specs, i)

            return true
        end
    end

    return false
end

local n1 = 1

local function GetCirclePct()
    return n1
end

local function SetCirclePct(circlePct)
    n1 = circlePct

    local Frame = circleAction.Frame
    local Image = Frame.OuterFrame.Left.Image
    local Image2 = Frame.OuterFrame.Right.Image
    local OuterFull = Frame.OuterFrame.OuterFull
    local UIGradient = Image.UIGradient
    local UIGradient2 = Image2.UIGradient
    local rotation = math.clamp(circlePct * 360, 0, 360)

    UIGradient.Rotation = math.clamp(rotation, 180, 360)
    UIGradient2.Rotation = math.clamp(rotation, 0, 180)

    local visible = circlePct < 0.999

    Image.Visible = visible
    Image2.Visible = visible
    OuterFull.Visible = not visible
end

local function SetCircleColor(backgroundColor3)
    local Frame = circleAction.Frame
    local Image = Frame.OuterFrame.Left.Image
    local Image2 = Frame.OuterFrame.Right.Image
    local OuterFull = Frame.OuterFrame.OuterFull

    Image.BackgroundColor3 = backgroundColor3
    Image2.BackgroundColor3 = backgroundColor3
    OuterFull.BackgroundColor3 = backgroundColor3
end

local function SetCircleRadius(circleRadius)
    local Frame = circleAction.Frame

    Frame.OuterFrame.Size = UDim2.new(1, 2 * circleRadius, 1, 2 * circleRadius)
    Frame.OuterFrame.Position = UDim2.new(0, -circleRadius, 0, -circleRadius)
end

local sin = math.sin

local function afSpin_Start()
    n1 = 0

    local Frame = circleAction.Frame
    local Image = Frame.OuterFrame.Left.Image
    local Image2 = Frame.OuterFrame.Right.Image
    local OuterFull = Frame.OuterFrame.OuterFull
    local UIGradient = Image.UIGradient
    local UIGradient2 = Image2.UIGradient

    UIGradient.Rotation = 180
    UIGradient2.Rotation = 0
    Image.Visible = true
    Image2.Visible = true
    OuterFull.Visible = false

    local Frame2 = circleAction.Frame

    Frame2.OuterFrame.Size = UDim2.new(1, 8, 1, 8)
    Frame2.OuterFrame.Position = UDim2.new(0, -4, 0, -4)

    local backgroundColor3 = Color3.fromRGB(214, 214, 214)
    local Frame3 = circleAction.Frame
    local Image3 = Frame3.OuterFrame.Left.Image
    local Image4 = Frame3.OuterFrame.Right.Image
    local OuterFull2 = Frame3.OuterFrame.OuterFull

    Image3.BackgroundColor3 = backgroundColor3
    Image4.BackgroundColor3 = backgroundColor3
    OuterFull2.BackgroundColor3 = backgroundColor3
end

local function afSpin_End()
    n1 = 1

    local Frame = circleAction.Frame
    local Image = Frame.OuterFrame.Left.Image
    local Image2 = Frame.OuterFrame.Right.Image
    local OuterFull = Frame.OuterFrame.OuterFull
    local UIGradient = Image.UIGradient
    local UIGradient2 = Image2.UIGradient

    UIGradient.Rotation = 360
    UIGradient2.Rotation = 180
    Image.Visible = false
    Image2.Visible = false
    OuterFull.Visible = true

    local Frame2 = circleAction.Frame

    Frame2.OuterFrame.Size = UDim2.new(1, 16, 1, 16)
    Frame2.OuterFrame.Position = UDim2.new(0, -8, 0, -8)

    local backgroundColor3 = Color3.fromRGB(214, 214, 214)
    local Frame3 = circleAction.Frame
    local Image3 = Frame3.OuterFrame.Left.Image
    local Image4 = Frame3.OuterFrame.Right.Image
    local OuterFull2 = Frame3.OuterFrame.OuterFull

    Image3.BackgroundColor3 = backgroundColor3
    Image4.BackgroundColor3 = backgroundColor3
    OuterFull2.BackgroundColor3 = backgroundColor3
end

local function afSpin_Update(_, p5, _)
    local v10 = sin(p5) / 0.8414709848078965

    n1 = v10

    local Frame = circleAction.Frame
    local Image = Frame.OuterFrame.Left.Image
    local Image2 = Frame.OuterFrame.Right.Image
    local OuterFull = Frame.OuterFrame.OuterFull
    local UIGradient = Image.UIGradient
    local UIGradient2 = Image2.UIGradient
    local rotation = math.clamp(v10 * 360, 0, 360)

    UIGradient.Rotation = math.clamp(rotation, 180, 360)
    UIGradient2.Rotation = math.clamp(rotation, 0, 180)

    local visible = v10 < 0.999

    Image.Visible = visible
    Image2.Visible = visible
    OuterFull.Visible = not visible

    local v11 = 214 - (1 - v10) * 64
    local backgroundColor3 = Color3.fromRGB(v11, v11, v11)
    local Frame2 = circleAction.Frame
    local Image3 = Frame2.OuterFrame.Left.Image
    local Image4 = Frame2.OuterFrame.Right.Image
    local OuterFull2 = Frame2.OuterFrame.OuterFull

    Image3.BackgroundColor3 = backgroundColor3
    Image4.BackgroundColor3 = backgroundColor3
    OuterFull2.BackgroundColor3 = backgroundColor3

    local v12 = v10 * 4 + 4
    local Frame3 = circleAction.Frame

    Frame3.OuterFrame.Size = UDim2.new(1, 2 * v12, 1, 2 * v12)
    Frame3.OuterFrame.Position = UDim2.new(0, -v12, 0, -v12)
end

local n2 = 1

local function Ease_outBack(p7, p8, p9, p10, p11)
    if not p11 then
        p11 = 1.70158
    end

    p7 = p7 / p10 - 1

    return p9 * (p7 * p7 * ((p11 + 1) * p7 + p11) + 1) + p8
end

local function afPulse_Start()
    local backgroundColor3 = Color3.fromRGB(214, 214, 214)
    local Frame = circleAction.Frame
    local Image = Frame.OuterFrame.Left.Image
    local Image2 = Frame.OuterFrame.Right.Image
    local OuterFull = Frame.OuterFrame.OuterFull

    Image.BackgroundColor3 = backgroundColor3
    Image2.BackgroundColor3 = backgroundColor3
    OuterFull.BackgroundColor3 = backgroundColor3

    local Frame2 = circleAction.Frame

    Frame2.OuterFrame.Size = UDim2.new(1, 0, 1, 0)
    Frame2.OuterFrame.Position = UDim2.new(0, 0, 0, 0)
end

local function afPulse_End()
    n1 = 1

    local Frame = circleAction.Frame
    local Image = Frame.OuterFrame.Left.Image
    local Image2 = Frame.OuterFrame.Right.Image
    local OuterFull = Frame.OuterFrame.OuterFull
    local UIGradient = Image.UIGradient
    local UIGradient2 = Image2.UIGradient

    UIGradient.Rotation = 360
    UIGradient2.Rotation = 180
    Image.Visible = false
    Image2.Visible = false
    OuterFull.Visible = true
    n2 = 1

    local backgroundColor3 = Color3.fromRGB(214, 214, 214)
    local Frame2 = circleAction.Frame
    local Image3 = Frame2.OuterFrame.Left.Image
    local Image4 = Frame2.OuterFrame.Right.Image
    local OuterFull2 = Frame2.OuterFrame.OuterFull

    Image3.BackgroundColor3 = backgroundColor3
    Image4.BackgroundColor3 = backgroundColor3
    OuterFull2.BackgroundColor3 = backgroundColor3

    local Frame3 = circleAction.Frame

    Frame3.OuterFrame.Size = UDim2.new(1, 16, 1, 16)
    Frame3.OuterFrame.Position = UDim2.new(0, -8, 0, -8)
end

local function afPulse_Update(p12, p13, _)
    local v13 = n2 * (1 - p13) + p13

    n1 = v13

    local Frame = circleAction.Frame
    local Image = Frame.OuterFrame.Left.Image
    local Image2 = Frame.OuterFrame.Right.Image
    local OuterFull = Frame.OuterFrame.OuterFull
    local UIGradient = Image.UIGradient
    local UIGradient2 = Image2.UIGradient
    local rotation = math.clamp(v13 * 360, 0, 360)

    UIGradient.Rotation = math.clamp(rotation, 180, 360)
    UIGradient2.Rotation = math.clamp(rotation, 0, 180)

    local visible = v13 < 0.999

    Image.Visible = visible
    Image2.Visible = visible
    OuterFull.Visible = not visible

    local v14 = 6 or 1.70158
    local v15 = p13 / 1 - 1
    local v16 = 8 * (1 * (v15 * v15 * ((v14 + 1) * v15 + v14) + 1) + 0)
    local Frame2 = circleAction.Frame

    Frame2.OuterFrame.Size = UDim2.new(1, 2 * v16, 1, 2 * v16)
    Frame2.OuterFrame.Position = UDim2.new(0, -v16, 0, -v16)

    if p12.Red then
        local v17 = 40 - 40 * p13
        local v18 = 1 - p13
        local backgroundColor3 = Color3.fromRGB(
            214 * v18 + 214 * p13 + v17,
            69 * v18 + 214 * p13 + v17,
            69 * v18 + 214 * p13 + v17
        )
        local Frame = circleAction.Frame
        local Image = Frame.OuterFrame.Left.Image
        local Image2 = Frame.OuterFrame.Right.Image
        local OuterFull = Frame.OuterFrame.OuterFull

        Image.BackgroundColor3 = backgroundColor3
        Image2.BackgroundColor3 = backgroundColor3
        OuterFull.BackgroundColor3 = backgroundColor3
    end
end

function circleAction.NotAllowed()
    local Spec = animation.MakeSpec()

    Spec.Duration = 0.3
    Spec.Start = afPulse_Start
    Spec.End = afPulse_End
    Spec.Update = afPulse_Update
    Spec.Red = true
    animation.Push(Group, Spec)
end

local lastTime2

local function IsMashLocked(spec)
    return spec.Mash and (spec.MashProgress or 0) > 0
end

local v1

local function GetHoldPressAmount(spec, p15)
    return 1 - (1 - math.min((p15 - spec.HoldPressedAt) / 0.1, 1)) ^ 3
end

local function EndHold(p16)
    local v19 = v1

    if not v19 then
        return
    end

    local now = os.clock()

    v1 = nil
    v19.Holding = false
    v19.HoldReleaseFrom = 1 - (1 - math.min((now - v19.HoldPressedAt) / 0.1, 1)) ^ 3
    v19.HoldReleasedAt = now

    if v19.HoldCallback then
        v19:HoldCallback(false, p16)
    end
end

local function PressHold(spec)
    if v1 then
        return
    end

    if not (spec.HoldCallback and spec:HoldCallback(true)) then
        local Spec = animation.MakeSpec()

        Spec.Duration = 0.3
        Spec.Start = afPulse_Start
        Spec.End = afPulse_End
        Spec.Update = afPulse_Update
        Spec.Red = true
        animation.Push(Group, Spec)

        return
    end

    animation.Cancel(Group)
    v1 = spec
    spec.Holding = true
    spec.HoldPressedAt = os.clock()
    spec.HoldReleasedAt = nil
end

local function IsSelectionLocked(spec)
    return spec.Pressed or spec.Holding or spec.Mash and (spec.MashProgress or 0) > 0
end

local function ApplyMashDecay(spec, mashLastUpdate)
    local MashProgress = spec.MashProgress or 0
    local MashDecay = spec.MashDecay

    if MashProgress > 0 and MashDecay and MashDecay > 0 then
        local v20 = (spec.MashLastPress or 0) + (spec.MashDecayDelay or 0)
        local v21 = math.max(spec.MashLastUpdate or mashLastUpdate, v20)

        if v21 < mashLastUpdate then
            MashProgress = math.max(0, MashProgress - MashDecay * (mashLastUpdate - v21))
        end
    end

    spec.MashProgress = MashProgress
    spec.MashLastUpdate = mashLastUpdate

    return MashProgress
end

local function GetMashAlpha(spec)
    local MashCount = spec.MashCount or 1

    return (math.clamp((spec.MashProgress or 0) / MashCount, 0, 1))
end

local function PressMash(spec)
    local now = os.clock()
    local MashCount = spec.MashCount or 1
    local MashProgress = spec.MashProgress or 0
    local MashDecay = spec.MashDecay

    if MashProgress > 0 and MashDecay and MashDecay > 0 then
        local v22 = (spec.MashLastPress or 0) + (spec.MashDecayDelay or 0)
        local v23 = math.max(spec.MashLastUpdate or now, v22)

        if v23 < now then
            MashProgress = math.max(0, MashProgress - MashDecay * (now - v23))
        end
    end

    spec.MashProgress = MashProgress
    spec.MashLastUpdate = now

    local mashProgress = math.min(MashProgress + 1, MashCount)

    spec.MashProgress = mashProgress
    spec.MashLastPress = now
    lastTime2 = now

    if spec.MashCallback then
        spec:MashCallback(mashProgress, mashProgress / MashCount)
    end

    if mashProgress < MashCount then
        animation.Cancel(Group)

        return
    end

    spec.MashProgress = 0
    spec.MashLastPress = nil
    animation.Cancel(Group)
    n2 = spec.MashDisplayAlpha or 0
    spec.MashDisplayAlpha = 1

    if spec:Callback(true) then
        local Spec = animation.MakeSpec()

        Spec.Duration = 0.5
        Spec.Start = afPulse_Start
        Spec.End = afPulse_End
        Spec.Update = afPulse_Update
        animation.Push(Group, Spec)
    else
        local Spec = animation.MakeSpec()

        Spec.Duration = 0.3
        Spec.Start = afPulse_Start
        Spec.End = afPulse_End
        Spec.Update = afPulse_Update
        Spec.Red = true
        animation.Push(Group, Spec)
    end
end

local function UpdateMashVisual(spec, p17)
    local MashCount = spec.MashCount or 1
    local v24 = math.clamp((spec.MashProgress or 0) / MashCount, 0, 1)
    local MashDisplayAlpha = spec.MashDisplayAlpha or v24

    MashDisplayAlpha += (v24 - MashDisplayAlpha) * (1 - math.exp(-20 * p17))
    spec.MashDisplayAlpha = MashDisplayAlpha
    n1 = MashDisplayAlpha

    local Frame = circleAction.Frame
    local Image = Frame.OuterFrame.Left.Image
    local Image2 = Frame.OuterFrame.Right.Image
    local OuterFull = Frame.OuterFrame.OuterFull
    local UIGradient = Image.UIGradient
    local UIGradient2 = Image2.UIGradient
    local rotation = math.clamp(MashDisplayAlpha * 360, 0, 360)

    UIGradient.Rotation = math.clamp(rotation, 180, 360)
    UIGradient2.Rotation = math.clamp(rotation, 0, 180)

    local visible = MashDisplayAlpha < 0.999

    Image.Visible = visible
    Image2.Visible = visible
    OuterFull.Visible = not visible

    local v25 = 214 - 64 * (1 - MashDisplayAlpha)
    local backgroundColor3 = Color3.fromRGB(v25, v25, v25)
    local Frame2 = circleAction.Frame
    local Image3 = Frame2.OuterFrame.Left.Image
    local Image4 = Frame2.OuterFrame.Right.Image
    local OuterFull2 = Frame2.OuterFrame.OuterFull

    Image3.BackgroundColor3 = backgroundColor3
    Image4.BackgroundColor3 = backgroundColor3
    OuterFull2.BackgroundColor3 = backgroundColor3

    local v26 = 4 * MashDisplayAlpha + 4
    local Frame3 = circleAction.Frame

    Frame3.OuterFrame.Size = UDim2.new(1, 2 * v26, 1, 2 * v26)
    Frame3.OuterFrame.Position = UDim2.new(0, -v26, 0, -v26)
end

local function GetMashPop(p18)
    if not lastTime2 then
        return 1
    end

    local v27 = (p18 - lastTime2) / 0.12

    if v27 >= 1 then
        lastTime2 = nil

        return 1
    end

    return math.sin(3.141592653589793 * math.sqrt(v27)) * 0.12 + 1
end

local function Press()
    local Spec = circleAction.Spec

    if not Spec then
        return
    end

    if Spec.Mash then
        PressMash(Spec)
    elseif Spec.Hold then
        if v1 then
            return
        end

        if not (Spec.HoldCallback and Spec:HoldCallback(true)) then
            local Spec = animation.MakeSpec()

            Spec.Duration = 0.3
            Spec.Start = afPulse_Start
            Spec.End = afPulse_End
            Spec.Update = afPulse_Update
            Spec.Red = true
            animation.Push(Group, Spec)

            return
        end

        animation.Cancel(Group)
        v1 = Spec
        Spec.Holding = true
        Spec.HoldPressedAt = os.clock()
        Spec.HoldReleasedAt = nil
    else
        Spec:Callback(false)

        if Spec.Timed then
            Spec.Pressed = true
            Spec.PressedAt = os.clock()

            local Spec2 = animation.MakeSpec()

            Spec2.Duration = Spec.Duration
            Spec2.Start = afSpin_Start
            Spec2.End = afSpin_End
            Spec2.Update = afSpin_Update

            if Spec.GetAccumulation then
                Spec2.Elapsed = Spec.GetAccumulation()
            end

            animation.Push(Group, Spec2)
            Spec.Animation = Spec2
        elseif Spec:Callback(true) then
            local Spec = animation.MakeSpec()

            Spec.Duration = 0.3
            Spec.Start = afPulse_Start
            Spec.End = afPulse_End
            Spec.Update = afPulse_Update
            animation.Push(Group, Spec)
        else
            local Spec = animation.MakeSpec()

            Spec.Duration = 0.3
            Spec.Start = afPulse_Start
            Spec.End = afPulse_End
            Spec.Update = afPulse_Update
            Spec.Red = true
            animation.Push(Group, Spec)
        end
    end
end

local function Release(p19)
    local Spec = circleAction.Spec

    if not Spec or not Spec.Mash and not Spec.Hold then
        if Spec then
            Spec.Pressed = false
            Spec.PressedAt = nil

            if Group.Running ~= nil and Group.Running == Spec.Animation then
                n2 = n1
                animation.Cancel(Group)

                local Spec = animation.MakeSpec()

                Spec.Duration = 0.3
                Spec.Start = afPulse_Start
                Spec.End = afPulse_End
                Spec.Update = afPulse_Update
                Spec.Red = true
                animation.Push(Group, Spec)
            end

            Spec.Animation = nil

            if p19 then
                Spec.ScreenPosition = nil
                circleAction.Spec = nil
            end

            if Spec.ReleaseCallback then
                Spec:ReleaseCallback(false)
            end
        end
    else
        if Spec.Hold and v1 == Spec then
            local v28 = if p19 then "Interrupted" else "Released"
            local v29 = v1

            if v29 then
                local now = os.clock()

                v1 = nil
                v29.Holding = false
                v29.HoldReleaseFrom = 1 - (1 - math.min((now - v29.HoldPressedAt) / 0.1, 1)) ^ 3
                v29.HoldReleasedAt = now

                if v29.HoldCallback then
                    v29:HoldCallback(false, v28)
                end
            end
        end

        if p19 then
            Spec.ScreenPosition = nil
            circleAction.Spec = nil
        end
    end
end

circleAction.Press = Press
circleAction.Release = Release

local seen = {}
local raycastParams = RaycastParams.new()
local character_2s = {}

local function HasLineOfSight(p20, position, p21, magnitude, worldPosition)
    local raycastParams2 = raycastParams

    if p20.IgnoreOverride then
        raycastParams2 = RaycastParams.new()
        raycastParams2.FilterDescendantsInstances = p20.IgnoreOverride
    end

    local hit = Raycast.collidable(position, p21.Unit, magnitude, raycastParams2)
    local Instance, Position

    if hit then
        Instance = hit.Instance
        Position = hit.Position
    else
        Position = position + p21.Unit * magnitude
    end

    if (Position - worldPosition).Magnitude <= 1
        or Instance and (Instance == p20.Part or p20.ValidRoot and Instance:IsDescendantOf(p20.ValidRoot)) then
        return true
    end

    return false
end

local function UpdateUI()
    local n5 = 999
    local n6 = 1
    local spec

    for i = #specs, 1, -1 do
        local spec2 = specs[i]

        if not spec2.Kill and spec2.Part and not spec2.Part:IsDescendantOf(workspace) then
            spec2.Kill = true
        end

        if spec2.Kill then
            spec2.Removed = true

            if circleAction.Spec == spec2 then
                if spec2.HideFun then
                    spec2:HideFun()
                end

                circleAction.Spec = nil
            end

            octree:Remove(spec2)
            table.remove(specs, i)
        end
    end

    table.clear(seen)

    local Character = LocalPlayer.Character

    if not Character or LocalPlayer:GetAttribute("DisableCircleActions") then
        return
    end

    local PrimaryPart = Character.PrimaryPart

    if not PrimaryPart then
        return
    end

    local PrimaryPartPosition = PrimaryPart.Position
    local now = os.clock()

    for _, value in ipairs(t1) do
        if not value.Kill and not value.WorldPosition then
            local Attachment = value.Attachment and value.Attachment.WorldPosition or value.Part and value.Part.Position

            if Attachment then
                octree:Update(value, Attachment)
            end
        end
    end

    if now - lastTime >= 0.25 then
        lastTime = now

        for i2 = 1, #specs do
            local spec3 = specs[i2]

            if not spec3.Kill then
                if spec3.PreUpdateFun and not spec3.Part and not spec3.Attachment and not spec3.WorldPosition then
                    spec3:PreUpdateFun()
                end

                local WorldPosition = spec3.WorldPosition
                    or spec3.Attachment and spec3.Attachment.WorldPosition
                    or spec3.Part and spec3.Part.Position

                if WorldPosition then
                    octree:Update(spec3, WorldPosition)
                end
            end
        end
    end

    local v30 = octree:QueryRadius(PrimaryPartPosition, 256)

    t1 = v30
    table.clear(character_2s)

    for _, player in Players:GetPlayers() do
        local Character2 = player.Character

        if Character2 then
            table.insert(character_2s, Character2)
        end
    end

    raycastParams.FilterDescendantsInstances = character_2s

    for _, v31 in ipairs(v30) do
        local Part = v31.Part
        local Attachment2 = v31.Attachment
        local WorldPosition2 = v31.WorldPosition
            or Attachment2 ~= nil and Attachment2.WorldPosition
            or Part ~= nil and Part.Position
            or vector
        local v32 = WorldPosition2 - PrimaryPartPosition
        local vector2 = Vector3.new(v32.X, 0, v32.Z)
        local vector3 = Vector3.new(0, v32.Y, 0)
        local Magnitude = v32.Magnitude
        local Magnitude2 = vector2.Magnitude
        local Magnitude3 = vector3.Magnitude
        local Dist = v31.Dist
        local HorizontalDist = v31.HorizontalDist
        local VerticalDist = v31.VerticalDist

        if v31.PreUpdateFun and (not Part or Magnitude <= Dist) then
            local PreUpdatePeriod = v31.PreUpdatePeriod or 0.2

            if not v31.LastPreUpdate or PreUpdatePeriod <= now - v31.LastPreUpdate then
                v31.LastPreUpdate = now
                v31:PreUpdateFun()
            end
        end

        if v31.Enabled then
            local HintDist = v31.HintDist

            if HintDist and Magnitude <= HintDist then
                if not v31.HintCheckedAt or now - v31.HintCheckedAt >= 0.2 then
                    v31.HintCheckedAt = if v31.HintCheckedAt then now else now - math.random() * 0.2
                    v31.HintVisible = v31.NoRay
                        or HasLineOfSight(v31, PrimaryPartPosition, v32, Magnitude, WorldPosition2)
                end

                if v31.HintVisible then
                    seen[v31] = true
                end
            else
                v31.HintCheckedAt = nil
            end

            if circleAction.Spec and v31 ~= circleAction.Spec then
                local Spec = circleAction.Spec

                if not (Spec.Pressed or Spec.Holding or Spec.Mash and (Spec.MashProgress or 0) > 0) and (if Dist ~= nil then Magnitude <= Dist else HorizontalDist ~= nil and Magnitude2 <= HorizontalDist and VerticalDist ~= nil and Magnitude3 <= VerticalDist) and (v31.NoRay
                    or HasLineOfSight(v31, PrimaryPartPosition, v32, Magnitude, WorldPosition2)) then
                    local Priority = v31.Priority

                    if Magnitude <= n5 or n6 < Priority then
                        spec = v31
                        n5 = Magnitude
                        n6 = Priority
                    end
                end
            elseif if Dist ~= nil then Magnitude <= Dist else HorizontalDist ~= nil and Magnitude2 <= HorizontalDist and VerticalDist ~= nil and Magnitude3 <= VerticalDist then
                if v31.NoRay or HasLineOfSight(v31, PrimaryPartPosition, v32, Magnitude, WorldPosition2) then
                    local Priority = v31.Priority

                    if Magnitude <= n5 or n6 < Priority then
                        spec = v31
                        n5 = Magnitude
                        n6 = Priority
                    end
                end
            end
        end
    end

    local Spec2 = circleAction.Spec

    if Spec2 and spec ~= Spec2 and Spec2.Pressed then
        return
    end

    if Spec2 and Spec2.HideFun and spec ~= Spec2 then
        Spec2:HideFun()
    end

    circleAction.Spec = spec

    if not spec then
        return
    end

    if spec.ShowFun and spec ~= Spec2 then
        spec:ShowFun()
    end

    if spec.Update then
        spec:Update()
    end

    return true
end

local function ProcessSpec()
    local Spec = circleAction.Spec

    if not Spec then
        return
    end

    if Spec.Mash then
        local mashLastUpdate = os.clock()
        local MashProgress = Spec.MashProgress or 0
        local MashDecay = Spec.MashDecay

        if MashProgress > 0 and MashDecay and MashDecay > 0 then
            local v33 = (Spec.MashLastPress or 0) + (Spec.MashDecayDelay or 0)
            local v34 = math.max(Spec.MashLastUpdate or mashLastUpdate, v33)

            if v34 < mashLastUpdate then
                MashProgress = math.max(0, MashProgress - MashDecay * (mashLastUpdate - v34))
            end
        end

        Spec.MashProgress = MashProgress
        Spec.MashLastUpdate = mashLastUpdate

        return
    end

    if Spec.Hold then
        if Spec.ForceRelease then
            Spec.ForceRelease = false

            if v1 == Spec then
                local v35 = v1

                if not v35 then
                    return
                end

                local holdReleasedAt = os.clock()

                v1 = nil
                v35.Holding = false
                v35.HoldReleaseFrom = 1 - (1 - math.min((holdReleasedAt - v35.HoldPressedAt) / 0.1, 1)) ^ 3
                v35.HoldReleasedAt = holdReleasedAt

                if v35.HoldCallback then
                    v35:HoldCallback(false, "Interrupted")
                end
            end
        end

        return
    end

    if not Spec.Pressed then
        return
    end

    local elapsed = os.clock() - Spec.PressedAt

    if Spec.GetAccumulation then
        elapsed += Spec.GetAccumulation()
    end

    local alpha = elapsed / Spec.Duration

    if alpha >= 1 then
        alpha = 1
    end

    if Spec.WhilePressedUpdate then
        Spec.WhilePressedUpdate(alpha)
    end

    if Spec.ForceRelease then
        Spec.ForceRelease = false
        Release(true)
    elseif alpha == 1 then
        Spec.Pressed = false
        Spec.PressedAt = nil

        local v36 = Spec:Callback(true)

        if Spec.ReleaseCallback then
            Spec:ReleaseCallback(true)
        end

        if v36 then
            local Spec = animation.MakeSpec()

            Spec.Duration = 0.5
            Spec.Start = afPulse_Start
            Spec.End = afPulse_End
            Spec.Update = afPulse_Update
            animation.Push(Group, Spec)
        else
            local Spec = animation.MakeSpec()

            Spec.Duration = 0.3
            Spec.Start = afPulse_Start
            Spec.End = afPulse_End
            Spec.Update = afPulse_Update
            Spec.Red = true
            animation.Push(Group, Spec)
        end
    end
end

local function formatHoldEKeyLabel(p22, p23)
    if not p22 then
        if p23 then
            return "Y"
        end

        return "E"
    end

    if not p23 then
        return InputUtils.formatKeyCodeLabel(p22)
    end

    local String = UserInputService:GetStringForKeyCode(p22)

    if String == "ButtonTriangle" then
        return "△"
    end

    if String == "ButtonSquare" then
        return "□"
    end

    if String == "ButtonCross" then
        return "✕"
    end

    if String == "ButtonCircle" then
        return "○"
    end

    if String:sub(1, 6) == "Button" then
        return String:sub(7)
    end

    if #String == 0 then
        String = p22.Name

        if String:sub(1, 6) == "Button" then
            String = String:sub(7)
        end
    end

    return String
end

local Text

local function UpdatePlatform()
    local Frame = circleAction.Frame
    local LastInputType = UserInputService:GetLastInputType()
    local isTouch = InputUtils.isTouch()
    local text

    if isTouch then
        text = nil
    elseif LastInputType == Enum.UserInputType.Gamepad1 then
        text = formatHoldEKeyLabel(ActionButtonKeybindService.getEffectiveKeyCodeForInput("holdE", true), true)
    else
        local effectiveKeyCode = ActionButtonKeybindService.getEffectiveKeyCodeForInput("holdE", false)

        text = if not effectiveKeyCode then "E" else InputUtils.formatKeyCodeLabel(effectiveKeyCode)
    end

    Frame.TextLabel.Visible = text ~= nil
    Frame.PointLabel.Visible = text == nil

    if text then
        Frame.TextLabel.Text = text
    end

    local Spec = circleAction.Spec
    local Hold = Frame.Hold

    if not Text then
        Text = Hold.Text
    end

    Hold.Visible = Spec and (Spec.Timed or Spec.Mash or Spec.Hold)
    Hold.Text = if Spec and Spec.Mash then "mash" else Text
end

local Spec

function circleAction.UpdateLogic(_)
    debug.profilebegin("CircleAction.Logic")

    if not UpdateUI() and circleAction.Spec then
        if circleAction.Spec.HideFun then
            circleAction.Spec:HideFun()
        end

        Release(true)
    end

    if v1 and v1 ~= circleAction.Spec then
        local v37 = v1

        if v37 then
            local now = os.clock()

            v1 = nil
            v37.Holding = false
            v37.HoldReleaseFrom = 1 - (1 - math.min((now - v37.HoldPressedAt) / 0.1, 1)) ^ 3
            v37.HoldReleasedAt = now

            if v37.HoldCallback then
                v37:HoldCallback(false, "Interrupted")
            end
        end
    end

    UpdatePlatform()
    ProcessSpec()

    if circleAction.Spec ~= Spec then
        local v38 = Spec ~= nil and (Spec.Removed == true or not Spec.Enabled)

        circleAction.onVisibilityChanged:Fire(circleAction.Spec ~= nil, v38)
    end

    Spec = circleAction.Spec
    debug.profileend()
end

local v2 = false
local color = Color3.fromRGB(214, 214, 214)
local t2 = { "TextLabel", "Help", "Hold", "PointLabel", "ExtraHelp" }
local t3 = {}
local t4 = {}
local t5 = {}
local n3 = 0
local t6 = {}
local v3
local self = setmetatable({}, {
    __mode = "k"
})
local self2 = setmetatable({}, {
    __mode = "k"
})
local Spec2
local n4 = 1
local startedAt

local function GetSpecWorldPosition(p25)
    return p25.WorldPosition
        or p25.Attachment and p25.Attachment.WorldPosition
        or p25.Part and p25.Part.Position
        or vector
end

local function EaseOutBack(p26)
    p26 -= 1

    return p26 * p26 * (2.4 * p26 + 1.4) + 1
end

local function EaseOutCubic(p27)
    return 1 - (1 - p27) ^ 3
end

local function GetHoldAmount(spec, p28)
    if spec.Holding then
        return 1 - (1 - math.min((p28 - spec.HoldPressedAt) / 0.1, 1)) ^ 3
    end

    local HoldReleasedAt = spec.HoldReleasedAt

    if HoldReleasedAt then
        local v39 = (p28 - HoldReleasedAt) / 0.25

        if v39 < 1 then
            local HoldReleaseFrom = spec.HoldReleaseFrom
            local v40 = v39 - 1

            return HoldReleaseFrom * (1 - (v40 * v40 * (2.4 * v40 + 1.4) + 1))
        end

        spec.HoldReleasedAt = nil
    end

    return 0
end

local function UpdateHoldVisual(spec, startedAt, p29)
    local v41

    if spec.Holding then
        v41 = 1 - (1 - math.min((startedAt - spec.HoldPressedAt) / 0.1, 1)) ^ 3
    else
        local HoldReleasedAt = spec.HoldReleasedAt

        if HoldReleasedAt then
            local v43 = (startedAt - HoldReleasedAt) / 0.25

            if v43 < 1 then
                local HoldReleaseFrom = spec.HoldReleaseFrom
                local v44 = v43 - 1

                v41 = HoldReleaseFrom * (1 - (v44 * v44 * (2.4 * v44 + 1.4) + 1))
            else
                spec.HoldReleasedAt = nil
                v41 = 0
            end
        else
            v41 = 0
        end
    end

    if p29 then
        local v45 = math.min(214, 214 - 44 * v41)

        n1 = 1

        local Frame = circleAction.Frame
        local Image = Frame.OuterFrame.Left.Image
        local Image2 = Frame.OuterFrame.Right.Image
        local OuterFull = Frame.OuterFrame.OuterFull
        local UIGradient = Image.UIGradient
        local UIGradient2 = Image2.UIGradient

        UIGradient.Rotation = 360
        UIGradient2.Rotation = 180
        Image.Visible = false
        Image2.Visible = false
        OuterFull.Visible = true

        local backgroundColor3 = Color3.fromRGB(v45, v45, v45)
        local Frame2 = circleAction.Frame
        local Image3 = Frame2.OuterFrame.Left.Image
        local Image4 = Frame2.OuterFrame.Right.Image
        local OuterFull2 = Frame2.OuterFrame.OuterFull

        Image3.BackgroundColor3 = backgroundColor3
        Image4.BackgroundColor3 = backgroundColor3
        OuterFull2.BackgroundColor3 = backgroundColor3

        local v46 = 8 - 3 * v41
        local Frame3 = circleAction.Frame

        Frame3.OuterFrame.Size = UDim2.new(1, 2 * v46, 1, 2 * v46)
        Frame3.OuterFrame.Position = UDim2.new(0, -v46, 0, -v46)
    end

    local v42 = 1 - 0.08 * v41

    if spec.Holding then
        v42 -= 0.02 * v41 * math.sin((startedAt - spec.HoldPressedAt) * 2 * 3.141592653589793 / 1.2)
    end

    return v42
end

local self3 = setmetatable({}, {
    __mode = "k"
})

local function GetPromptScale(parent)
    local v47 = self3[parent]

    if v47 then
        return v47
    end

    local PromptScale = parent:FindFirstChild("PromptScale")

    if not PromptScale then
        PromptScale = Instance.new("UIScale")
        PromptScale.Name = "PromptScale"
        PromptScale.Parent = parent
    end

    self3[parent] = PromptScale

    return PromptScale
end

local v4

local function GetDotScale()
    if not v4 then
        local Offset = circleAction.Frame.Size.X.Offset

        v4 = 12 / (if Offset > 0 then Offset else 64)
    end

    return v4
end

local function CaptureMorphLabelDefaults(frame)
    if v3 then
        return
    end

    v3 = {}

    for _, name in t2 do
        local child = frame:FindFirstChild(name)

        if child then
            if child:IsA("ImageLabel") then
                v3[name] = { child.ImageTransparency }
            elseif child:IsA("TextLabel") then
                v3[name] = { child.TextTransparency, child.TextStrokeTransparency }
            end
        end
    end
end

local function ApplyMorph(parent, p30, p31)
    if not v4 then
        local Offset = circleAction.Frame.Size.X.Offset

        v4 = 12 / (if Offset > 0 then Offset else 64)
    end

    local v48 = v4
    local PromptScale = self3[parent]

    if not PromptScale then
        PromptScale = parent:FindFirstChild("PromptScale")

        if not PromptScale then
            PromptScale = Instance.new("UIScale")
            PromptScale.Name = "PromptScale"
            PromptScale.Parent = parent
        end

        self3[parent] = PromptScale
    end

    PromptScale.Scale = (v48 + (1 - v48) * p30) * (p31 or 1)

    local backgroundTransparency = (1 - math.clamp(p30 * 2, 0, 1)) * 0.3

    if self2[parent] ~= backgroundTransparency then
        self2[parent] = backgroundTransparency

        local OuterFrame = parent.OuterFrame

        parent.Circle.BackgroundTransparency = backgroundTransparency
        OuterFrame.Left.Image.BackgroundTransparency = backgroundTransparency
        OuterFrame.Right.Image.BackgroundTransparency = backgroundTransparency
        OuterFrame.OuterFull.BackgroundTransparency = backgroundTransparency
    end

    local value = 1 - math.clamp(p30 * 2 - 1, 0, 1)

    if self[parent] == value then
        return
    end

    self[parent] = value

    for name, v49 in v3 do
        local child = parent:FindFirstChild(name)

        if child then
            if child:IsA("ImageLabel") then
                child.ImageTransparency = v49[1] + (1 - v49[1]) * value
            else
                child.TextTransparency = v49[1] + (1 - v49[1]) * value
                child.TextStrokeTransparency = v49[2] + (1 - v49[2]) * value
            end
        end
    end
end

local function GetMainMorph(p32)
    if not startedAt then
        return 1
    end

    local v50 = (p32 - startedAt) / 0.2

    if v50 >= 1 then
        startedAt = nil

        return 1
    end

    return n4 + (1 - n4) * (1 - (1 - v50) ^ 3)
end

local function GetGhostMorph(p33, p34)
    local v51 = math.min((p34 - p33.StartedAt) / 0.18, 1)

    return p33.FromM * (1 - (1 - (1 - v51) ^ 3))
end

local function DestroyGhost(p35)
    local v52 = t6[p35]

    if v52 then
        v52.Gui:Destroy()
        t6[p35] = nil
    end
end

local function GetHintDot(n7, parent)
    local Frame = t4[n7]

    if not Frame then
        Frame = Instance.new("Frame")
        Frame.Name = "CircleActionHint"
        Frame.AnchorPoint = Vector2.new(0.5, 0.5)
        Frame.BackgroundColor3 = circleAction.Frame.Circle.BackgroundColor3
        Frame.BorderSizePixel = 0
        Frame.ZIndex = 0
        Frame.Active = false
        Frame.BackgroundTransparency = 0.3

        local UICorner = Instance.new("UICorner")

        UICorner.CornerRadius = UDim.new(1, 0)
        UICorner.Parent = Frame

        local UIStroke = Instance.new("UIStroke")

        UIStroke.Color = color
        UIStroke.Transparency = 0.3
        UIStroke.Parent = Frame
        Frame.Parent = parent
        t4[n7] = Frame
        t5[n7] = UIStroke
    end

    return Frame, t5[n7]
end

local function OnVisualSpecChanged(spec, spec2, startedAt2)
    local Frame = circleAction.Frame

    if spec and spec.HintDist and not spec.Removed and Frame.Visible then
        local v53 = t6[spec]

        if v53 then
            v53.Gui:Destroy()
            t6[spec] = nil
        end

        local clone = Frame:Clone()

        clone.Name = "CircleActionGhost"
        clone.Parent = Frame.Parent

        local t7 = {
            Gui = clone,
            StartedAt = startedAt2
        }
        local fromM

        if not startedAt then
            fromM = 1
        else
            local v54 = (startedAt2 - startedAt) / 0.2

            if v54 >= 1 then
                startedAt = nil
                fromM = 1
            else
                fromM = n4 + (1 - n4) * (1 - (1 - v54) ^ 3)
            end
        end

        t7.FromM = fromM
        t6[spec] = t7
    end

    if spec2 and spec2.HintDist then
        local n8 = 0
        local v55 = t6[spec2]

        if v55 then
            local v56 = math.min((startedAt2 - v55.StartedAt) / 0.18, 1)

            n8 = v55.FromM * (1 - (1 - (1 - v56) ^ 3))

            local v57 = t6[spec2]

            if v57 then
                v57.Gui:Destroy()
                t6[spec2] = nil
            end
        end

        n4 = n8
        startedAt = startedAt2
    else
        n4 = 1
        startedAt = nil
    end

    if spec2 then
        t3[spec2] = nil
    end
end

local function UpdateHints(p36, startedAt)
    local Frame = circleAction.Frame

    for key, value in t6 do
        if key.Removed or startedAt - value.StartedAt >= 0.18 then
            local v60 = t6[key]

            if v60 then
                v60.Gui:Destroy()
                t6[key] = nil
            end

            if not key.Removed then
                t3[key] = 1
            end
        else
            local v61, visible = CurrentCamera:WorldToScreenPoint(key.WorldPosition
                or key.Attachment and key.Attachment.WorldPosition
                or key.Part and key.Part.Position
                or vector)

            value.Gui.Visible = visible
            value.Gui.Position = UDim2.fromOffset(v61.X, v61.Y)

            local Gui = value.Gui
            local v62 = math.min((startedAt - value.StartedAt) / 0.18, 1)

            ApplyMorph(Gui, value.FromM * (1 - (1 - (1 - v62) ^ 3)))
        end
    end

    local Spec = circleAction.Spec

    for key in seen do
        if t3[key] == nil and key ~= Spec and not t6[key] then
            t3[key] = 0
        end
    end

    local v58 = 1 - math.exp(-15 * p36)

    if not v4 then
        local Offset = circleAction.Frame.Size.X.Offset

        v4 = 12 / (if Offset > 0 then Offset else 64)
    end

    local v59 = 8 * v4
    local n9 = 0

    for key, value in t3 do
        if key.Removed or key == Spec then
            t3[key] = nil
        else
            local v63 = if seen[key] then 1 else 0

            value += (v63 - value) * v58

            if v63 == 0 and value < 0.02 then
                t3[key] = nil
            else
                t3[key] = value

                local v64, v65 = CurrentCamera:WorldToScreenPoint(key.WorldPosition
                    or key.Attachment and key.Attachment.WorldPosition
                    or key.Part and key.Part.Position
                    or vector)

                if v65 then
                    n9 += 1

                    local HintDot, HintDot2 = GetHintDot(n9, Frame.Parent)
                    local v66 = 12 * value

                    HintDot.Size = UDim2.fromOffset(v66, v66)
                    HintDot.Position = UDim2.fromOffset(v64.X, v64.Y)
                    HintDot2.Thickness = v59 * value
                    HintDot.Visible = true
                end
            end
        end
    end

    for i = n9 + 1, n3 do
        t4[i].Visible = false
    end

    n3 = n9
end

local goal = Color3.fromRGB(220, 50, 50)
local TextColor3, UIScale
local v5 = false

local function GetHoldLabelBaseTransparency(p37)
    local v67 = v3.Hold[1]

    return v67 + (1 - v67) * (self[p37] or 0)
end

local function SetupHoldLabelFlash(parent)
    local AnchorPoint = parent.AnchorPoint
    local Position = parent.Position
    local Size = parent.Size
    local v68 = 0.5 - AnchorPoint.X
    local v69 = 0.5 - AnchorPoint.Y

    parent.Position = UDim2.new(
        Position.X.Scale + Size.X.Scale * v68,
        Position.X.Offset + Size.X.Offset * v68,
        Position.Y.Scale + Size.Y.Scale * v69,
        Position.Y.Offset + Size.Y.Offset * v69
    )
    parent.AnchorPoint = Vector2.new(0.5, 0.5)
    UIScale = Instance.new("UIScale")
    UIScale.Name = "FlashScale"
    UIScale.Parent = parent
    TextColor3 = parent.TextColor3
end

local function GetMashDrainStart(spec, p38)
    local MashDecay = spec.MashDecay

    if not (MashDecay and MashDecay > 0 and (spec.MashProgress or 0) > 0) then
        return nil
    end

    local v70 = (spec.MashLastPress or 0) + (spec.MashDecayDelay or 0)

    return if v70 <= p38 then v70 else nil
end

local function UpdateMashLabelFlash(frame, spec, startedAt)
    local Hold = frame.Hold
    local Mash = spec.Mash

    if Mash then
        local MashDecay = spec.MashDecay

        if not MashDecay or not (MashDecay > 0 and (spec.MashProgress or 0) > 0) then
            Mash = nil
        else
            local v72 = (spec.MashLastPress or 0) + (spec.MashDecayDelay or 0)

            Mash = if v72 <= startedAt then v72 else nil
        end
    end

    if not Mash then
        if v5 then
            v5 = false
            Hold.TextColor3 = TextColor3

            local v73 = v3.Hold[1]

            Hold.TextTransparency = v73 + (1 - v73) * (self[frame] or 0)
            UIScale.Scale = 1
        end

        return
    end

    if not UIScale then
        SetupHoldLabelFlash(Hold)
    end

    v5 = true

    local alpha = 0.5 - math.cos((startedAt - Mash) * 2 * 3.141592653589793 / 0.5) * 0.5

    Hold.TextColor3 = TextColor3:Lerp(goal, alpha)

    local v71 = v3.Hold[1]

    Hold.TextTransparency = (v71 + (1 - v71) * (self[frame] or 0)) * (1 - alpha)
    UIScale.Scale = alpha * 0.3 + 1
end

local function UpdateVisual(p39)
    local Spec = circleAction.Spec
    local Frame = circleAction.Frame
    local startedAt2 = os.clock()

    CaptureMorphLabelDefaults(Frame)

    if Spec ~= Spec2 then
        OnVisualSpecChanged(Spec2, Spec, startedAt2)
        Spec2 = Spec
    end

    debug.profilebegin("CircleAction.Hints")
    UpdateHints(p39, startedAt2)
    debug.profileend()

    if not Spec then
        Frame.Visible = false
        animation.Update(Group, p39)

        return
    end

    local Attachment = Spec.Attachment
    local Part = Spec.Part
    local WorldPosition = Spec.WorldPosition
        or Attachment ~= nil and Attachment.WorldPosition
        or Part ~= nil and Part.Position
        or vector
    local v74, visible = CurrentCamera:WorldToScreenPoint(WorldPosition)

    Frame.Visible = visible

    if visible then
        Spec.ScreenPosition = Vector3.new(v74.X, v74.Y, 0)
        Frame.AnchorPoint = Vector2.new(0.5, 0.5)
        Frame.Position = UDim2.fromOffset(v74.X, v74.Y)
        Frame.Help.Text = Spec.Name or ""
        Frame.Help.Visible = Spec.Name ~= nil
        Frame.ExtraHelp.Text = Spec.Hint or ""
        Frame.ExtraHelp.Visible = Spec.Hint ~= nil

        if Spec.Hint ~= nil then
            Frame.ExtraHelp.TextStrokeColor3 = Spec.HintColor or Color3.new(0, 0, 0)
        end
    end

    animation.Update(Group, p39)

    local v75

    if not lastTime2 then
        v75 = 1
    else
        local v77 = (startedAt2 - lastTime2) / 0.12

        if v77 >= 1 then
            lastTime2 = nil
            v75 = 1
        else
            v75 = math.sin(3.141592653589793 * math.sqrt(v77)) * 0.12 + 1
        end
    end

    if Spec.Mash then
        if not Group.Running then
            UpdateMashVisual(Spec, p39)
        end

        v2 = true
    elseif Spec.Hold then
        v75 *= UpdateHoldVisual(Spec, startedAt2, not Group.Running)
        v2 = true
    elseif v2 then
        v2 = false

        if not Group.Running then
            afPulse_End()
        end
    end

    local v76

    if not startedAt then
        v76 = 1
    else
        local v78 = (startedAt2 - startedAt) / 0.2

        if v78 >= 1 then
            startedAt = nil
            v76 = 1
        else
            v76 = n4 + (1 - n4) * (1 - (1 - v78) ^ 3)
        end
    end

    ApplyMorph(Frame, v76, v75)
    UpdateMashLabelFlash(Frame, Spec, startedAt2)
end

function circleAction.UpdateVisual(p40)
    debug.profilebegin("CircleAction.Visual")
    UpdateVisual(p40)
    debug.profileend()
end

local v6 = false

local function TouchStarted(p41)
    local Spec = circleAction.Spec

    if not Spec then
        return
    end

    local ScreenPosition = Spec.ScreenPosition

    if not ScreenPosition then
        return false
    end

    if not ((p41.Position - ScreenPosition).Magnitude < circleAction.Frame.AbsoluteSize.X * 0.5) then
        return false
    end

    v6 = true
    Press()

    return true
end

local function TouchEnded(_)
    if not v6 then
        return
    end

    v6 = false
    Release()
end

local v7

local function InputBegan(input, gameProcessed)
    if gameProcessed then
        return
    end

    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        local Spec = circleAction.Spec
        local v79

        if not Spec then
            v79 = nil
        else
            local ScreenPosition = Spec.ScreenPosition

            if ScreenPosition and (input.Position - ScreenPosition).Magnitude < circleAction.Frame.AbsoluteSize.X * 0.5 then
                v6 = true
                Press()
                v79 = true
            else
                v79 = false
            end
        end

        if v79 then
            v7 = Enum.UserInputType.MouseButton1
        end
    end
end

local function InputEnded(input, gameProcessed)
    if gameProcessed then
        return
    end

    if input.UserInputType == Enum.UserInputType.MouseButton1 and v7 == Enum.UserInputType.MouseButton1 then
        if not v6 then
            return
        end

        v6 = false
        Release()
    end
end

UserInputService.InputBegan:connect(InputBegan)
UserInputService.InputEnded:connect(InputEnded)
UserInputService.TouchStarted:connect(TouchStarted)
UserInputService.TouchEnded:connect(TouchEnded)

return {
    CircleAction = circleAction,
    Animation = animation
}
