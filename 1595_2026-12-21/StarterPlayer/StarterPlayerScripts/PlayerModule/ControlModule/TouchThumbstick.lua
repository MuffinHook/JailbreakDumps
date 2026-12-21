game:GetService("Players")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
UserSettings():GetService("UserGameSettings")
local ok, result = pcall(function()
    return UserSettings():IsUserFeatureEnabled("UserClampClassicThumbstick")
end)
local v1 = ok and result
local BaseCharacterController = require(script.Parent:WaitForChild("BaseCharacterController"))
local self = setmetatable({}, BaseCharacterController)

self.__index = self

function self.new()
    local v2 = setmetatable(BaseCharacterController.new(), self)

    v2.isFollowStick = false
    v2.thumbstickFrame = nil
    v2.moveTouchObject = nil
    v2.onTouchMovedConn = nil
    v2.onTouchEndedConn = nil
    v2.screenPos = nil
    v2.stickImage = nil
    v2.thumbstickSize = nil

    return v2
end

function self:Enable(enabled: boolean?, parent)
    if enabled == nil then
        return false
    end

    enabled = if enabled then true else false

    if self.enabled == enabled then
        return true
    end

    self.moveVector = Vector3.new(0, 0, 0)
    self.isJumping = false

    if enabled then
        if not self.thumbstickFrame then
            self:Create(parent)
        end

        self.thumbstickFrame.Visible = true
    else
        self.thumbstickFrame.Visible = false
        self:OnInputEnded()
    end

    self.enabled = enabled
end

function self:OnInputEnded()
    self.thumbstickFrame.Position = self.screenPos
    self.stickImage.Position = UDim2.new(
        0,
        self.thumbstickFrame.Size.X.Offset / 2 - self.thumbstickSize / 4,
        0,
        self.thumbstickFrame.Size.Y.Offset / 2 - self.thumbstickSize / 4
    )
    self.moveVector = Vector3.new(0, 0, 0)
    self.isJumping = false
    self.thumbstickFrame.Position = self.screenPos
    self.moveTouchObject = nil
end

