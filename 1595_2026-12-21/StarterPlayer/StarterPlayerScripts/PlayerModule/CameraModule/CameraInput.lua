local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local VRService = game:GetService("VRService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CommonUtils = script.Parent.Parent:WaitForChild("CommonUtils")
local FlagUtil = require(CommonUtils:WaitForChild("FlagUtil"))
local result
local ActionButton = ReplicatedStorage:FindFirstChild("ActionButton")

if ActionButton then
    local ok, result2 = pcall(require, ActionButton:FindFirstChild("ActionButtonService"))

    if ok then
        result = result2
    end
end

local function isNoSinkActionTouch(touch)
    return result ~= nil and result.isNoSinkTouch(touch)
end

local UserCameraInputDt = FlagUtil.getUserFlag("UserCameraInputDt")
local LocalPlayer = Players.LocalPlayer
local Value = Enum.ContextActionPriority.Medium.Value
local v1 = Vector2.new(1, 0.77) * 0.06981317007977318
local v2 = Vector2.new(1, 0.77) * 0.008726646259971648
local v3 = Vector2.new(1, 0.77) * 0.12217304763960307
local v4 = Vector2.new(1, 0.66) * 0.017453292519943295

if UserCameraInputDt then
    v1 *= 60
end

local CameraSensitivity = script.Parent:FindFirstChild("CameraSensitivity")
local ok, result2 = pcall(function()
    return UserSettings():IsUserFeatureEnabled("UserResetTouchStateOnMenuOpen")
end)
local v5 = ok and result2
local ok2, result3 = pcall(function()
    return UserSettings():IsUserFeatureEnabled("UserClearPanOnCameraDisable")
end)
local v6 = ok2 and result3
local ok3, result4 = pcall(function()
    return UserSettings():IsUserFeatureEnabled("UserFixGamepadSensitivity")
end)
local v7 = ok3 and result4
local BindableEvent = Instance.new("BindableEvent")
local BindableEvent2 = Instance.new("BindableEvent")
local Event = BindableEvent.Event
local Event2 = BindableEvent2.Event

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.UserInputType == Enum.UserInputType.MouseButton2 then
        BindableEvent:Fire()
    end
end)
UserInputService.InputEnded:Connect(function(input, _)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        BindableEvent2:Fire()
    end
end)

local function thumbstickCurve(p2)
    local v10 = (math.exp((math.abs(p2) - 0.1) / 0.9 * 2) - 1) / 6.38905609893065

    return math.sign(p2) * math.clamp(v10, 0, 1)
end

local function adjustTouchPitchSensitivity(move: Vector2)
    local CurrentCamera = workspace.CurrentCamera

    if not CurrentCamera then
        return move
    end

    local v11 = CurrentCamera.CFrame:ToEulerAnglesYXZ()

    if move.Y * v11 >= 0 then
        return move
    end

    local y = (1 - (math.abs(v11) * 2 / 3.141592653589793) ^ 0.75) * 0.75 + 0.25

    return Vector2.new(1, y) * move
end

local function isInDynamicThumbstickArea(position: vector)
    local PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local instance = PlayerGui and PlayerGui:FindFirstChild("TouchGui")
    local v12 = instance and instance:FindFirstChild("TouchControlFrame")
    local gui = v12 and v12:FindFirstChild("DynamicThumbstickFrame")

    if not gui or not instance.Enabled then
        return false
    end

    local AbsolutePosition = gui.AbsolutePosition
    local v13 = AbsolutePosition + gui.AbsoluteSize

    return position.X >= AbsolutePosition.X
        and position.Y >= AbsolutePosition.Y
        and position.X <= v13.X
        and position.Y <= v13.Y
end

local n1 = 0.016666666666666666

RunService.Stepped:Connect(function(_, dt)
    n1 = dt
end)

local CameraInput = {}
local t1 = {}
local n2 = 0

local function incPanInputCount()
    n2 = math.max(0, n2 + 1)
end

local function decPanInputCount()
    n2 = math.max(0, n2 - 1)
end

local function resetPanInputCount()
    n2 = 0
end

local t2 = {
    Thumbstick2 = Vector2.new()
}
local t3 = {
    Left = 0,
    Right = 0,
    I = 0,
    O = 0
}
local t4 = {
    Wheel = 0,
    Pinch = 0,
    Movement = Vector2.new(),
    Pan = Vector2.new()
}
local t5 = {
    Pinch = 0,
    Move = Vector2.new()
}
local BindableEvent3 = Instance.new("BindableEvent")

CameraInput.gamepadZoomPress = BindableEvent3.Event

local v8 = VRService.VREnabled and Instance.new("BindableEvent") or nil

