local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local CommonUtils = script.Parent.Parent:WaitForChild("CommonUtils")
local UserUpdateInputConnections = require(CommonUtils:WaitForChild("FlagUtil")).getUserFlag("UserUpdateInputConnections")
local None = Enum.UserInputType.None
local BaseCharacterController = require(script.Parent:WaitForChild("BaseCharacterController"))
local self = setmetatable({}, BaseCharacterController)

self.__index = self

function self.new(controlActionPriority)
    local v1 = setmetatable(BaseCharacterController.new(), self)

    v1.CONTROL_ACTION_PRIORITY = controlActionPriority
    v1.forwardValue = 0
    v1.backwardValue = 0
    v1.leftValue = 0
    v1.rightValue = 0
    v1.activeGamepad = None
    v1.gamepadConnectedConn = nil
    v1.gamepadDisconnectedConn = nil

    return v1
end

function self:Enable(enabled: boolean)
    if not UserUpdateInputConnections and not UserInputService.GamepadEnabled then
        return false
    end

    if enabled == self.enabled then
        return true
    end

    self.forwardValue = 0
    self.backwardValue = 0
    self.leftValue = 0
    self.rightValue = 0
    self.moveVector = Vector3.new(0, 0, 0)
    self.isJumping = false

    if enabled then
        self.activeGamepad = self:GetHighestPriorityGamepad()

        if self.activeGamepad ~= None then
            self:BindContextActions()
            self:ConnectGamepadConnectionListeners()
        else
            return false
        end
    else
        self:UnbindContextActions()
        self:DisconnectGamepadConnectionListeners()
        self.activeGamepad = None
    end

    self.enabled = enabled

    return true
end

function self.GetHighestPriorityGamepad(self)
    local ConnectedGamepads = UserInputService:GetConnectedGamepads()
    local highestPriorityGamepad = None

    for _, connectedGamepad in pairs(ConnectedGamepads) do
        if connectedGamepad.Value < highestPriorityGamepad.Value then
            highestPriorityGamepad = connectedGamepad
        end
    end

    return highestPriorityGamepad
end

function self:BindContextActions()
    if self.activeGamepad == None then
        return false
    end

    local function v2(_, userInputState, _)
        self.isJumping = userInputState == Enum.UserInputState.Begin

        return Enum.ContextActionResult.Sink
    end

    local function v3(_, userInputState, inputObject)
        if userInputState == Enum.UserInputState.Cancel then
            self.moveVector = Vector3.new(0, 0, 0)
        else
            if self.activeGamepad ~= inputObject.UserInputType then
                return Enum.ContextActionResult.Pass
            end

            if inputObject.KeyCode ~= Enum.KeyCode.Thumbstick1 then
                return
            end

            if inputObject.Position.magnitude > 0.2 then
                self.moveVector = Vector3.new(inputObject.Position.X, 0, -inputObject.Position.Y)
            else
                self.moveVector = Vector3.new(0, 0, 0)
            end
        end

        return Enum.ContextActionResult.Sink
    end

    ContextActionService:BindActivate(self.activeGamepad, Enum.KeyCode.ButtonR2)
    ContextActionService:BindActionAtPriority(
        "jumpAction",
        v2,
        false,
        self.CONTROL_ACTION_PRIORITY,
        Enum.KeyCode.ButtonA
    )
    ContextActionService:BindActionAtPriority(
        "moveThumbstick",
        v3,
        false,
        self.CONTROL_ACTION_PRIORITY,
        Enum.KeyCode.Thumbstick1
    )

    return true
end

function self:UnbindContextActions()
    if self.activeGamepad ~= None then
        ContextActionService:UnbindActivate(self.activeGamepad, Enum.KeyCode.ButtonR2)
    end

    ContextActionService:UnbindAction("moveThumbstick")
    ContextActionService:UnbindAction("jumpAction")
end

function self:OnNewGamepadConnected()
    local HighestPriorityGamepad = self:GetHighestPriorityGamepad()

    if HighestPriorityGamepad == self.activeGamepad then
        return
    end

    if HighestPriorityGamepad == None then
        warn("Gamepad:OnNewGamepadConnected found no connected gamepads")
        self:UnbindContextActions()
    else
        if self.activeGamepad ~= None then
            self:UnbindContextActions()
        end

        self.activeGamepad = HighestPriorityGamepad
        self:BindContextActions()
    end
end

function self:OnCurrentGamepadDisconnected()
    if self.activeGamepad ~= None then
        ContextActionService:UnbindActivate(self.activeGamepad, Enum.KeyCode.ButtonR2)
    end

    local HighestPriorityGamepad = self:GetHighestPriorityGamepad()

    if self.activeGamepad ~= None and HighestPriorityGamepad == self.activeGamepad then
        warn("Gamepad:OnCurrentGamepadDisconnected found the supposedly disconnected gamepad in connectedGamepads.")
        self:UnbindContextActions()
        self.activeGamepad = None
    elseif HighestPriorityGamepad == None then
        self:UnbindContextActions()
        self.activeGamepad = None
    else
        self.activeGamepad = HighestPriorityGamepad
        ContextActionService:BindActivate(self.activeGamepad, Enum.KeyCode.ButtonR2)
    end
end

function self:ConnectGamepadConnectionListeners()
    self.gamepadConnectedConn = UserInputService.GamepadConnected:Connect(function(_)
        self:OnNewGamepadConnected()
    end)
    self.gamepadDisconnectedConn = UserInputService.GamepadDisconnected:Connect(function(p12)
        if self.activeGamepad == p12 then
            self:OnCurrentGamepadDisconnected()
        end
    end)
end

function self:DisconnectGamepadConnectionListeners()
    if self.gamepadConnectedConn then
        self.gamepadConnectedConn:Disconnect()
        self.gamepadConnectedConn = nil
    end

    if self.gamepadDisconnectedConn then
        self.gamepadDisconnectedConn:Disconnect()
        self.gamepadDisconnectedConn = nil
    end
end

return self
