local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)

return function(parent)
    local CCTV = require(script.Parent.CCTV)
    local handle = Roact.mount(
        Roact.createElement(CCTV, {
            distance = 96,
            aspectRatio = 1.7777777777777777,
            fieldOfView = 70,
            size = UDim2.new(0.5, 0, 0.5, 0),
            position = UDim2.new(0.5, 0, 0.5, 0),
            cameraCFrame = workspace.CurrentCamera.CFrame
        }),
        parent
    )

    return function()
        Roact.unmount(handle)
    end
end