if VRService.VREnabled then
    CameraInput.gamepadReset = v8.Event
end

function CameraInput.getRotationActivated()
    return n2 > 0 or t2.Thumbstick2.Magnitude > 0
end

function CameraInput.getRotation(p4, p5: boolean?)
    local vector2 = Vector2.new(1, UserGameSettings:GetCameraYInvertValue())
    local v14 = if UserCameraInputDt then Vector2.new(t3.Right - t3.Left, 0) * p4 else Vector2.new(t3.Right - t3.Left, 0) * n1
    local v15 = if v7 then t2.Thumbstick2 * UserGameSettings.GamepadCameraSensitivity else t2.Thumbstick2

    if UserCameraInputDt then
        v15 *= p4
    end

    local Movement = t4.Movement
    local Pan = t4.Pan
    local v16 = adjustTouchPitchSensitivity(t5.Move)

    if p5 then
        v14 = Vector2.new()
    end

    return (v14 * 2.0943951023931953 + v15 * v1 + Movement * v2 + Pan * v3 + v16 * v4) * vector2 * CameraSensitivity.Value
end

function CameraInput.getZoomDelta()
    local v17 = t3.O - t3.I
    local v18 = -t4.Wheel + t4.Pinch
    local v19 = -t5.Pinch

    return v17 * 0.1 + v18 * 1 + v19 * 0.04
end

local function thumbstick(_, _, inputObject)
    local Position = inputObject.Position

    t2[inputObject.KeyCode.Name] = Vector2.new(thumbstickCurve(Position.X), -thumbstickCurve(Position.Y))

    return Enum.ContextActionResult.Pass
end

local function mouseMovement(input)
    local Delta = input.Delta

    t4.Movement = Vector2.new(Delta.X, Delta.Y)
end

local function mouseWheel(_, _, p10)
    t4.Wheel = p10.Position.Z

    return Enum.ContextActionResult.Pass
end

local function keypress(_, userInputState, inputObject)
    t3[inputObject.KeyCode.Name] = if userInputState == Enum.UserInputState.Begin then 1 else 0
end

local function gamepadZoomPress(_, userInputState, _)
    if userInputState == Enum.UserInputState.Begin then
        BindableEvent3:Fire()
    end
end

local function gamepadReset(_, userInputState, _)
    if userInputState == Enum.UserInputState.Begin then
        v8:Fire()
    end
end

local function resetInputDevices()
    for _, value in pairs({ t2, t3, t4, t5 }) do
        for v20, v21 in pairs(value) do
            if type(v21) == "boolean" then
                value[v20] = false
            else
                value[v20] *= 0
            end
        end
    end

    if v6 then
        n2 = 0
    end
end

local t6 = {}
local input, Magnitude

local function touchBegan(input2, gameProcessed: boolean)
    assert(input2.UserInputType == Enum.UserInputType.Touch)
    assert(input2.UserInputState == Enum.UserInputState.Begin)

    if input == nil and isInDynamicThumbstickArea(input2.Position) and not gameProcessed then
        input = input2
    else
        if not gameProcessed then
            n2 = math.max(0, n2 + 1)
        end

        t6[input2] = gameProcessed
    end
end

local function touchEnded(input2, _: boolean)
    assert(input2.UserInputType == Enum.UserInputType.Touch)
    assert(input2.UserInputState == Enum.UserInputState.End)

    if input2 == input then
        input = nil
    end

    if t6[input2] == false then
        Magnitude = nil
        n2 = math.max(0, n2 - 1)
    end

    t6[input2] = nil
end

local function touchChanged(input2, gameProcessed)
    assert(input2.UserInputType == Enum.UserInputType.Touch)
    assert(input2.UserInputState == Enum.UserInputState.Change)

    if input2 == input then
        return
    end

    if t6[input2] == nil then
        t6[input2] = gameProcessed
    end

    local keys = {}

    for key, value in pairs(t6) do
        if not value and (result == nil or not result.isNoSinkTouch(key)) then
            table.insert(keys, key)
        end
    end

    if t6[input2] == false then
        local Delta = input2.Delta

        if #keys == 2 then
            local distance = (keys[1].Position - keys[2].Position).Magnitude

            if Magnitude then
                t5.Pinch += distance - Magnitude
            end

            Magnitude = distance
        else
            Magnitude = nil

            if result == nil or not result.isNoSinkTouch(input2) or #keys == 0 then
                t5.Move += Vector2.new(Delta.X, Delta.Y)
            end
        end
    end
end

local function resetTouchState()
    t6 = {}
    input = nil
    Magnitude = nil

    if v5 then
        n2 = 0
    end
end

local function pointerAction(wheel, pan, p17, p18)
    if not p18 then
        t4.Wheel = wheel
        t4.Pan = pan
        t4.Pinch = -p17
    end
