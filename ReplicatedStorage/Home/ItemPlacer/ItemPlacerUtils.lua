local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local Raycast = require(ReplicatedStorage.Std.Raycast)
local CurrentCamera = workspace.CurrentCamera
local ItemPlacerUtils = {}

function ItemPlacerUtils.getMouseLocation(p1)
    if InputUtils.isTouch() and not p1 then
        local ViewportSize = CurrentCamera.ViewportSize

        return (Vector3.new(ViewportSize.X * 0.5, ViewportSize.Y * 0.375, 0))
    end

    return (UserInputService:GetMouseLocation())
end

function ItemPlacerUtils.raycastMouse(filterDescendantsInstances, p2)
    local mouseLocation = ItemPlacerUtils.getMouseLocation(p2)
    local ray = CurrentCamera:ViewportPointToRay(mouseLocation.X, mouseLocation.Y)
    local raycastParams = RaycastParams.new()

    raycastParams.FilterDescendantsInstances = filterDescendantsInstances

    return Raycast.collidable(ray.Origin, ray.Direction, 999, raycastParams) or nil
end

return ItemPlacerUtils
