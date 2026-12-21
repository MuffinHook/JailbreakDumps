local t1 = {}

t1.__index = t1

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local VRService = game:GetService("VRService")
local CommonUtils = script.Parent:WaitForChild("CommonUtils")
local FlagUtil = require(CommonUtils:WaitForChild("FlagUtil"))
local Keyboard = require(script:WaitForChild("Keyboard"))
local Gamepad = require(script:WaitForChild("Gamepad"))
local DynamicThumbstick = require(script:WaitForChild("DynamicThumbstick"))
local UserUpdateInputConnections = FlagUtil.getUserFlag("UserUpdateInputConnections")
local ok, result = pcall(function()
    return UserSettings():IsUserFeatureEnabled("UserDynamicThumbstickSafeAreaUpdate")
end)
local v1 = ok and result
local ok2, result2 = pcall(function()
    return UserSettings():IsUserFeatureEnabled("UserFixTouchJumpBug2")
end)
local v2 = ok2 and result2
local TouchThumbstick = require(script:WaitForChild("TouchThumbstick"))
local ClickToMoveController = require(script:WaitForChild("ClickToMoveController"))
local TouchJump = require(script:WaitForChild("TouchJump"))
local VehicleController = require(script:WaitForChild("VehicleController"))
local ManualJump = script:WaitForChild("ManualJump")
local Value = Enum.ContextActionPriority.Medium.Value
local t2 = {
    [Enum.TouchMovementMode.DPad] = DynamicThumbstick,
    [Enum.DevTouchMovementMode.DPad] = DynamicThumbstick,
    [Enum.TouchMovementMode.Thumbpad] = DynamicThumbstick,
    [Enum.DevTouchMovementMode.Thumbpad] = DynamicThumbstick,
    [Enum.TouchMovementMode.Thumbstick] = TouchThumbstick,
    [Enum.DevTouchMovementMode.Thumbstick] = TouchThumbstick,
    [Enum.TouchMovementMode.DynamicThumbstick] = DynamicThumbstick,
    [Enum.DevTouchMovementMode.DynamicThumbstick] = DynamicThumbstick,
    [Enum.TouchMovementMode.ClickToMove] = ClickToMoveController,
    [Enum.DevTouchMovementMode.ClickToMove] = ClickToMoveController,
    [Enum.TouchMovementMode.Default] = DynamicThumbstick,
    [Enum.ComputerMovementMode.Default] = Keyboard,
    [Enum.ComputerMovementMode.KeyboardMouse] = Keyboard,
    [Enum.DevComputerMovementMode.KeyboardMouse] = Keyboard,
    [Enum.DevComputerMovementMode.Scriptable] = nil,
    [Enum.ComputerMovementMode.ClickToMove] = ClickToMoveController,
    [Enum.DevComputerMovementMode.ClickToMove] = ClickToMoveController
}
local t3 = {
    [Enum.UserInputType.Keyboard] = Keyboard,
    [Enum.UserInputType.MouseButton1] = Keyboard,
    [Enum.UserInputType.MouseButton2] = Keyboard,
    [Enum.UserInputType.MouseButton3] = Keyboard,
    [Enum.UserInputType.MouseWheel] = Keyboard,
    [Enum.UserInputType.MouseMovement] = Keyboard,
    [Enum.UserInputType.Gamepad1] = Gamepad,
    [Enum.UserInputType.Gamepad2] = Gamepad,
    [Enum.UserInputType.Gamepad3] = Gamepad,
    [Enum.UserInputType.Gamepad4] = Gamepad
}
local lastInputType

