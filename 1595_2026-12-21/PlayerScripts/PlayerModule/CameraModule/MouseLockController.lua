local CommonUtils = script.Parent.Parent:WaitForChild("CommonUtils")
local FlagUtil = require(CommonUtils:WaitForChild("FlagUtil"))
local Value = Enum.ContextActionPriority.Medium.Value
local Players = game:GetService("Players")
local ContextActionService = game:GetService("ContextActionService")
local GameSettings = UserSettings().GameSettings
local CameraUtils = require(script.Parent:WaitForChild("CameraUtils"))
FlagUtil.getUserFlag("UserFixCameraOffsetJitter2")
local MouseLockController = {}

MouseLockController.__index = MouseLockController

function MouseLockController.new()
    local self = setmetatable({}, MouseLockController)

    self.isMouseLocked = false
    self.savedMouseCursor = nil
    self.boundKeys = { Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift }
    self.mouseLockToggledEvent = Instance.new("BindableEvent")

    local BoundKeys = script:FindFirstChild("BoundKeys")

    if BoundKeys then
        if not BoundKeys:IsA("StringValue") then
            if BoundKeys then
                BoundKeys:Destroy()
            end

            BoundKeys = Instance.new("StringValue")
            assert(BoundKeys, "")
            BoundKeys.Name = "BoundKeys"
            BoundKeys.Value = "LeftShift,RightShift"
            BoundKeys.Parent = script
        end
    else
        BoundKeys = Instance.new("StringValue")
        assert(BoundKeys, "")
        BoundKeys.Name = "BoundKeys"
        BoundKeys.Value = "LeftShift,RightShift"
        BoundKeys.Parent = script
    end

    if BoundKeys then
        BoundKeys.Changed:Connect(function(boundKeysObject)
            self:OnBoundKeysObjectChanged(boundKeysObject)
        end)
        self:OnBoundKeysObjectChanged(BoundKeys.Value)
    end

    GameSettings.Changed:Connect(function(property)
        if property == "ControlMode" or property == "ComputerMovementMode" then
            self:UpdateMouseLockAvailability()
        end
    end)
    Players.LocalPlayer:GetPropertyChangedSignal("DevEnableMouseLock"):Connect(function()
        self:UpdateMouseLockAvailability()
    end)
    Players.LocalPlayer:GetPropertyChangedSignal("DevComputerMovementMode"):Connect(function()
        self:UpdateMouseLockAvailability()
    end)
    self:UpdateMouseLockAvailability()

    return self
end

function MouseLockController:GetIsMouseLocked()
    return self.isMouseLocked
end

function MouseLockController:GetBindableToggleEvent()
    return self.mouseLockToggledEvent.Event
end

function MouseLockController.GetMouseLockOffset(_)
    local CameraOffset = script.Parent:FindFirstChild("CameraOffset")

    if CameraOffset and CameraOffset:IsA("Vector3Value") then
        return CameraOffset.Value
    end

    if CameraOffset then
        CameraOffset:Destroy()
    end

    local Vector3Value = Instance.new("Vector3Value")

    assert(Vector3Value)
    Vector3Value.Name = "CameraOffset"
    Vector3Value.Value = Vector3.new(1.75, 0, 0)
    Vector3Value.Parent = script.Parent

    if Vector3Value and Vector3Value.Value then
        return Vector3Value.Value
    end

    return Vector3.new(1.75, 0, 0)
end

function MouseLockController:UpdateMouseLockAvailability()
    local v1 = Players.LocalPlayer.DevComputerMovementMode == Enum.DevComputerMovementMode.Scriptable
    local v2 = GameSettings.ControlMode == Enum.ControlMode.MouseLockSwitch
    local v3 = GameSettings.ComputerMovementMode == Enum.ComputerMovementMode.ClickToMove
    local enabled = Players.LocalPlayer.DevEnableMouseLock and v2 and not v3 and not v1

    if enabled ~= self.enabled then
        self:EnableMouseLock(enabled)
    end
end

function MouseLockController:OnBoundKeysObjectChanged(boundKeysObject: string)
    self.boundKeys = {}

    for match in string.gmatch(boundKeysObject, "[^%s,]+") do
        for _, enumItem in pairs(Enum.KeyCode:GetEnumItems()) do
            if match == enumItem.Name then
                self.boundKeys[#self.boundKeys + 1] = enumItem
                break
            end
        end
    end

    self:UnbindContextActions()
    self:BindContextActions()
end

function MouseLockController:OnMouseLockToggled()
    self.isMouseLocked = not self.isMouseLocked

    if self.isMouseLocked then
        local CursorImage = script:FindFirstChild("CursorImage")

        if CursorImage then
            if CursorImage:IsA("StringValue") and CursorImage.Value then
                CameraUtils.setMouseIconOverride(CursorImage.Value)
            else
                CursorImage:Destroy()

                local StringValue = Instance.new("StringValue")

                assert(StringValue, "")
                StringValue.Name = "CursorImage"
                StringValue.Value = "rbxasset://textures/MouseLockedCursor.png"
                StringValue.Parent = script
                CameraUtils.setMouseIconOverride("rbxasset://textures/MouseLockedCursor.png")
            end
        else
            local StringValue = Instance.new("StringValue")

            assert(StringValue, "")
            StringValue.Name = "CursorImage"
            StringValue.Value = "rbxasset://textures/MouseLockedCursor.png"
            StringValue.Parent = script
            CameraUtils.setMouseIconOverride("rbxasset://textures/MouseLockedCursor.png")
        end
    else
        CameraUtils.restoreMouseIcon()
    end

    self.mouseLockToggledEvent:Fire()
end

function MouseLockController:DoMouseLockSwitch(_, userInputState, _)
    if userInputState == Enum.UserInputState.Begin then
        self:OnMouseLockToggled()

        return Enum.ContextActionResult.Sink
    end

    return Enum.ContextActionResult.Pass
end

function MouseLockController:BindContextActions()
    ContextActionService:BindActionAtPriority("MouseLockSwitchAction", function(actionName, inputState, inputObject)
        return self:DoMouseLockSwitch(actionName, inputState, inputObject)
    end, false, Value, unpack(self.boundKeys))
end

function MouseLockController.UnbindContextActions(self)
    ContextActionService:UnbindAction("MouseLockSwitchAction")
end

function MouseLockController:IsMouseLocked()
    return self.enabled and self.isMouseLocked
end

function MouseLockController:EnableMouseLock(enabled: boolean)
    if enabled ~= self.enabled then
        self.enabled = enabled

        if self.enabled then
            self:BindContextActions()
        else
            CameraUtils.restoreMouseIcon()
            self:UnbindContextActions()

            if self.isMouseLocked then
                self.mouseLockToggledEvent:Fire()
            end

            self.isMouseLocked = false
        end
    end
end

return MouseLockController
