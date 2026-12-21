local StarterGui = game:GetService("StarterGui")
local v1 = false
local CameraUI = {}

function CameraUI.setCameraModeToastEnabled(cameraModeToastEnabled: boolean)
    if not cameraModeToastEnabled and not v1 then
        return
    end

    if not v1 then
        v1 = true
    end

    if not cameraModeToastEnabled then
        CameraUI.setCameraModeToastOpen(false)
    end
end

function CameraUI.setCameraModeToastOpen(cameraModeToastOpen: boolean)
    assert(v1)

    if cameraModeToastOpen then
        StarterGui:SetCore("SendNotification", {
            Title = "Camera Control Enabled",
            Text = "Right click to toggle",
            Duration = 3
        })
    end
end

return CameraUI
