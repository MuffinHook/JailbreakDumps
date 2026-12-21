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

    local v3 = now - Running.Started

    if Running.Elapsed then
        v3 += Running.Elapsed
    end

    local v4 = v3 / Running.Duration

    if v4 >= 1 then
        v4 = 1
    end

    Running:Update(v4, p2)

    if v4 >= 1 then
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
    local v5 = sin(p5) / 0.8414709848078965

    n1 = v5

    local Frame = circleAction.Frame
    local Image = Frame.OuterFrame.Left.Image
    local Image2 = Frame.OuterFrame.Right.Image
    local OuterFull = Frame.OuterFrame.OuterFull
    local UIGradient = Image.UIGradient
    local UIGradient2 = Image2.UIGradient
    local rotation = math.clamp(v5 * 360, 0, 360)

    UIGradient.Rotation = math.clamp(rotation, 180, 360)
    UIGradient2.Rotation = math.clamp(rotation, 0, 180)

    local visible = v5 < 0.999

    Image.Visible = visible
    Image2.Visible = visible
    OuterFull.Visible = not visible

    local v6 = 214 - (1 - v5) * 64
    local backgroundColor3 = Color3.fromRGB(v6, v6, v6)
    local Frame2 = circleAction.Frame
    local Image3 = Frame2.OuterFrame.Left.Image
    local Image4 = Frame2.OuterFrame.Right.Image
    local OuterFull2 = Frame2.OuterFrame.OuterFull

    Image3.BackgroundColor3 = backgroundColor3
    Image4.BackgroundColor3 = backgroundColor3
    OuterFull2.BackgroundColor3 = backgroundColor3

    local v7 = v5 * 4 + 4
    local Frame3 = circleAction.Frame

    Frame3.OuterFrame.Size = UDim2.new(1, 2 * v7, 1, 2 * v7)
    Frame3.OuterFrame.Position = UDim2.new(0, -v7, 0, -v7)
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
    local v8 = n2 * (1 - p13) + p13

    n1 = v8

    local Frame = circleAction.Frame
    local Image = Frame.OuterFrame.Left.Image
    local Image2 = Frame.OuterFrame.Right.Image
    local OuterFull = Frame.OuterFrame.OuterFull
    local UIGradient = Image.UIGradient
    local UIGradient2 = Image2.UIGradient
    local rotation = math.clamp(v8 * 360, 0, 360)

    UIGradient.Rotation = math.clamp(rotation, 180, 360)
    UIGradient2.Rotation = math.clamp(rotation, 0, 180)

    local visible = v8 < 0.999

    Image.Visible = visible
    Image2.Visible = visible
    OuterFull.Visible = not visible

    local v9 = 6 or 1.70158
    local v10 = p13 / 1 - 1
    local v11 = 8 * (1 * (v10 * v10 * ((v9 + 1) * v10 + v9) + 1) + 0)
    local Frame2 = circleAction.Frame

    Frame2.OuterFrame.Size = UDim2.new(1, 2 * v11, 1, 2 * v11)
    Frame2.OuterFrame.Position = UDim2.new(0, -v11, 0, -v11)

    if p12.Red then
        local v12 = 40 - 40 * p13
        local v13 = 1 - p13
        local backgroundColor3 = Color3.fromRGB(
            214 * v13 + 214 * p13 + v12,
            69 * v13 + 214 * p13 + v12,
            69 * v13 + 214 * p13 + v12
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

local function Press()
    local Spec = circleAction.Spec

    if not Spec then
        return
    end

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

local function Release(p15)
    local Spec = circleAction.Spec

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

        if p15 then
            Spec.ScreenPosition = nil
            circleAction.Spec = nil
        end

        if Spec.ReleaseCallback then
            Spec:ReleaseCallback(false)
        end
    end
end

circleAction.Press = Press
circleAction.Release = Release

local function UpdateUI()
    local n3 = 999
    local n4 = 1
    local spec

    for i = #specs, 1, -1 do
        local spec = specs[i]

        if not spec.Kill and spec.Part and not spec.Part:IsDescendantOf(workspace) then
            spec.Kill = true
        end

        if spec.Kill then
            if circleAction.Spec == spec then
                if spec.HideFun then
                    spec:HideFun()
                end

                circleAction.Spec = nil
            end

            octree:Remove(spec)
            table.remove(specs, i)
        end
    end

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

        for i = 1, #specs do
            local spec = specs[i]

            if not spec.Kill then
                if spec.PreUpdateFun and not spec.Part and not spec.Attachment and not spec.WorldPosition then
                    spec:PreUpdateFun()
                end

                local WorldPosition = spec.WorldPosition
                    or spec.Attachment and spec.Attachment.WorldPosition
                    or spec.Part and spec.Part.Position

                if WorldPosition then
                    octree:Update(spec, WorldPosition)
                end
            end
        end
    end

    local v14 = octree:QueryRadius(PrimaryPartPosition, 256)

    t1 = v14

    local character_2s = {}

    for _, player in Players:GetPlayers() do
        local Character = player.Character

        if Character then
            table.insert(character_2s, Character)
        end
    end

    for _, v15 in ipairs(v14) do
        local Part = v15.Part
        local Attachment = v15.Attachment
        local WorldPosition = v15.WorldPosition
            or Attachment ~= nil and Attachment.WorldPosition
            or Part ~= nil and Part.Position
            or vector
        local v16 = WorldPosition - PrimaryPartPosition
        local vector2 = Vector3.new(v16.X, 0, v16.Z)
        local vector3 = Vector3.new(0, v16.Y, 0)
        local Magnitude = v16.Magnitude
        local Magnitude2 = vector2.Magnitude
        local Magnitude3 = vector3.Magnitude
        local Dist = v15.Dist
        local HorizontalDist = v15.HorizontalDist
        local VerticalDist = v15.VerticalDist
        local IgnoreOverride = v15.IgnoreOverride

        if v15.PreUpdateFun and (not Part or Magnitude <= Dist) then
            local PreUpdatePeriod = v15.PreUpdatePeriod or 0.2

            if not v15.LastPreUpdate or PreUpdatePeriod <= now - v15.LastPreUpdate then
                v15.LastPreUpdate = now
                v15:PreUpdateFun()
            end
        end

        if v15.Enabled and (not circleAction.Spec or v15 == circleAction.Spec or not circleAction.Spec.Pressed) and (if Dist ~= nil then Magnitude <= Dist else HorizontalDist ~= nil and Magnitude2 <= HorizontalDist and VerticalDist ~= nil and Magnitude3 <= VerticalDist) then
            local v17 = false

            if v15.NoRay then
                v17 = true
            else
                local raycastParams = RaycastParams.new()

                raycastParams.FilterDescendantsInstances = IgnoreOverride or character_2s

                local hit = Raycast.collidable(PrimaryPartPosition, v16.Unit, Magnitude, raycastParams)
                local Instance, Position2

                if hit then
                    Instance = hit.Instance
                    Position2 = hit.Position
                else
                    Position2 = PrimaryPartPosition + v16.Unit * Magnitude
                end

                if (Position2 - WorldPosition).Magnitude <= 1
                    or Instance and (Instance == v15.Part or v15.ValidRoot and Instance:IsDescendantOf(v15.ValidRoot)) then
                    v17 = true
                end
            end

            if v17 then
                local Priority = v15.Priority

                if Magnitude <= n3 or n4 < Priority then
                    spec = v15
                    n3 = Magnitude
                    n4 = Priority
                end
            end
        end
    end

    local Spec = circleAction.Spec

    if Spec and spec ~= Spec and Spec.Pressed then
        return
    end

    if Spec and Spec.HideFun and spec ~= Spec then
        Spec:HideFun()
    end

    circleAction.Spec = spec

    if not spec then
        return
    end

    if spec.ShowFun and spec ~= Spec then
        spec:ShowFun()
    end

    if spec.Update then
        spec:Update()
    end

    return true
end

local function ProcessSpec()
    local Spec = circleAction.Spec

    if not Spec or not Spec.Pressed then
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

        local v18 = Spec:Callback(true)

        if Spec.ReleaseCallback then
            Spec:ReleaseCallback(true)
        end

        if v18 then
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

local function formatHoldEKeyLabel(p16, p17)
    if not p16 then
        if p17 then
            return "Y"
        end

        return "E"
    end

    if not p17 then
        return InputUtils.formatKeyCodeLabel(p16)
    end

    local String = UserInputService:GetStringForKeyCode(p16)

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
        String = p16.Name

        if String:sub(1, 6) == "Button" then
            String = String:sub(7)
        end
    end

    return String
end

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

    Frame.Hold.Visible = Spec and Spec.Timed
end

local Spec

function circleAction.UpdateLogic(_)
    if not UpdateUI() and circleAction.Spec then
        if circleAction.Spec.HideFun then
            circleAction.Spec:HideFun()
        end

        Release(true)
    end

    UpdatePlatform()
    ProcessSpec()

    if circleAction.Spec ~= Spec then
        circleAction.onVisibilityChanged:Fire(circleAction.Spec ~= nil)
    end

    Spec = circleAction.Spec
end

function circleAction.UpdateVisual(p19)
    local Spec = circleAction.Spec
    local Frame = circleAction.Frame

    if Spec then
        local Attachment = Spec.Attachment
        local Part = Spec.Part
        local WorldPosition = Spec.WorldPosition
            or Attachment ~= nil and Attachment.WorldPosition
            or Part ~= nil and Part.Position
            or vector
        local v19, visible = CurrentCamera:WorldToScreenPoint(WorldPosition)

        Frame.Visible = visible

        if visible then
            Spec.ScreenPosition = Vector3.new(v19.X, v19.Y, 0)
            Frame.Position = UDim2.new(0, v19.X, 0, v19.Y) - UDim2.new(
                0,
                Frame.AbsoluteSize.X * 0.5,
                0,
                Frame.AbsoluteSize.Y * 0.5
            )
            Frame.Help.Text = Spec.Name or ""
            Frame.Help.Visible = Spec.Name ~= nil
            Frame.ExtraHelp.Text = Spec.Hint or ""
            Frame.ExtraHelp.Visible = Spec.Hint ~= nil

            if Spec.Hint ~= nil then
                Frame.ExtraHelp.TextStrokeColor3 = Spec.HintColor or Color3.new(0, 0, 0)
            end
        end
    else
        Frame.Visible = false
    end

    animation.Update(Group, p19)
end

local v1 = false

local function TouchStarted(input)
    local Spec = circleAction.Spec

    if not Spec then
        return
    end

    local ScreenPosition = Spec.ScreenPosition

    if not ScreenPosition then
        return false
    end

    if not ((input.Position - ScreenPosition).Magnitude < circleAction.Frame.AbsoluteSize.X * 0.5) then
        return false
    end

    v1 = true
    Press()

    return true
end

local function TouchEnded(_)
    if not v1 then
        return
    end

    v1 = false
    Release()
end

local v2

local function InputBegan(input, gameProcessed)
    if gameProcessed then
        return
    end

    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        local Spec = circleAction.Spec
        local v20

        if not Spec then
            v20 = nil
        else
            local ScreenPosition = Spec.ScreenPosition

            if ScreenPosition and (input.Position - ScreenPosition).Magnitude < circleAction.Frame.AbsoluteSize.X * 0.5 then
                v1 = true
                Press()
                v20 = true
            else
                v20 = false
            end
        end

        if v20 then
            v2 = Enum.UserInputType.MouseButton1
        end
    end
end

local function InputEnded(input, gameProcessed)
    if gameProcessed then
        return
    end

    if input.UserInputType == Enum.UserInputType.MouseButton1 and v2 == Enum.UserInputType.MouseButton1 then
        if not v1 then
            return
        end

        v1 = false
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
