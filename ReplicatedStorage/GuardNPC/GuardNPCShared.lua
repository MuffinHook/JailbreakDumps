local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Raycast = require(ReplicatedStorage.Std.Raycast)
local GuardNPCConsts = require(ReplicatedStorage.GuardNPC.GuardNPCConsts)
local GuardNPCUtils = require(ReplicatedStorage.GuardNPC.GuardNPCUtils)
local GuardNPCShared = {}

local function collidableFunc(part)
    if part.Transparency >= 0.999 then
        return false
    end

    return part.CanCollide
end

function GuardNPCShared.canSeeTarget(p1, p2, p3)
    if typeof(p2) == "Vector3" then
        return false
    end

    local HumanoidRootPartPosition = p1.HumanoidRootPart.Position
    local v1 = GuardNPCUtils.getMaxShootDist(p1) or GuardNPCConsts.MAX_SHOOT_DIST
    local maxAllowedShootDistance = GuardNPCUtils.getMaxAllowedShootDistanceFromDefenseTarget(p1)

    if not GuardNPCUtils.getIsTargetingInvolvedPlayer(p1) and maxAllowedShootDistance then
        local defenseTargetPos = GuardNPCUtils.getDefenseTargetPos(p1)

        if maxAllowedShootDistance < (p2.Position - defenseTargetPos).Magnitude then
            return false
        end
    end

    local v2 = p2.Position - HumanoidRootPartPosition
    local v3 = math.min(v2.Magnitude, v1)
    local hit = Raycast.collidable(HumanoidRootPartPosition, v2.Unit, v3, p3, collidableFunc)
    local Instance, Position2

    if hit then
        Instance = hit.Instance
        Position2 = hit.Position
    else
        Instance = nil
        Position2 = HumanoidRootPartPosition + v2.Unit * v3
    end

    local Parent = p2.Parent

    if Instance then
        if Instance:IsDescendantOf(Parent)
            or Instance:IsDescendantOf(workspace.Vehicles)
            or (Position2 - p2.Position).Magnitude < 1 then
            return true
        end
    elseif (Position2 - p2.Position).Magnitude < 1 then
        return true
    end

    return false
end

return GuardNPCShared
