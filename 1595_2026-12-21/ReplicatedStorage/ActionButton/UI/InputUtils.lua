local InputUtils = {}

function InputUtils.isGamepadKeyCode(code)
    local Name = code.Name

    if Name:find("Button") or Name:find("Thumbstick") or Name:find("DPad") then
        return true
    end

    return false
end

function InputUtils.getBestKeyCode(list, userInputType)
    if list and userInputType and userInputType ~= Enum.UserInputType.Touch then
        for _, value in ipairs(list) do
            local isGamepadKeyCode = InputUtils.isGamepadKeyCode(value)

            if userInputType == Enum.UserInputType.Gamepad1 and isGamepadKeyCode
                or userInputType == Enum.UserInputType.Keyboard and not isGamepadKeyCode then
                return value
            end
        end
    end
end

return InputUtils
