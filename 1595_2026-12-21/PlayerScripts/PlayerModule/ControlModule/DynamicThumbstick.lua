local Value = Enum.ContextActionPriority.High.Value
local t1 = { 0.10999999999999999, 0.30000000000000004, 0.4, 0.5, 0.6, 0.7, 0.75 }
local count = #t1
local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ok, result = pcall(function()
    return UserSettings():IsUserFeatureEnabled("UserDynamicThumbstickMoveOverButtons2")
end)
local v1 = ok and result
local ok2, result2 = pcall(function()
    return UserSettings():IsUserFeatureEnabled("UserDynamicThumbstickSafeAreaUpdate")
end)
local v2 = ok2 and result2
local LocalPlayer = Players.LocalPlayer

if not LocalPlayer then
    Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    LocalPlayer = Players.LocalPlayer
end

local BaseCharacterController = require(script.Parent:WaitForChild("BaseCharacterController"))
local self = setmetatable({}, BaseCharacterController)

self.__index = self

function self.new()
    local v3 = setmetatable(BaseCharacterController.new(), self)

    v3.moveTouchObject = nil
    v3.moveTouchLockedIn = false
    v3.moveTouchFirstChanged = false
    v3.moveTouchStartPosition = nil
    v3.startImage = nil
    v3.endImage = nil
    v3.middleImages = {}
    v3.startImageFadeTween = nil
    v3.endImageFadeTween = nil
    v3.middleImageFadeTweens = {}
    v3.isFirstTouch = true
    v3.thumbstickFrame = nil
    v3.onRenderSteppedConn = nil
    v3.fadeInAndOutBalance = 0.5
    v3.fadeInAndOutHalfDuration = 0.3
    v3.hasFadedBackgroundInPortrait = false
    v3.hasFadedBackgroundInLandscape = false
    v3.tweenInAlphaStart = nil
    v3.tweenOutAlphaStart = nil

    return v3
end

function self:GetIsJumping()
    local isJumping = self.isJumping

    self.isJumping = false

    return isJumping
end

function self:Enable(p3: boolean?, parent)
    if p3 == nil then
        return false
    end

    p3 = if p3 then true else false

    if self.enabled == p3 then
        return true
    end

    if p3 then
        if not self.thumbstickFrame then
            self:Create(parent)
        end

        self:BindContextActions()
    else
        if v1 then
            self:UnbindContextActions()
        else
            ContextActionService:UnbindAction("DynamicThumbstickAction")
        end

        self:OnInputEnded()
    end

    self.enabled = p3
    self.thumbstickFrame.Visible = p3

    return nil
end

function self:OnInputEnded()
    self.moveTouchObject = nil
    self.moveVector = Vector3.new(0, 0, 0)
    self:FadeThumbstick(false)
end

function self:FadeThumbstick(p6: boolean?)
    if not p6 and self.moveTouchObject or self.isFirstTouch then
        return
    end

    if self.startImageFadeTween then
        self.startImageFadeTween:Cancel()
    end

    if self.endImageFadeTween then
        self.endImageFadeTween:Cancel()
    end

    for i = 1, #self.middleImages do
        if self.middleImageFadeTweens[i] then
            self.middleImageFadeTweens[i]:Cancel()
        end
    end

    if p6 then
        self.startImageFadeTween = TweenService:Create(self.startImage, tweenInfo, {
            ImageTransparency = 0
        })
        self.startImageFadeTween:Play()
        self.endImageFadeTween = TweenService:Create(self.endImage, tweenInfo, {
            ImageTransparency = 0.2
        })
        self.endImageFadeTween:Play()

        for i = 1, #self.middleImages do
            self.middleImageFadeTweens[i] = TweenService:Create(self.middleImages[i], tweenInfo, {
                ImageTransparency = t1[i]
            })
            self.middleImageFadeTweens[i]:Play()
        end

        return
    end

    self.startImageFadeTween = TweenService:Create(self.startImage, tweenInfo, {
        ImageTransparency = 1
    })
    self.startImageFadeTween:Play()
    self.endImageFadeTween = TweenService:Create(self.endImage, tweenInfo, {
        ImageTransparency = 1
    })
    self.endImageFadeTween:Play()

    for i = 1, #self.middleImages do
        self.middleImageFadeTweens[i] = TweenService:Create(self.middleImages[i], tweenInfo, {
            ImageTransparency = 1
        })
        self.middleImageFadeTweens[i]:Play()
    end