end

local function inputBegan(input, gameProcessed)
    if input.UserInputType == Enum.UserInputType.Touch then
        touchBegan(input, gameProcessed)
    elseif input.UserInputType == Enum.UserInputType.MouseButton2 and not gameProcessed then
        n2 = math.max(0, n2 + 1)
    end
end

local function inputChanged(input, gameProcessed)
    if input.UserInputType == Enum.UserInputType.Touch then
        touchChanged(input, gameProcessed)
    elseif input.UserInputType == Enum.UserInputType.MouseMovement then
        local Delta = input.Delta

        t4.Movement = Vector2.new(Delta.X, Delta.Y)
    end
end

local function inputEnded(input, gameProcessed)
    if input.UserInputType == Enum.UserInputType.Touch then
        touchEnded(input, gameProcessed)
    elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
        n2 = math.max(0, n2 - 1)
    end
end

local inputEnabled = false

function CameraInput.setInputEnabled(inputEnabled2)
    if inputEnabled == inputEnabled2 then
        return
    end

    inputEnabled = inputEnabled2
    resetInputDevices()
    resetTouchState()

    if inputEnabled then
        ContextActionService:BindActionAtPriority(
            "RbxCameraThumbstick",
            thumbstick,
            false,
            Value,
            Enum.KeyCode.Thumbstick2
        )
        ContextActionService:BindActionAtPriority(
            "RbxCameraKeypress",
            keypress,
            false,
            Value,
            Enum.KeyCode.Left,
            Enum.KeyCode.Right,
            Enum.KeyCode.I,
            Enum.KeyCode.O
        )

        if VRService.VREnabled then
            ContextActionService:BindAction("RbxCameraGamepadReset", gamepadReset, false, Enum.KeyCode.ButtonL3)
        end

        ContextActionService:BindAction("RbxCameraGamepadZoom", gamepadZoomPress, false, Enum.KeyCode.ButtonR3)
        table.insert(t1, UserInputService.InputBegan:Connect(inputBegan))
        table.insert(t1, UserInputService.InputChanged:Connect(inputChanged))
        table.insert(t1, UserInputService.InputEnded:Connect(inputEnded))
        table.insert(t1, UserInputService.PointerAction:Connect(pointerAction))

        if v5 then
            table.insert(t1, game:GetService("GuiService").MenuOpened:connect(resetTouchState))
        end
    else
        ContextActionService:UnbindAction("RbxCameraThumbstick")
        ContextActionService:UnbindAction("RbxCameraMouseMove")
        ContextActionService:UnbindAction("RbxCameraMouseWheel")
        ContextActionService:UnbindAction("RbxCameraKeypress")
        ContextActionService:UnbindAction("RbxCameraGamepadZoom")

        if VRService.VREnabled then
            ContextActionService:UnbindAction("RbxCameraGamepadReset")
        end

        for _, value in pairs(t1) do
            value:Disconnect()
        end

        t1 = {}
    end
end

function CameraInput.getInputEnabled()
    return inputEnabled
end

function CameraInput.resetInputForFrameEnd()
    t4.Movement = Vector2.new()
    t5.Move = Vector2.new()
    t5.Pinch = 0
    t4.Wheel = 0
    t4.Pan = Vector2.new()
    t4.Pinch = 0
end

UserInputService.WindowFocused:Connect(resetInputDevices)
UserInputService.WindowFocusReleased:Connect(resetInputDevices)

local v9 = false
local togglePan = false
local n3 = 0

function CameraInput.getHoldPan()
    return v9
end

function CameraInput.getTogglePan()
    return togglePan
end

function CameraInput.getPanning()
    return togglePan or v9
end

function CameraInput.setTogglePan(togglePan2: boolean)
    togglePan = togglePan2
end

local enabled = false
local connection, connection2

function CameraInput.enableCameraToggleInput()
    if enabled then
        return
    end

    enabled = true
    v9 = false
    togglePan = false

    if connection then
        connection:Disconnect()
    end

    if connection2 then
        connection2:Disconnect()
    end

    connection = Event:Connect(function()
        v9 = true
        n3 = tick()
    end)
    connection2 = Event2:Connect(function()
        v9 = false

        if tick() - n3 < 0.3 and (togglePan or UserInputService:GetMouseDelta().Magnitude < 2) then
            togglePan = not togglePan
        end
    end)
end

function CameraInput.disableCameraToggleInput()
    if not enabled then
        return
    end

    enabled = false

    if connection then
        connection:Disconnect()
        connection = nil
    end

    if connection2 then
        connection2:Disconnect()
        connection2 = nil
    end
end

return CameraInput
