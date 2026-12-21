local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local CommonUtils = script.Parent.Parent:WaitForChild("CommonUtils")
local UserUpdateInputConnections = require(CommonUtils:WaitForChild("FlagUtil")).getUserFlag("UserUpdateInputConnections")
local vector = Vector3.new()
local BaseCharacterController = require(script.Parent:WaitForChild("BaseCharacterController"))
local self = setmetatable({}, BaseCharacterController)

self.__index = self

function self.new(controlActionPriority)
    local v1 = setmetatable(BaseCharacterController.new(), self)

    v1.CONTROL_ACTION_PRIORITY = controlActionPriority

    if not UserUpdateInputConnections then
        v1.textFocusReleasedConn = nil
        v1.textFocusGainedConn = nil
        v1.windowFocusReleasedConn = nil
    end

    v1.forwardValue = 0
    v1.backwardValue = 0
    v1.leftValue = 0
    v1.rightValue = 0
    v1.jumpEnabled = true

    return v1
end

function self:Enable(enabled: boolean)
    if not UserUpdateInputConnections and not UserInputService.KeyboardEnabled then
        return false
    end

    if enabled == self.enabled then
        return true
    end

    self.forwardValue = 0
    self.backwardValue = 0
    self.leftValue = 0
    self.rightValue = 0
    self.moveVector = vector
    self.jumpRequested = false
    self:UpdateJump()

    if enabled then
        self:BindContextActions()
        self:ConnectFocusEventListeners()
    elseif UserUpdateInputConnections then
        self._connections:disconnectAll()
    else
        self:UnbindContextActions()
        self:DisconnectFocusEventListeners()
    end

    self.enabled = enabled

    return true
end

function self:UpdateMovement(userInputState)
    if userInputState == Enum.UserInputState.Cancel then
        self.moveVector = vector
    else
        self.moveVector = Vector3.new(self.leftValue + self.rightValue, 0, self.forwardValue + self.backwardValue)
    end
end

function self:UpdateJump()
    self.isJumping = self.jumpRequested
end

function self:BindContextActions()
    local function v2(_, userInputState, _)
        self.forwardValue = if userInputState == Enum.UserInputState.Begin then -1 else 0
        self:UpdateMovement(userInputState)

        return Enum.ContextActionResult.Pass
    end

    local function v3(_, userInputState, _)
        self.backwardValue = if userInputState == Enum.UserInputState.Begin then 1 else 0
        self:UpdateMovement(userInputState)

        return Enum.ContextActionResult.Pass
    end

    local function v4(_, userInputState, _)
        self.leftValue = if userInputState == Enum.UserInputState.Begin then -1 else 0
        self:UpdateMovement(userInputState)

        return Enum.ContextActionResult.Pass
    end

    local function v5(_, userInputState, _)
        self.rightValue = if userInputState == Enum.UserInputState.Begin then 1 else 0
        self:UpdateMovement(userInputState)

        return Enum.ContextActionResult.Pass
    end

    local function v6(_, userInputState, _)
        self.jumpRequested = self.jumpEnabled and userInputState == Enum.UserInputState.Begin
        self:UpdateJump()

        return Enum.ContextActionResult.Pass
    end

    ContextActionService:BindActionAtPriority(
        "moveForwardAction",
        v2,
        false,
        self.CONTROL_ACTION_PRIORITY,
        Enum.PlayerActions.CharacterForward
    )
    ContextActionService:BindActionAtPriority(
        "moveBackwardAction",
        v3,
        false,
        self.CONTROL_ACTION_PRIORITY,
        Enum.PlayerActions.CharacterBackward
    )
    ContextActionService:BindActionAtPriority(
        "moveLeftAction",
        v4,
        false,
        self.CONTROL_ACTION_PRIORITY,
        Enum.PlayerActions.CharacterLeft
    )
    ContextActionService:BindActionAtPriority(
        "moveRightAction",
        v5,
        false,
        self.CONTROL_ACTION_PRIORITY,
        Enum.PlayerActions.CharacterRight
    )
    ContextActionService:BindActionAtPriority(
        "jumpAction",
        v6,
        false,
        self.CONTROL_ACTION_PRIORITY,
        Enum.PlayerActions.CharacterJump
    )

    if UserUpdateInputConnections then
        self._connections:connectManual("moveForwardAction", function()
            ContextActionService:UnbindAction("moveForwardAction")
        end)
        self._connections:connectManual("moveBackwardAction", function()
            ContextActionService:UnbindAction("moveBackwardAction")
        end)
        self._connections:connectManual("moveLeftAction", function()
            ContextActionService:UnbindAction("moveLeftAction")
        end)
        self._connections:connectManual("moveRightAction", function()
            ContextActionService:UnbindAction("moveRightAction")
        end)
        self._connections:connectManual("jumpAction", function()
            ContextActionService:UnbindAction("jumpAction")
        end)
    end
end

function self.UnbindContextActions(self)
    ContextActionService:UnbindAction("moveForwardAction")
    ContextActionService:UnbindAction("moveBackwardAction")
    ContextActionService:UnbindAction("moveLeftAction")
    ContextActionService:UnbindAction("moveRightAction")
    ContextActionService:UnbindAction("jumpAction")
end

function self:ConnectFocusEventListeners()
    local function onFocusReleased()
        self.moveVector = vector
        self.forwardValue = 0
        self.backwardValue = 0
        self.leftValue = 0
        self.rightValue = 0
        self.jumpRequested = false
        self:UpdateJump()
    end

    local function onTextFocusGained(_)
        self.jumpRequested = false
        self:UpdateJump()
    end

    if UserUpdateInputConnections then
        self._connections:connect("textBoxFocusReleased", UserInputService.TextBoxFocusReleased, onFocusReleased)
        self._connections:connect("textBoxFocused", UserInputService.TextBoxFocused, onTextFocusGained)
        self._connections:connect("windowFocusReleased", UserInputService.WindowFocused, onFocusReleased)
    else
        self.textFocusReleasedConn = UserInputService.TextBoxFocusReleased:Connect(onFocusReleased)
        self.textFocusGainedConn = UserInputService.TextBoxFocused:Connect(onTextFocusGained)
        self.windowFocusReleasedConn = UserInputService.WindowFocused:Connect(onFocusReleased)
    end
end

function self:DisconnectFocusEventListeners()
    if self.textFocusReleasedConn then
        self.textFocusReleasedConn:Disconnect()
        self.textFocusReleasedConn = nil
    end

    if self.textFocusGainedConn then
        self.textFocusGainedConn:Disconnect()
        self.textFocusGainedConn = nil
    end

    if self.windowFocusReleasedConn then
        self.windowFocusReleasedConn:Disconnect()
        self.windowFocusReleasedConn = nil
    end
end

return self