end

function self:FadeThumbstickFrame(p8: number, fadeInAndOutBalance: number)
    self.fadeInAndOutHalfDuration = p8 * 0.5
    self.fadeInAndOutBalance = fadeInAndOutBalance
    self.tweenInAlphaStart = tick()
end

function self:InputInFrame(moveTouchObject)
    local AbsolutePosition = self.thumbstickFrame.AbsolutePosition
    local v4 = AbsolutePosition + self.thumbstickFrame.AbsoluteSize
    local Position = moveTouchObject.Position

    if Position.X >= AbsolutePosition.X
        and Position.Y >= AbsolutePosition.Y
        and Position.X <= v4.X
        and Position.Y <= v4.Y then
        return true
    end

    return false
end

function self:DoFadeInBackground()
    local PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local v5 = false

    if PlayerGui then
        if PlayerGui.CurrentScreenOrientation == Enum.ScreenOrientation.LandscapeLeft
            or PlayerGui.CurrentScreenOrientation == Enum.ScreenOrientation.LandscapeRight then
            v5 = self.hasFadedBackgroundInLandscape
            self.hasFadedBackgroundInLandscape = true
        elseif PlayerGui.CurrentScreenOrientation == Enum.ScreenOrientation.Portrait then
            v5 = self.hasFadedBackgroundInPortrait
            self.hasFadedBackgroundInPortrait = true
        end
    end

    if not v5 then
        self.fadeInAndOutHalfDuration = 0.3
        self.fadeInAndOutBalance = 0.5
        self.tweenInAlphaStart = tick()
    end
end

function self:DoMove(p12: vector)
    local moveVector

    if p12.Magnitude < self.radiusOfDeadZone then
        moveVector = Vector3.new(0, 0, 0)
    else
        local v6 = p12.Unit * (1 - math.max(0, (self.radiusOfMaxSpeed - p12.Magnitude) / self.radiusOfMaxSpeed))

        moveVector = Vector3.new(v6.X, 0, v6.Y)
    end

    self.moveVector = moveVector
end

function self:LayoutMiddleImages(p14: vector, p15: vector)
    local v7 = self.thumbstickSize / 2 + self.middleSize
    local v8 = p15 - p14
    local v9 = v8.Magnitude - self.thumbstickRingSize / 2 - self.middleSize
    local direction = v8.Unit
    local v10 = self.middleSpacing * count
    local middleSpacing = self.middleSpacing

    if v10 < v9 then
        middleSpacing = v9 / count
    end

    for i = 1, count do
        local middleImage = self.middleImages[i]
        local v11 = v7 + middleSpacing * (i - 2)
        local v12 = v7 + middleSpacing * (i - 1)

        if v11 < v9 then
            local v13 = p15 - direction * v12
            local v14 = math.clamp(1 - (v12 - v9) / middleSpacing, 0, 1)

            middleImage.Visible = true
            middleImage.Position = UDim2.new(0, v13.X, 0, v13.Y)
            middleImage.Size = UDim2.new(0, self.middleSize * v14, 0, self.middleSize * v14)
        else
            middleImage.Visible = false
        end
    end
end

function self:MoveStick(position)
    local v15 = Vector2.new(self.moveTouchStartPosition.X, self.moveTouchStartPosition.Y) - self.thumbstickFrame.AbsolutePosition
    local v16 = Vector2.new(position.X, position.Y) - self.thumbstickFrame.AbsolutePosition

    self.endImage.Position = UDim2.new(0, v16.X, 0, v16.Y)
    self:LayoutMiddleImages(v15, v16)
end