function t1.new()
    local self = setmetatable({}, t1)

    self.controllers = {}
    self.activeControlModule = nil
    self.activeController = nil
    self.touchJumpController = nil
    self.moveFunction = Players.LocalPlayer.Move
    self.humanoid = nil
    self.lastInputType = Enum.UserInputType.None
    self.controlsEnabled = true
    self.humanoidSeatedConn = nil
    self.vehicleController = nil
    self.touchControlFrame = nil
    self.currentTorsoAngle = 0
    self.inputMoveVector = Vector3.new(0, 0, 0)
    self.vehicleController = VehicleController.new(Value)
    Players.LocalPlayer.CharacterAdded:Connect(function(character)
        self:OnCharacterAdded(character)
    end)
    Players.LocalPlayer.CharacterRemoving:Connect(function(character)
        self:OnCharacterRemoving(character)
    end)

    if Players.LocalPlayer.Character then
        self:OnCharacterAdded(Players.LocalPlayer.Character)
    end

    RunService:BindToRenderStep("ControlScriptRenderstep", Enum.RenderPriority.Input.Value, function(dt)
        self:OnRenderStepped(dt)
    end)
    UserInputService.LastInputTypeChanged:Connect(function(lastInputType)
        self:OnLastInputTypeChanged(lastInputType)
    end)
    UserGameSettings:GetPropertyChangedSignal("TouchMovementMode"):Connect(function()
        self:OnTouchMovementModeChange()
    end)
    Players.LocalPlayer:GetPropertyChangedSignal("DevTouchMovementMode"):Connect(function()
        self:OnTouchMovementModeChange()
    end)
    UserGameSettings:GetPropertyChangedSignal("ComputerMovementMode"):Connect(function()
        self:OnComputerMovementModeChange()
    end)
    Players.LocalPlayer:GetPropertyChangedSignal("DevComputerMovementMode"):Connect(function()
        self:OnComputerMovementModeChange()
    end)
    self.playerGui = nil
    self.touchGui = nil
    self.playerGuiAddedConn = nil
    GuiService:GetPropertyChangedSignal("TouchControlsEnabled"):Connect(function()
        self:UpdateTouchGuiVisibility()
        self:UpdateActiveControlModuleEnabled()
    end)

    if UserInputService.TouchEnabled then
        self.playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")

        if self.playerGui then
            self:CreateTouchGuiContainer()
        else
            self.playerGuiAddedConn = Players.LocalPlayer.ChildAdded:Connect(function(playerGui)
                if playerGui:IsA("PlayerGui") then
                    self.playerGui = playerGui
                    self:CreateTouchGuiContainer()
                    self.playerGuiAddedConn:Disconnect()
                    self.playerGuiAddedConn = nil
                    self:OnLastInputTypeChanged(UserInputService:GetLastInputType())
                end
            end)

            return self
        end
    end

    self:OnLastInputTypeChanged(UserInputService:GetLastInputType())

    return self
end

function t1:GetMoveVector()
    if self.activeController then
        return self.activeController:GetMoveVector()
    end

    return Vector3.new(0, 0, 0)
end

local function NormalizeAngle(angle)
    angle = (angle + 12.566370614359172) % 6.283185307179586

    if angle > 3.141592653589793 then
        angle -= 6.283185307179586
    end

    return angle
end

local function AverageAngle(p2, p3)
    local v3 = (p3 - p2 + 12.566370614359172) % 6.283185307179586

    if v3 > 3.141592653589793 then
        v3 -= 6.283185307179586
    end

    local v4 = (p2 + v3 / 2 + 12.566370614359172) % 6.283185307179586

    if v4 > 3.141592653589793 then
        v4 -= 6.283185307179586
    end

    return v4
end

function t1:GetEstimatedVRTorsoFrame()
    local UserCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
    local _, ry = UserCFrame:ToEulerAnglesYXZ()

    ry = -ry

    if not VRService:GetUserCFrameEnabled(Enum.UserCFrame.RightHand)
        or not VRService:GetUserCFrameEnabled(Enum.UserCFrame.LeftHand) then
        self.currentTorsoAngle = ry
    else
        local UserCFrame2 = VRService:GetUserCFrame(Enum.UserCFrame.LeftHand)
        local UserCFrame3 = VRService:GetUserCFrame(Enum.UserCFrame.RightHand)
        local v5 = UserCFrame.Position - UserCFrame2.Position
        local v6 = UserCFrame.Position - UserCFrame3.Position
        local v7 = -math.atan2(v5.X, v5.Z)
        local v8 = (-math.atan2(v6.X, v6.Z) - v7 + 12.566370614359172) % 6.283185307179586

        if v8 > 3.141592653589793 then
            v8 -= 6.283185307179586
        end

        local v9 = (v7 + v8 / 2 + 12.566370614359172) % 6.283185307179586

        if v9 > 3.141592653589793 then
            v9 -= 6.283185307179586
        end

        local v10 = (ry - self.currentTorsoAngle + 12.566370614359172) % 6.283185307179586

        if v10 > 3.141592653589793 then
            v10 -= 6.283185307179586
        end

        local v11 = (v9 - self.currentTorsoAngle + 12.566370614359172) % 6.283185307179586

        if v11 > 3.141592653589793 then
            v11 -= 6.283185307179586
        end

        if not (v11 > -1.5707963267948966 and v11 < 1.5707963267948966) then
            v11 = v10
        end

        local v12 = math.min(v11, v10)
        local v13 = math.max(v11, v10)
        local n1 = 0

        if v12 > 0 then
            n1 = v12
        elseif v13 < 0 then
            n1 = v13
        end

        self.currentTorsoAngle = n1 + self.currentTorsoAngle
    end

    return CFrame.new(UserCFrame.Position) * CFrame.fromEulerAnglesYXZ(0, -self.currentTorsoAngle, 0)
