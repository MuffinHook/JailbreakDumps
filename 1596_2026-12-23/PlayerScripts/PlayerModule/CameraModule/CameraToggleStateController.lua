game:GetService("Players")
game:GetService("UserInputService")
UserSettings():GetService("UserGameSettings")
local CameraInput = require(script.Parent:WaitForChild("CameraInput"))
local CameraUI = require(script.Parent:WaitForChild("CameraUI"))
local CameraUtils = require(script.Parent:WaitForChild("CameraUtils"))
local togglePan = false
local lastTime = tick()
local v1 = false
local togglePan2 = false
local v2 = false

CameraUI.setCameraModeToastEnabled(false)

return function(p1: boolean)
    local togglePan3 = CameraInput.getTogglePan()

    if p1 and togglePan3 ~= togglePan then
        v1 = true
    end

    if togglePan ~= togglePan3 or tick() - lastTime > 3 then
        local v3 = togglePan3 and tick() - lastTime < 3

        CameraUI.setCameraModeToastOpen(v3)

        if togglePan3 then
            v1 = false
        end

        lastTime = tick()
        togglePan = togglePan3
    end

    if p1 ~= v2 then
        if p1 then
            togglePan2 = CameraInput.getTogglePan()
            CameraInput.setTogglePan(true)
        elseif not v1 then
            CameraInput.setTogglePan(togglePan2)
        end
    end

    if p1 then
        if CameraInput.getTogglePan() then
            CameraUtils.setMouseIconOverride("rbxasset://textures/Cursors/CrossMouseIcon.png")
            CameraUtils.setMouseBehaviorOverride(Enum.MouseBehavior.LockCenter)
        else
            CameraUtils.restoreMouseIcon()
            CameraUtils.restoreMouseBehavior()
        end

        CameraUtils.setRotationTypeOverride(Enum.RotationType.CameraRelative)
    elseif CameraInput.getTogglePan() then
        CameraUtils.setMouseIconOverride("rbxasset://textures/Cursors/CrossMouseIcon.png")
        CameraUtils.setMouseBehaviorOverride(Enum.MouseBehavior.LockCenter)
        CameraUtils.setRotationTypeOverride(Enum.RotationType.MovementRelative)
    elseif CameraInput.getHoldPan() then
        CameraUtils.restoreMouseIcon()
        CameraUtils.setMouseBehaviorOverride(Enum.MouseBehavior.LockCurrentPosition)
        CameraUtils.setRotationTypeOverride(Enum.RotationType.MovementRelative)
    else
        CameraUtils.restoreMouseIcon()
        CameraUtils.restoreMouseBehavior()
        CameraUtils.restoreRotationType()
    end

    v2 = p1
end