function self:BindContextActions()
    local function inputBegan(moveTouchObject)
        if self.moveTouchObject or not self:InputInFrame(moveTouchObject) then
            return Enum.ContextActionResult.Pass
        end

        if self.isFirstTouch then
            self.isFirstTouch = false

            local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0)

            TweenService:Create(self.startImage, tweenInfo, {
                Size = UDim2.new(0, 0, 0, 0)
            }):Play()
            TweenService:Create(self.endImage, tweenInfo, {
                Size = UDim2.new(0, self.thumbstickSize, 0, self.thumbstickSize),
                ImageColor3 = Color3.new(0, 0, 0)
            }):Play()
        end

        self.moveTouchLockedIn = false
        self.moveTouchObject = moveTouchObject
        self.moveTouchStartPosition = moveTouchObject.Position
        self.moveTouchFirstChanged = true
        self:DoFadeInBackground()

        return Enum.ContextActionResult.Pass
    end

    local function inputChanged(moveTouchObject)
        if moveTouchObject ~= self.moveTouchObject then
            return Enum.ContextActionResult.Pass
        end

        if self.moveTouchFirstChanged then
            self.moveTouchFirstChanged = false

            local vector2 = Vector2.new(
                moveTouchObject.Position.X - self.thumbstickFrame.AbsolutePosition.X,
                moveTouchObject.Position.Y - self.thumbstickFrame.AbsolutePosition.Y
            )

            self.startImage.Visible = true
            self.startImage.Position = UDim2.new(0, vector2.X, 0, vector2.Y)
            self.endImage.Visible = true
            self.endImage.Position = self.startImage.Position
            self:FadeThumbstick(true)
            self:MoveStick(moveTouchObject.Position)
        end

        self.moveTouchLockedIn = true

        local vector2 = Vector2.new(
            moveTouchObject.Position.X - self.moveTouchStartPosition.X,
            moveTouchObject.Position.Y - self.moveTouchStartPosition.Y
        )

        if math.abs(vector2.X) > 0 or math.abs(vector2.Y) > 0 then
            self:DoMove(vector2)
            self:MoveStick(moveTouchObject.Position)
        end

        return Enum.ContextActionResult.Sink
    end

    local function inputEnded(p18)
        if p18 == self.moveTouchObject then
            self:OnInputEnded()

            if self.moveTouchLockedIn then
                return Enum.ContextActionResult.Sink
            end
        end

        return Enum.ContextActionResult.Pass
    end

    local function handleInput(_, userInputState, inputObject)
        if userInputState == Enum.UserInputState.Begin then
            return (inputBegan(inputObject))
        end

        if userInputState == Enum.UserInputState.Change then
            if v1 then
                if inputObject == self.moveTouchObject then
                    return Enum.ContextActionResult.Sink
                end

                return Enum.ContextActionResult.Pass
            end

            return inputChanged(inputObject)
        end

        if userInputState == Enum.UserInputState.End then
            if inputObject == self.moveTouchObject then
                self:OnInputEnded()

                if self.moveTouchLockedIn then
                    return Enum.ContextActionResult.Sink
                end
            end

            return Enum.ContextActionResult.Pass
        end

        if userInputState == Enum.UserInputState.Cancel then
            self:OnInputEnded()
        end
    end

    ContextActionService:BindActionAtPriority(
        "DynamicThumbstickAction",
        handleInput,
        false,
        Value,
        Enum.UserInputType.Touch
    )

    if v1 then
        self.TouchMovedCon = UserInputService.TouchMoved:Connect(function(moveTouchObject, _: boolean)
            inputChanged(moveTouchObject)
        end)
    end
end

function self:UnbindContextActions()
    ContextActionService:UnbindAction("DynamicThumbstickAction")

    if self.TouchMovedCon then
        self.TouchMovedCon:Disconnect()
    end
end