end

function t1:GetActiveController()
    return self.activeController
end

function t1:UpdateActiveControlModuleEnabled()
    local function v14()
        self.activeController:Enable(false)

        if v2 and self.touchJumpController then
            self.touchJumpController:Enable(false)
        end

        if self.moveFunction then
            self.moveFunction(Players.LocalPlayer, Vector3.new(0, 0, 0), true)
        end
    end

    local function v15()
        if v2 then
            if self.touchControlFrame and (self.activeControlModule == ClickToMoveController
                or self.activeControlModule == TouchThumbstick
                or self.activeControlModule == DynamicThumbstick) then
                if not self.controllers[TouchJump] then
                    self.controllers[TouchJump] = TouchJump.new()
                end

                self.touchJumpController = self.controllers[TouchJump]
                self.touchJumpController:Enable(true, self.touchControlFrame)
            elseif self.touchJumpController then
                self.touchJumpController:Enable(false)
            end
        end

        if self.activeControlModule == ClickToMoveController then
            self.activeController:Enable(
                true,
                Players.LocalPlayer.DevComputerMovementMode == Enum.DevComputerMovementMode.UserChoice,
                self.touchJumpController
            )
        elseif self.touchControlFrame then
            self.activeController:Enable(true, self.touchControlFrame)
        else
            self.activeController:Enable(true)
        end
    end

    if not self.activeController then
        return
    end

    if self.controlsEnabled and (GuiService.TouchControlsEnabled or not UserInputService.TouchEnabled or self.activeControlModule ~= ClickToMoveController
        and self.activeControlModule ~= TouchThumbstick
        and self.activeControlModule ~= DynamicThumbstick) then
        v15()
    else
        self.activeController:Enable(false)

        if v2 and self.touchJumpController then
            self.touchJumpController:Enable(false)
        end

        if self.moveFunction then
            self.moveFunction(Players.LocalPlayer, Vector3.new(0, 0, 0), true)
        end
    end
end

function t1:Enable(controlsEnabled: boolean?)
    if controlsEnabled == nil then
        controlsEnabled = true
    end

    self.controlsEnabled = controlsEnabled

    if self.activeController then
        self:UpdateActiveControlModuleEnabled()
    end
end

function t1:Disable()
    self.controlsEnabled = false
    self:UpdateActiveControlModuleEnabled()
end

function t1.SelectComputerMovementModule(self)
    if not UserInputService.KeyboardEnabled and not UserInputService.GamepadEnabled then
        return nil, false
    end

    local DevComputerMovementMode = Players.LocalPlayer.DevComputerMovementMode
    local v16

    if DevComputerMovementMode == Enum.DevComputerMovementMode.UserChoice then
        v16 = t3[lastInputType]

        if UserGameSettings.ComputerMovementMode == Enum.ComputerMovementMode.ClickToMove and v16 == Keyboard then
            v16 = ClickToMoveController
        end
    else
        v16 = t2[DevComputerMovementMode]

        if not v16 and DevComputerMovementMode ~= Enum.DevComputerMovementMode.Scriptable then
            warn("No character control module is associated with DevComputerMovementMode ", DevComputerMovementMode)
        end
    end

    if v16 then
        return v16, true
    end

    if DevComputerMovementMode == Enum.DevComputerMovementMode.Scriptable then
        return nil, true
    end

    return nil, false
end

function t1.SelectTouchModule(self)
    if not UserInputService.TouchEnabled then
        return nil, false
    end

    local DevTouchMovementMode = Players.LocalPlayer.DevTouchMovementMode
    local v17

    if DevTouchMovementMode == Enum.DevTouchMovementMode.UserChoice then
        v17 = t2[UserGameSettings.TouchMovementMode]
    else
        if DevTouchMovementMode == Enum.DevTouchMovementMode.Scriptable then
            return nil, true
        end

        v17 = t2[DevTouchMovementMode]
    end

    return v17, true
end

local function getGamepadRightThumbstickPosition()
    local GamepadState = UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1)

    for _, value in pairs(GamepadState) do
        if value.KeyCode == Enum.KeyCode.Thumbstick2 then
            return value.Position
        end
    end

    return Vector3.new(0, 0, 0)
end

