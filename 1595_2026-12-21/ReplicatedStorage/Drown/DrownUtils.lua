local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DrownConsts = require(ReplicatedStorage.Drown.DrownConsts)
local Raycast = require(ReplicatedStorage.Std.Raycast)
local DrownUtils = {}

function DrownUtils.setDrownPercent(player, value)
    assert(player and player.Parent == Players, "Invalid player")
    assert(type(value) == "number", "Invalid value")
    player:SetAttribute(DrownConsts.DROWN_PERCENT_ATTR_NAME, value)
end

function DrownUtils.getDrownPercent(player)
    assert(player and player.Parent == Players, "Invalid player")

    return player:GetAttribute(DrownConsts.DROWN_PERCENT_ATTR_NAME)
end

function DrownUtils.getDrownPercentChangedSignal(player)
    assert(player and player.Parent == Players, "Invalid player")

    return player:GetAttributeChangedSignal(DrownConsts.DROWN_PERCENT_ATTR_NAME)
end

function DrownUtils.getIsPlayerDrowning(player, p1)
    local Character = player.Character

    if not Character then
        return false
    end

    local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")

    if not HumanoidRootPart then
        return false
    end

    local Head = Character:FindFirstChild("Head")

    if not Head or HumanoidRootPart.Position.Y > 180 then
        return false
    end

    local v1 = Region3.new(Head.CFrame.Position - Vector3.new(2, 2, 2), Head.CFrame.Position + Vector3.new(2, 2, 2)):ExpandToGrid(4)

    debug.profilebegin("getIsPlayingDrowning ReadVoxels")

    local materials = workspace.Terrain:ReadVoxels(v1, 4)

    debug.profileend()

    local Size = materials.Size

    local function doesWaterVoxelExist()
        for i = 1, Size.X do
            for j = 1, Size.Y do
                for k = 1, Size.Z do
                    if materials[i][j][k] == Enum.Material.Water then
                        return true
                    end
                end
            end
        end

        return false
    end

    if not doesWaterVoxelExist() then
        return false
    end

    if p1 then
        return true
    end

    local raycastParams = RaycastParams.new()

    raycastParams.IgnoreWater = false
    raycastParams.FilterDescendantsInstances = { workspace.Terrain }
    raycastParams.FilterType = Enum.RaycastFilterType.Include

    local hit = Raycast.collidable(Head.Position, Vector3.new(0, -1, 0), 10, raycastParams)

    if hit and hit.Material == Enum.Material.Water then
        return false
    end

    return true
end

return DrownUtils
