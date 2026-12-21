local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Signal = require(script.Parent.Signal)
local userInputType = if UserInputService.PreferredInput == Enum.PreferredInput.Touch then Enum.UserInputType.Touch elseif UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then Enum.UserInputType.Gamepad1 else Enum.UserInputType.Keyboard
local InputUtils = {}

InputUtils.onInputTypeChanged = Signal.new()

function InputUtils.getPlatformSpecificInputType()
    return userInputType
end

function InputUtils.isGamepad()
    return InputUtils.getPlatformSpecificInputType() == Enum.UserInputType.Gamepad1
end

function InputUtils.isTouch()
    return InputUtils.getPlatformSpecificInputType() == Enum.UserInputType.Touch
end

function InputUtils.isKeyboard()
    return InputUtils.getPlatformSpecificInputType() == Enum.UserInputType.Keyboard
end

function InputUtils.selectIfGamepad(ancestor)
    if RunService:IsRunning() and InputUtils.isGamepad() then
        GuiService:Select(ancestor)

        if ancestor and not GuiService.SelectedObject:IsDescendantOf(ancestor) then
            warn("failed to select", ancestor:GetFullName())
        end
    end
end

local t1 = {
    [Enum.KeyCode.Zero] = "0",
    [Enum.KeyCode.One] = "1",
    [Enum.KeyCode.Two] = "2",
    [Enum.KeyCode.Three] = "3",
    [Enum.KeyCode.Four] = "4",
    [Enum.KeyCode.Five] = "5",
    [Enum.KeyCode.Six] = "6",
    [Enum.KeyCode.Seven] = "7",
    [Enum.KeyCode.Eight] = "8",
    [Enum.KeyCode.Nine] = "9",
    [Enum.KeyCode.KeypadZero] = "0",
    [Enum.KeyCode.KeypadOne] = "1",
    [Enum.KeyCode.KeypadTwo] = "2",
    [Enum.KeyCode.KeypadThree] = "3",
    [Enum.KeyCode.KeypadFour] = "4",
    [Enum.KeyCode.KeypadFive] = "5",
    [Enum.KeyCode.KeypadSix] = "6",
    [Enum.KeyCode.KeypadSeven] = "7",
    [Enum.KeyCode.KeypadEight] = "8",
    [Enum.KeyCode.KeypadNine] = "9"
}

function InputUtils.formatKeyCodeLabel(keyCode)
    if not keyCode then
        return nil
    end

    local v1 = t1[keyCode]

    if v1 then
        return v1
    end

    local String = UserInputService:GetStringForKeyCode(keyCode)

    if keyCode == Enum.KeyCode.LeftShift or keyCode == Enum.KeyCode.RightShift then
        String = "Shift"
    elseif keyCode == Enum.KeyCode.LeftControl or keyCode == Enum.KeyCode.RightControl then
        String = "Ctrl"
    elseif keyCode == Enum.KeyCode.LeftAlt or keyCode == Enum.KeyCode.RightAlt then
        String = "Alt"
    elseif keyCode == Enum.KeyCode.Space then
        String = "Space"
    end

    if #String == 0 then
        String = keyCode.Name
    end

    return String:upper()
end

local function determineNewPlatformSpecificInputType(userInputType)
    if userInputType == Enum.UserInputType.Gamepad1 then
        return Enum.UserInputType.Gamepad1
    end

    if userInputType == Enum.UserInputType.Touch then
        return Enum.UserInputType.Touch
    end

    if userInputType == Enum.UserInputType.Keyboard then
        return Enum.UserInputType.Keyboard
    end

    return nil
end

local function checkInputTypeChanged()
    local LastInputType = UserInputService:GetLastInputType()
    local userInputType2 = if LastInputType == Enum.UserInputType.Gamepad1 then Enum.UserInputType.Gamepad1
        elseif LastInputType == Enum.UserInputType.Touch then Enum.UserInputType.Touch
        elseif LastInputType == Enum.UserInputType.Keyboard then Enum.UserInputType.Keyboard
        else nil

    if userInputType2 and userInputType2 ~= userInputType then
        userInputType = userInputType2
        InputUtils.onInputTypeChanged:Fire(userInputType)
    end
end

UserInputService.InputBegan:Connect(function(_, _: boolean)
    local LastInputType = UserInputService:GetLastInputType()
    local userInputType2 = if LastInputType == Enum.UserInputType.Gamepad1 then Enum.UserInputType.Gamepad1
        elseif LastInputType == Enum.UserInputType.Touch then Enum.UserInputType.Touch
        elseif LastInputType == Enum.UserInputType.Keyboard then Enum.UserInputType.Keyboard
        else nil

    if userInputType2 and userInputType2 ~= userInputType then
        userInputType = userInputType2
        InputUtils.onInputTypeChanged:Fire(userInputType)
    end
end)
UserInputService.InputChanged:Connect(function(input, _: boolean)
    if input.UserInputType == Enum.UserInputType.Gamepad1 then
        if input.KeyCode == Enum.KeyCode.Thumbstick1 or input.KeyCode == Enum.KeyCode.Thumbstick2 then
            if input.Position.Magnitude < 0.2 then
                return
            end
        elseif (input.KeyCode == Enum.KeyCode.ButtonL2 or input.KeyCode == Enum.KeyCode.ButtonR2)
            and input.Position.Z < 0.2 then
            return
        end
    end

    local LastInputType = UserInputService:GetLastInputType()
    local userInputType2 = if LastInputType == Enum.UserInputType.Gamepad1 then Enum.UserInputType.Gamepad1
        elseif LastInputType == Enum.UserInputType.Touch then Enum.UserInputType.Touch
        elseif LastInputType == Enum.UserInputType.Keyboard then Enum.UserInputType.Keyboard
        else nil

    if userInputType2 and userInputType2 ~= userInputType then
        userInputType = userInputType2
        InputUtils.onInputTypeChanged:Fire(userInputType)
    end
end)

return InputUtils