function t1:calculateRawMoveVector(humanoid, inputMoveVector: vector)
    local CurrentCamera = Workspace.CurrentCamera

    if not CurrentCamera then
        return inputMoveVector
    end

    local _CFrame = CurrentCamera.CFrame

    if VRService.VREnabled and humanoid.RootPart then
        VRService:GetUserCFrame(Enum.UserCFrame.Head)
        local EstimatedVRTorsoFrame = self:GetEstimatedVRTorsoFrame()

        if (CurrentCamera.Focus.Position - _CFrame.Position).Magnitude < 3 then
            _CFrame *= EstimatedVRTorsoFrame
        else
            _CFrame = CurrentCamera.CFrame * (EstimatedVRTorsoFrame.Rotation + EstimatedVRTorsoFrame.Position * CurrentCamera.HeadScale)
        end
    end

    if humanoid:GetState() == Enum.HumanoidStateType.Swimming then
        if VRService.VREnabled then
            inputMoveVector = Vector3.new(inputMoveVector.X, 0, inputMoveVector.Z)

            if inputMoveVector.Magnitude < 0.01 then
                return Vector3.new(0, 0, 0)
            end

            local v19 = -getGamepadRightThumbstickPosition().Y * 1.3962634015954636
            local angle = math.atan2(-inputMoveVector.X, -inputMoveVector.Z)
            local _, ry = _CFrame:ToEulerAnglesYXZ()
            local v20 = angle + ry

            return CFrame.fromEulerAnglesYXZ(v19, v20, 0).LookVector
        end

        return _CFrame:VectorToWorldSpace(inputMoveVector)
    end

    local _, _, _, r00, r01, r02, _, _, r12, _, _, r22 = _CFrame:GetComponents()
    local v18, v21

    if r12 < 1 and r12 > -1 then
        v18 = r22
        v21 = r02
    else
        v18 = r00
        v21 = -r01 * math.sign(r12)
    end

    local magnitude = math.sqrt(v18 * v18 + v21 * v21)

    return Vector3.new(
        (v18 * inputMoveVector.X + v21 * inputMoveVector.Z) / magnitude,
        0,
        (v18 * inputMoveVector.Z - v21 * inputMoveVector.X) / magnitude
    )
end

function t1:OnRenderStepped(p13)
    if self.activeController and self.activeController.enabled and self.humanoid then
        if not UserUpdateInputConnections then
            self.activeController:OnRenderStepped(p13)
        end

        local inputMoveVector = self.activeController:GetMoveVector()
        local v22 = self.activeController:IsMoveVectorCameraRelative()
        local ClickToMoveController = self:GetClickToMoveController()

        if self.activeController == ClickToMoveController then
            if UserUpdateInputConnections then
                ClickToMoveController:OnRenderStepped(p13)
            end
        elseif inputMoveVector.magnitude > 0 then
            ClickToMoveController:CleanupPath()
        else
            ClickToMoveController:OnRenderStepped(p13)
            inputMoveVector = ClickToMoveController:GetMoveVector()
            v22 = ClickToMoveController:IsMoveVectorCameraRelative()
        end

        if self.vehicleController then
            local v23, _ = self.vehicleController:Update(inputMoveVector, v22, self.activeControlModule == Gamepad)

            inputMoveVector = v23
        end

        if v22 then
            inputMoveVector = self:calculateRawMoveVector(self.humanoid, inputMoveVector)
        end

        self.inputMoveVector = inputMoveVector

        if VRService.VREnabled then
            inputMoveVector = self:updateVRMoveVector(inputMoveVector)
        end

        self.moveFunction(Players.LocalPlayer, inputMoveVector, false)

        local IsJumping = self.activeController:GetIsJumping()
            or self.touchJumpController and self.touchJumpController:GetIsJumping()

        self.humanoid.Jump = IsJumping or ManualJump.Value
    end
end

function t1:updateVRMoveVector(inputMoveVector)
    local CurrentCamera = workspace.CurrentCamera
    local v24 = (CurrentCamera.Focus.Position - CurrentCamera.CFrame.Position).Magnitude < 5

    if not (inputMoveVector.Magnitude == 0 and v24 and VRService.AvatarGestures
        and self.humanoid
        and not self.humanoid.Sit) then
        return inputMoveVector
    end

    local UserCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
    local v25 = UserCFrame.Rotation + UserCFrame.Position * CurrentCamera.HeadScale
    local v26 = -0.7 * self.humanoid.RootPart.Size.Y / 2
    local v27 = (CurrentCamera.CFrame * v25 * CFrame.new(0, v26, 0)).Position - self.humanoid.RootPart.CFrame.Position

    return (Vector3.new(v27.x, 0, v27.z))
end