function self.Create(p3, parent)
    if p3.thumbstickFrame then
        p3.thumbstickFrame:Destroy()
        p3.thumbstickFrame = nil

        if p3.onTouchMovedConn then
            p3.onTouchMovedConn:Disconnect()
            p3.onTouchMovedConn = nil
        end

        if p3.onTouchEndedConn then
            p3.onTouchEndedConn:Disconnect()
            p3.onTouchEndedConn = nil
        end

        if p3.absoluteSizeChangedConn then
            p3.absoluteSizeChangedConn:Disconnect()
            p3.absoluteSizeChangedConn = nil
        end
    end

    p3.thumbstickFrame = Instance.new("Frame")
    p3.thumbstickFrame.Name = "ThumbstickFrame"
    p3.thumbstickFrame.Active = true
    p3.thumbstickFrame.Visible = false
    p3.thumbstickFrame.BackgroundTransparency = 1

    local ImageLabel = Instance.new("ImageLabel")

    ImageLabel.Name = "OuterImage"
    ImageLabel.Image = "rbxasset://textures/ui/TouchControlsSheet.png"
    ImageLabel.ImageRectOffset = Vector2.new()
    ImageLabel.ImageRectSize = Vector2.new(220, 220)
    ImageLabel.BackgroundTransparency = 1
    ImageLabel.Position = UDim2.new(0, 0, 0, 0)
    p3.stickImage = Instance.new("ImageLabel")
    p3.stickImage.Name = "StickImage"
    p3.stickImage.Image = "rbxasset://textures/ui/TouchControlsSheet.png"
    p3.stickImage.ImageRectOffset = Vector2.new(220, 0)
    p3.stickImage.ImageRectSize = Vector2.new(111, 111)
    p3.stickImage.BackgroundTransparency = 1
    p3.stickImage.ZIndex = 2

    local function ResizeThumbstick()
        local v4 = math.min(parent.AbsoluteSize.X, parent.AbsoluteSize.Y) <= 500

        p3.thumbstickSize = if v4 then 70 else 120
        p3.screenPos = v4 and UDim2.new(0, p3.thumbstickSize / 2 - 10, 1, -p3.thumbstickSize - 20)
            or UDim2.new(0, p3.thumbstickSize / 2, 1, -p3.thumbstickSize * 1.75)
        p3.thumbstickFrame.Size = UDim2.new(0, p3.thumbstickSize, 0, p3.thumbstickSize)
        p3.thumbstickFrame.Position = p3.screenPos
        ImageLabel.Size = UDim2.new(0, p3.thumbstickSize, 0, p3.thumbstickSize)
        p3.stickImage.Size = UDim2.new(0, p3.thumbstickSize / 2, 0, p3.thumbstickSize / 2)
        p3.stickImage.Position = UDim2.new(
            0,
            p3.thumbstickSize / 2 - p3.thumbstickSize / 4,
            0,
            p3.thumbstickSize / 2 - p3.thumbstickSize / 4
        )
    end

    ResizeThumbstick()
    p3.absoluteSizeChangedConn = parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(ResizeThumbstick)
    ImageLabel.Parent = p3.thumbstickFrame
    p3.stickImage.Parent = p3.thumbstickFrame

    local v3

    local function DoMove(p4: Vector2)
        local v5 = p4 / (p3.thumbstickSize / 2)
        local magnitude = v5.magnitude
        local moveVector

        if magnitude < 0.05 then
            moveVector = Vector3.new()
        else
            local v6 = if v1 then v5.unit * math.min(1, (magnitude - 0.05) / 0.95) else v5.unit * ((magnitude - 0.05) / 0.95)

            moveVector = Vector3.new(v6.X, 0, v6.Y)
        end

        p3.moveVector = moveVector
    end

    local function MoveStick(position: vector)
        local vector2 = Vector2.new(position.X - v3.X, position.Y - v3.Y)
        local magnitude = vector2.magnitude
        local v7 = p3.thumbstickFrame.AbsoluteSize.X / 2

        if p3.isFollowStick and v7 < magnitude then
            local v8 = vector2.unit * v7

            p3.thumbstickFrame.Position = UDim2.new(
                0,
                position.X - p3.thumbstickFrame.AbsoluteSize.X / 2 - v8.X,
                0,
                position.Y - p3.thumbstickFrame.AbsoluteSize.Y / 2 - v8.Y
            )
        else
            local v9 = math.min(magnitude, v7)

            vector2 = vector2.unit * v9
        end

        p3.stickImage.Position = UDim2.new(
            0,
            vector2.X + p3.stickImage.AbsoluteSize.X / 2,
            0,
            vector2.Y + p3.stickImage.AbsoluteSize.Y / 2
        )
    end

    p3.thumbstickFrame.InputBegan:Connect(function(moveTouchObject)
        if p3.moveTouchObject
            or moveTouchObject.UserInputType ~= Enum.UserInputType.Touch
            or moveTouchObject.UserInputState ~= Enum.UserInputState.Begin then
            return
        end

        p3.moveTouchObject = moveTouchObject
        p3.thumbstickFrame.Position = UDim2.new(
            0,
            moveTouchObject.Position.X - p3.thumbstickFrame.Size.X.Offset / 2,
            0,
            moveTouchObject.Position.Y - p3.thumbstickFrame.Size.Y.Offset / 2
        )
        v3 = Vector2.new(
            p3.thumbstickFrame.AbsolutePosition.X + p3.thumbstickFrame.AbsoluteSize.X / 2,
            p3.thumbstickFrame.AbsolutePosition.Y + p3.thumbstickFrame.AbsoluteSize.Y / 2
        )

        Vector2.new(moveTouchObject.Position.X - v3.X, moveTouchObject.Position.Y - v3.Y)
    end)
    p3.onTouchMovedConn = UserInputService.TouchMoved:Connect(function(p5, _: boolean)
        if p5 == p3.moveTouchObject then
            v3 = Vector2.new(
                p3.thumbstickFrame.AbsolutePosition.X + p3.thumbstickFrame.AbsoluteSize.X / 2,
                p3.thumbstickFrame.AbsolutePosition.Y + p3.thumbstickFrame.AbsoluteSize.Y / 2
            )

            local v10 = Vector2.new(p5.Position.X - v3.X, p5.Position.Y - v3.Y) / (p3.thumbstickSize / 2)
            local magnitude = v10.magnitude
            local moveVector

            if magnitude < 0.05 then
                moveVector = Vector3.new()
            else
                local v11 = if v1 then v10.unit * math.min(1, (magnitude - 0.05) / 0.95) else v10.unit * ((magnitude - 0.05) / 0.95)

                moveVector = Vector3.new(v11.X, 0, v11.Y)
            end

            p3.moveVector = moveVector
            MoveStick(p5.Position)
        end
    end)
    p3.onTouchEndedConn = UserInputService.TouchEnded:Connect(function(hit, _)
        if hit == p3.moveTouchObject then
            p3:OnInputEnded()
        end
    end)
    GuiService.MenuOpened:Connect(function()
        if p3.moveTouchObject then
            p3:OnInputEnded()
        end
    end)
    p3.thumbstickFrame.Parent = parent
end

return self