function self.Create(p22: table, parent)
    if p22.thumbstickFrame then
        p22.thumbstickFrame:Destroy()
        p22.thumbstickFrame = nil

        if p22.onRenderSteppedConn then
            p22.onRenderSteppedConn:Disconnect()
            p22.onRenderSteppedConn = nil
        end

        if p22.absoluteSizeChangedConn then
            p22.absoluteSizeChangedConn:Disconnect()
            p22.absoluteSizeChangedConn = nil
        end
    end

    local v17 = if v2 then 100 else 0

    local function layoutThumbstickFrame(p23: boolean)
        if p23 then
            p22.thumbstickFrame.Size = UDim2.new(1, v17, 0.4, v17)
            p22.thumbstickFrame.Position = UDim2.new(0, -v17, 0.6, 0)
        else
            p22.thumbstickFrame.Size = UDim2.new(0.4, v17, 0.6666666666666666, v17)
            p22.thumbstickFrame.Position = UDim2.new(0, -v17, 0.3333333333333333, 0)
        end
    end

    p22.thumbstickFrame = Instance.new("Frame")
    p22.thumbstickFrame.BorderSizePixel = 0
    p22.thumbstickFrame.Name = "DynamicThumbstickFrame"
    p22.thumbstickFrame.Visible = false
    p22.thumbstickFrame.BackgroundTransparency = 1
    p22.thumbstickFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    p22.thumbstickFrame.Active = false
    p22.thumbstickFrame.Size = UDim2.new(0.4, v17, 0.6666666666666666, v17)
    p22.thumbstickFrame.Position = UDim2.new(0, -v17, 0.3333333333333333, 0)
    p22.startImage = Instance.new("ImageLabel")
    p22.startImage.Name = "ThumbstickStart"
    p22.startImage.Visible = true
    p22.startImage.BackgroundTransparency = 1
    p22.startImage.Image = "rbxasset://textures/ui/Input/TouchControlsSheetV2.png"
    p22.startImage.ImageRectOffset = Vector2.new(1, 1)
    p22.startImage.ImageRectSize = Vector2.new(144, 144)
    p22.startImage.ImageColor3 = Color3.new(0, 0, 0)
    p22.startImage.AnchorPoint = Vector2.new(0.5, 0.5)
    p22.startImage.ZIndex = 10
    p22.startImage.Parent = p22.thumbstickFrame
    p22.endImage = Instance.new("ImageLabel")
    p22.endImage.Name = "ThumbstickEnd"
    p22.endImage.Visible = true
    p22.endImage.BackgroundTransparency = 1
    p22.endImage.Image = "rbxasset://textures/ui/Input/TouchControlsSheetV2.png"
    p22.endImage.ImageRectOffset = Vector2.new(1, 1)
    p22.endImage.ImageRectSize = Vector2.new(144, 144)
    p22.endImage.AnchorPoint = Vector2.new(0.5, 0.5)
    p22.endImage.ZIndex = 10
    p22.endImage.Parent = p22.thumbstickFrame

    for i = 1, count do
        p22.middleImages[i] = Instance.new("ImageLabel")
        p22.middleImages[i].Name = "ThumbstickMiddle"
        p22.middleImages[i].Visible = false
        p22.middleImages[i].BackgroundTransparency = 1
        p22.middleImages[i].Image = "rbxasset://textures/ui/Input/TouchControlsSheetV2.png"
        p22.middleImages[i].ImageRectOffset = Vector2.new(1, 1)
        p22.middleImages[i].ImageRectSize = Vector2.new(144, 144)
        p22.middleImages[i].ImageTransparency = t1[i]
        p22.middleImages[i].AnchorPoint = Vector2.new(0.5, 0.5)
        p22.middleImages[i].ZIndex = 9
        p22.middleImages[i].Parent = p22.thumbstickFrame
    end

    local function ResizeThumbstick()
        local AbsoluteSize = parent.AbsoluteSize

        if math.min(AbsoluteSize.X, AbsoluteSize.Y) > 500 then
            p22.thumbstickSize = 90
            p22.thumbstickRingSize = 40
            p22.middleSize = 20
            p22.middleSpacing = 28
            p22.radiusOfDeadZone = 4
            p22.radiusOfMaxSpeed = 40
        else
            p22.thumbstickSize = 45
            p22.thumbstickRingSize = 20
            p22.middleSize = 10
            p22.middleSpacing = 14
            p22.radiusOfDeadZone = 2
            p22.radiusOfMaxSpeed = 20
        end

        p22.startImage.Position = UDim2.new(
            0,
            p22.thumbstickRingSize * 3.3 + v17,
            1,
            -p22.thumbstickRingSize * 2.8 - v17
        )
        p22.startImage.Size = UDim2.new(0, p22.thumbstickRingSize * 3.7, 0, p22.thumbstickRingSize * 3.7)
        p22.endImage.Position = p22.startImage.Position
        p22.endImage.Size = UDim2.new(0, p22.thumbstickSize * 0.8, 0, p22.thumbstickSize * 0.8)
    end

    ResizeThumbstick()
    p22.absoluteSizeChangedConn = parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(ResizeThumbstick)

    local connection

    local function onCurrentCameraChanged()
        if connection then
            connection:Disconnect()
            connection = nil
        end

        local CurrentCamera = workspace.CurrentCamera

        if CurrentCamera then
            local function onViewportSizeChanged()
                local ViewportSize = CurrentCamera.ViewportSize
                local v20 = ViewportSize.X < ViewportSize.Y

                layoutThumbstickFrame(v20)
            end

            connection = CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(onViewportSizeChanged)

            local ViewportSize = CurrentCamera.ViewportSize
            local v19 = ViewportSize.X < ViewportSize.Y

            layoutThumbstickFrame(v19)
        end
    end

    workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(onCurrentCameraChanged)

    if workspace.CurrentCamera then
        onCurrentCameraChanged()
    end

    p22.moveTouchStartPosition = nil
    p22.startImageFadeTween = nil
    p22.endImageFadeTween = nil
    p22.middleImageFadeTweens = {}
    p22.onRenderSteppedConn = RunService.RenderStepped:Connect(function()
        if p22.tweenInAlphaStart ~= nil then
            local v21 = tick() - p22.tweenInAlphaStart
            local duration = p22.fadeInAndOutHalfDuration * 2 * p22.fadeInAndOutBalance

            p22.thumbstickFrame.BackgroundTransparency = 1 - math.min(v21 / duration, 1) * 0.35

            if duration < v21 then
                p22.tweenOutAlphaStart = tick()
                p22.tweenInAlphaStart = nil
            end
        elseif p22.tweenOutAlphaStart ~= nil then
            local v22 = tick() - p22.tweenOutAlphaStart
            local duration = p22.fadeInAndOutHalfDuration * 2 - p22.fadeInAndOutHalfDuration * 2 * p22.fadeInAndOutBalance

            p22.thumbstickFrame.BackgroundTransparency = math.min(v22 / duration, 1) * 0.35 + 0.65

            if duration < v22 then
                p22.tweenOutAlphaStart = nil
            end
        end
    end)
    p22.onTouchEndedConn = UserInputService.TouchEnded:connect(function(hit)
        if hit == p22.moveTouchObject then
            p22:OnInputEnded()
        end
    end)
    GuiService.MenuOpened:connect(function()
        if p22.moveTouchObject then
            p22:OnInputEnded()
        end
    end)

    local PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")

    while not PlayerGui do
        LocalPlayer.ChildAdded:wait()
        PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    end

    local connection2
    local v18 = PlayerGui.CurrentScreenOrientation == Enum.ScreenOrientation.LandscapeLeft
        or PlayerGui.CurrentScreenOrientation == Enum.ScreenOrientation.LandscapeRight

    local function longShowBackground()
        p22.fadeInAndOutHalfDuration = 2.5
        p22.fadeInAndOutBalance = 0.05
        p22.tweenInAlphaStart = tick()
    end

    connection2 = PlayerGui:GetPropertyChangedSignal("CurrentScreenOrientation"):Connect(function()
        if v18 and PlayerGui.CurrentScreenOrientation == Enum.ScreenOrientation.Portrait then
            connection2:disconnect()
            p22.fadeInAndOutHalfDuration = 2.5
            p22.fadeInAndOutBalance = 0.05
            p22.tweenInAlphaStart = tick()

            if v18 then
                p22.hasFadedBackgroundInPortrait = true
            else
                p22.hasFadedBackgroundInLandscape = true
            end
        elseif not v18 and PlayerGui.CurrentScreenOrientation ~= Enum.ScreenOrientation.Portrait then
            connection2:disconnect()
            p22.fadeInAndOutHalfDuration = 2.5
            p22.fadeInAndOutBalance = 0.05
            p22.tweenInAlphaStart = tick()

            if v18 then
                p22.hasFadedBackgroundInPortrait = true
            else
                p22.hasFadedBackgroundInLandscape = true
            end
        end
    end)
    p22.thumbstickFrame.Parent = parent

    if game:IsLoaded() then
        p22.fadeInAndOutHalfDuration = 2.5
        p22.fadeInAndOutBalance = 0.05
        p22.tweenInAlphaStart = tick()
    else
        coroutine.wrap(function()
            game.Loaded:Wait()
            p22.fadeInAndOutHalfDuration = 2.5
            p22.fadeInAndOutBalance = 0.05
            p22.tweenInAlphaStart = tick()
        end)()
    end
end

return self