function t1:OnHumanoidSeated(p16: boolean, instance)
    if p16 then
        if instance and instance:IsA("VehicleSeat") then
            if not self.vehicleController then
                self.vehicleController = self.vehicleController.new(Value)
            end

            self.vehicleController:Enable(true, instance)
        end
    elseif self.vehicleController then
        self.vehicleController:Enable(false, instance)
    end
end

function t1:OnCharacterAdded(character)
    self.humanoid = character:FindFirstChildOfClass("Humanoid")

    while not self.humanoid do
        character.ChildAdded:wait()
        self.humanoid = character:FindFirstChildOfClass("Humanoid")
    end

    self:UpdateTouchGuiVisibility()

    if self.humanoidSeatedConn then
        self.humanoidSeatedConn:Disconnect()
        self.humanoidSeatedConn = nil
    end

    self.humanoidSeatedConn = self.humanoid.Seated:Connect(function(p18, instance)
        self:OnHumanoidSeated(p18, instance)
    end)
end

function t1:OnCharacterRemoving(_)
    self.humanoid = nil
    self:UpdateTouchGuiVisibility()
end

function t1:UpdateTouchGuiVisibility()
    if self.touchGui then
        self.touchGui.Enabled = not not (self.humanoid and GuiService.TouchControlsEnabled)
    end
end

function t1:SwitchToController(activeControlModule)
    if not activeControlModule then
        if self.activeController then
            self.activeController:Enable(false)
        end

        self.activeController = nil
        self.activeControlModule = nil
    else
        if not self.controllers[activeControlModule] then
            self.controllers[activeControlModule] = activeControlModule.new(Value)
        end

        if self.activeController ~= self.controllers[activeControlModule] then
            if self.activeController then
                self.activeController:Enable(false)
            end

            self.activeController = self.controllers[activeControlModule]
            self.activeControlModule = activeControlModule

            if not v2 then
                if self.touchControlFrame and (self.activeControlModule == ClickToMoveController
                    or self.activeControlModule == TouchThumbstick
                    or self.activeControlModule == DynamicThumbstick) then
                    if not self.controllers[TouchJump] then
                        self.controllers[TouchJump] = TouchJump.new()
                    end

                    self.touchJumpController = self.controllers[TouchJump]
                    self.touchJumpController:Enable(true, self.touchControlFrame)
                elseif self.touchJumpController then
                    self.touchJumpController:Enable(false)
                end
            end

            self:UpdateActiveControlModuleEnabled()
        end
    end
end

function t1:OnLastInputTypeChanged(lastInputType2)
    if lastInputType == lastInputType2 then
        warn("LastInputType Change listener called with current type.")
    end

    lastInputType = lastInputType2

    if lastInputType == Enum.UserInputType.Touch then
        local activeControlModule, v28 = self:SelectTouchModule()

        if v28 then
            while not self.touchControlFrame do
                wait()
            end

            self:SwitchToController(activeControlModule)
        end
    elseif t3[lastInputType] ~= nil then
        local activeControlModule = self:SelectComputerMovementModule()

        if activeControlModule then
            self:SwitchToController(activeControlModule)
        end
    end

    self:UpdateTouchGuiVisibility()
end

function t1:OnComputerMovementModeChange()
    local activeControlModule, v29 = self:SelectComputerMovementModule()

    if v29 then
        self:SwitchToController(activeControlModule)
    end
end

function t1:OnTouchMovementModeChange()
    local activeControlModule, v30 = self:SelectTouchModule()

    if v30 then
        while not self.touchControlFrame do
            wait()
        end

        self:SwitchToController(activeControlModule)
    end
end

function t1:CreateTouchGuiContainer()
    if self.touchGui then
        self.touchGui:Destroy()
    end

    self.touchGui = Instance.new("ScreenGui")
    self.touchGui.Name = "TouchGui"
    self.touchGui.ResetOnSpawn = false
    self.touchGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    self:UpdateTouchGuiVisibility()

    if v1 then
        self.touchGui.ClipToDeviceSafeArea = false
    end

    self.touchControlFrame = Instance.new("Frame")
    self.touchControlFrame.Name = "TouchControlFrame"
    self.touchControlFrame.Size = UDim2.new(1, 0, 1, 0)
    self.touchControlFrame.BackgroundTransparency = 1
    self.touchControlFrame.Parent = self.touchGui
    self.touchGui.Parent = self.playerGui
end

function t1:GetClickToMoveController()
    if not self.controllers[ClickToMoveController] then
        self.controllers[ClickToMoveController] = ClickToMoveController.new(Value)
    end

    return self.controllers[ClickToMoveController]
end

return t1.new()
