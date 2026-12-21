local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local BaseCharacterController = require(script.Parent:WaitForChild("BaseCharacterController"))
local self = setmetatable({}, BaseCharacterController)

self.__index = self

local ok, result = pcall(function()
    return UserSettings():IsUserFeatureEnabled("UserFixTouchJumpBug2")
end)
local v1 = ok and result

function self.new()
    local v2 = setmetatable(BaseCharacterController.new(), self)

    v2.parentUIFrame = nil
    v2.jumpButton = nil
    v2.characterAddedConn = nil
    v2.humanoidStateEnabledChangedConn = nil
    v2.humanoidJumpPowerConn = nil
    v2.humanoidParentConn = nil
    v2.externallyEnabled = false
    v2.jumpPower = 0
    v2.jumpStateEnabled = true
    v2.isJumping = false
    v2.humanoid = nil

    return v2
end

function self:EnableButton(externallyEnabled)
    if externallyEnabled then
        if not self.jumpButton then
            self:Create()
        end

        local Character = Players.LocalPlayer.Character
            and Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")

        if Character and self.externallyEnabled and self.externallyEnabled and Character.JumpPower > 0 then
            self.jumpButton.Visible = true
        end
    else
        self.jumpButton.Visible = false

        if v1 then
            self.touchObject = nil
        end

        self.isJumping = false
        self.jumpButton.ImageRectOffset = Vector2.new(1, 146)
    end
end

function self:UpdateEnabled()
    if self.jumpPower > 0 and self.jumpStateEnabled then
        self:EnableButton(true)
    else
        self:EnableButton(false)
    end
end

function self:HumanoidChanged(p4)
    local Character = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")

    if Character then
        if p4 == "JumpPower" then
            self.jumpPower = Character.JumpPower
            self:UpdateEnabled()
        elseif p4 == "Parent" and not Character.Parent then
            self.humanoidChangeConn:Disconnect()
        end
    end
end

function self:HumanoidStateEnabledChanged(humanoidStateType, jumpStateEnabled)
    if humanoidStateType == Enum.HumanoidStateType.Jumping then
        self.jumpStateEnabled = jumpStateEnabled
        self:UpdateEnabled()
    end
end

function self:CharacterAdded(character)
    if self.humanoidChangeConn then
        self.humanoidChangeConn:Disconnect()
        self.humanoidChangeConn = nil
    end

    self.humanoid = character:FindFirstChildOfClass("Humanoid")

    while not self.humanoid do
        character.ChildAdded:wait()
        self.humanoid = character:FindFirstChildOfClass("Humanoid")
    end

    self.humanoidJumpPowerConn = self.humanoid:GetPropertyChangedSignal("JumpPower"):Connect(function()
        self.jumpPower = self.humanoid.JumpPower
        self:UpdateEnabled()
    end)
    self.humanoidParentConn = self.humanoid:GetPropertyChangedSignal("Parent"):Connect(function()
        if not self.humanoid.Parent then
            self.humanoidJumpPowerConn:Disconnect()
            self.humanoidJumpPowerConn = nil
            self.humanoidParentConn:Disconnect()
            self.humanoidParentConn = nil
        end
    end)
    self.humanoidStateEnabledChangedConn = self.humanoid.StateEnabledChanged:Connect(function(humanoidStateType, jumpStateEnabled)
        self:HumanoidStateEnabledChanged(humanoidStateType, jumpStateEnabled)
    end)
    self.jumpPower = self.humanoid.JumpPower
    self.jumpStateEnabled = self.humanoid:GetStateEnabled(Enum.HumanoidStateType.Jumping)
    self:UpdateEnabled()
end

function self:SetupCharacterAddedFunction()
    self.characterAddedConn = Players.LocalPlayer.CharacterAdded:Connect(function(character)
        self:CharacterAdded(character)
    end)

    if Players.LocalPlayer.Character then
        self:CharacterAdded(Players.LocalPlayer.Character)
    end
end

function self:Enable(externallyEnabled, parentUIFrame)
    if parentUIFrame then
        self.parentUIFrame = parentUIFrame
    end

    self.externallyEnabled = externallyEnabled
    self:EnableButton(externallyEnabled)
end

function self.Create(p9)
    if not p9.parentUIFrame then
        return
    end

    if p9.jumpButton then
        p9.jumpButton:Destroy()
        p9.jumpButton = nil
    end

    if p9.absoluteSizeChangedConn then
        p9.absoluteSizeChangedConn:Disconnect()
        p9.absoluteSizeChangedConn = nil
    end

    p9.jumpButton = Instance.new("ImageButton")
    p9.jumpButton.Name = "JumpButton"
    p9.jumpButton.Visible = false
    p9.jumpButton.BackgroundTransparency = 1
    p9.jumpButton.Image = "rbxasset://textures/ui/Input/TouchControlsSheetV2.png"
    p9.jumpButton.ImageRectOffset = Vector2.new(1, 146)
    p9.jumpButton.ImageRectSize = Vector2.new(144, 144)

    local function ResizeJumpButton()
        local v3 = math.min(p9.parentUIFrame.AbsoluteSize.x, p9.parentUIFrame.AbsoluteSize.y) <= 500
        local v4 = if v3 then 70 else 120

        p9.jumpButton.Size = UDim2.new(0, v4, 0, v4)
        p9.jumpButton.Position = v3 and UDim2.new(1, -(v4 * 1.5 - 10), 1, -v4 - 20)
            or UDim2.new(1, -(v4 * 1.5 - 10), 1, -v4 * 1.75)
    end

    ResizeJumpButton()
    p9.absoluteSizeChangedConn = p9.parentUIFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(ResizeJumpButton)
    p9.touchObject = nil
    p9.jumpButton.InputBegan:connect(function(touchObject)
        if p9.touchObject
            or touchObject.UserInputType ~= Enum.UserInputType.Touch
            or touchObject.UserInputState ~= Enum.UserInputState.Begin then
            return
        end

        p9.touchObject = touchObject
        p9.jumpButton.ImageRectOffset = Vector2.new(146, 146)
        p9.isJumping = true
    end)

    local function v5()
        p9.touchObject = nil
        p9.isJumping = false
        p9.jumpButton.ImageRectOffset = Vector2.new(1, 146)
    end

    p9.jumpButton.InputEnded:connect(function(input)
        if input == p9.touchObject then
            p9.touchObject = nil
            p9.isJumping = false
            p9.jumpButton.ImageRectOffset = Vector2.new(1, 146)
        end
    end)
    GuiService.MenuOpened:connect(function()
        if p9.touchObject then
            p9.touchObject = nil
            p9.isJumping = false
            p9.jumpButton.ImageRectOffset = Vector2.new(1, 146)
        end
    end)

    if not p9.characterAddedConn then
        p9:SetupCharacterAddedFunction()
    end

    p9.jumpButton.Parent = p9.parentUIFrame
end

return self
