local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local ServerPlayerUtils = if RunService:IsServer()
    and ServerStorage:FindFirstChild("Game")
    and ServerStorage.Game:FindFirstChild("ServerPlayerUtils") then require(ServerStorage.Game.ServerPlayerUtils) else nil
local RegionUtils = {}
local PointToObjectSpace = CFrame.new().PointToObjectSpace

local function castBase(p1, p2: vector, p3)
    local v1 = PointToObjectSpace(p1, p3) + p2 * 0.5

    return v1.X >= 0 and v1.X < p2.X and v1.Y >= 0 and v1.Y < p2.Y and v1.Z >= 0 and v1.Z < p2.Z
end

function RegionUtils.CastPoint(self: table, p5)
    local c = self.c
    local s = self.s
    local v2 = PointToObjectSpace(c, p5) + s * 0.5

    return v2.X >= 0 and v2.X < s.X and v2.Y >= 0 and v2.Y < s.Y and v2.Z >= 0 and v2.Z < s.Z
end

function RegionUtils.isPointInPart(part, pos: vector)
    assert(typeof(part) == "Instance", "Invalid part passed")
    assert(typeof(pos) == "Vector3", "Invalid pos passed")

    local CFrame = part.CFrame
    local Size = part.Size
    local v3 = PointToObjectSpace(CFrame, pos) + Size * 0.5

    return v3.X >= 0 and v3.X < Size.X and v3.Y >= 0 and v3.Y < Size.Y and v3.Z >= 0 and v3.Z < Size.Z
end

function RegionUtils.ConditionPart(self, p7)
    return self:CastPoint(p7.Position)
end

function RegionUtils.ConditionPlayer(self, player)
    local Character = player.Character

    if not Character then
        return false
    end

    local Humanoid = Character:FindFirstChild("Humanoid")

    if not Humanoid or Humanoid.Health < 0.001 then
        return false
    end

    local RootPart = Humanoid.RootPart

    if not RootPart then
        return false
    end

    return self:CastPoint(ServerPlayerUtils and ServerPlayerUtils.getLastPosition(player) or RootPart.Position)
end

function RegionUtils.NilCondition()
    return false
end

function RegionUtils.ConditionFacing(p9, player)
    local Character = player.Character

    if not Character then
        return false
    end

    local Humanoid = Character:FindFirstChild("Humanoid")

    if not Humanoid or Humanoid.Health < 0.001 then
        return false
    end

    local RootPart = Humanoid.RootPart

    if not RootPart then
        return false
    end

    local CFrame = RootPart.CFrame

    for i = 1, #p9.Prisms do
        local prism = p9.Prisms[i]
        local v4 = prism.p - CFrame.p
        local v5 = CFrame.LookVector:Dot(v4.Unit) > 0.8
        local v6 = prism.LookVector:Dot(v4.Unit) < 0
        local v7 = v4.Magnitude < 8

        if v6 and v5 and v7 then
            return true
        end
    end

    return false
end

function RegionUtils.ConditionClose(p10, player)
    local Character = player.Character

    if not Character then
        return false
    end

    local Humanoid = Character:FindFirstChild("Humanoid")

    if not Humanoid or Humanoid.Health < 0.001 then
        return false
    end

    local RootPart = Humanoid.RootPart

    if not RootPart then
        return false
    end

    local v8 = ServerPlayerUtils and CFrame.new(ServerPlayerUtils.getLastPosition(player)) or RootPart.CFrame

    for i = 1, #p10.Prisms do
        local c = p10.Prisms[i].c
        local s = p10.Prisms[i].s

        if (c.p - v8.p).Magnitude < 0.5 * s.Magnitude then
            return true
        end
    end

    return false
end

function RegionUtils.getPrism(c: CFrame, s: vector)
    return {
        c = c,
        s = s
    }
end

return RegionUtils
