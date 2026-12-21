local GamepadService = game:GetService("GamepadService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local CurrentCamera = workspace.CurrentCamera
local EzUtils = {}

function EzUtils.rotatedLine(p1, p2, p3, p4, p5)
    local v1 = (p1 + p3) * 0.5
    local v2 = (p2 + p4) * 0.5
    local v3 = p3 - p1
    local v4 = p4 - p2

    return v1, v2, math.sqrt(v4 * v4 * p5 * p5 + v3 * v3), (math.atan2(v4 * p5, v3))
end

function EzUtils.isSmallScreen()
    return math.min(CurrentCamera.ViewportSize.X, CurrentCamera.ViewportSize.y) <= 500
end

function EzUtils.shouldHaveTouchControls()
    return UserInputService.TouchEnabled
end

function EzUtils.getViewportSizeChangedSignal()
    return workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize")
end

function EzUtils.selectIfGamepad(selectedObject)
    if GuiService.AutoSelectGuiEnabled then
        GamepadService:EnableGamepadCursor(selectedObject)
    elseif UserInputService:GetLastInputType() == Enum.UserInputType.Gamepad1 then
        GuiService.SelectedObject = selectedObject
    end
end

function EzUtils.isGuiAncestryVisible(current)
    repeat
        if current:IsA("GuiObject") and not current.Visible or current:IsA("ScreenGui") and not current.Enabled then
            return false
        end

        current = current.Parent
    until not current

    return true
end

return EzUtils
