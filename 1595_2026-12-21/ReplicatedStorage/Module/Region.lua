local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Signal = require(ReplicatedStorage.Std.Signal)
require(ReplicatedStorage.Module.Math)
local ServerPlayerUtils = if RunService:IsServer() then require(game:GetService("ServerStorage").Game.ServerPlayerUtils) else nil
local pointToObjectSpace = CFrame.new().pointToObjectSpace

local function MakePrism()
    return {
        c = nil,
        s = nil
    }
end

local function MakePrismA(c, s)
    local prismA = {
        c = nil,
        s = nil
    }

    prismA.c = c
    prismA.s = s

    return prismA
end

local function MakeRegion()
    return {
        NameAdded = nil,
        NameRemoving = nil,
        IsInRegion = nil,
        Prisms = {},
        Names = {},
        NamesFastIndex = {},
        NameAddedSignal = Signal.new(),
        NameRemovedSignal = Signal.new()
    }
end

local function CastPoint(prism, p1)
    local c = prism.c
    local s = prism.s
    local v1 = pointToObjectSpace(c, p1) + s * 0.5

    return v1.x >= 0 and v1.x < s.x and v1.y >= 0 and v1.y < s.y and v1.z >= 0 and v1.z < s.z
end

local function RegionCastPoint(p2, p3)
    local Prisms = p2.Prisms

    for i = 1, #Prisms do
        if CastPoint(Prisms[i], p3) then
            return true
        end
    end

    return false
end

local Players = game:GetService("Players")

local function IsInRegionPlayerName(p4, name)
    local child = Players:FindFirstChild(name)

    if not child then
        return
    end

    local Character = child.Character

    if not Character then
        return false
    end

    local PrimaryPart = Character.PrimaryPart

    if not PrimaryPart then
        return false
    end

    local Humanoid = Character:FindFirstChild("Humanoid")

    if not Humanoid then
        return false
    end

    local v2 = ServerPlayerUtils and ServerPlayerUtils.getLastPosition(child) or PrimaryPart.Position
    local v3 = false

    if Humanoid.Health > 0 then
        local Prisms = p4.Prisms

        for i = 1, #Prisms do
            if CastPoint(Prisms[i], v2) then
                return true
            end
        end

        v3 = false
    end

    return v3
end

local function Update(region, list)
    local IsInRegion = region.IsInRegion
    local NamesFastIndex = region.NamesFastIndex
    local Names = region.Names
    local seen = {}

    for i = 1, #list do
        local name = list[i]
        local v4 = IsInRegion(region, name)
        local v5 = NamesFastIndex[name]

        if v4 and not v5 then
            table.insert(Names, name)
            NamesFastIndex[name] = true

            if region.NameAdded then
                local ok, result = pcall(function()
                    region.NameAdded(region, name)
                end)

                if not ok then
                    warn("REGIONADDED", result)
                end
            elseif region.NameAddedSignal then
                region.NameAddedSignal:Fire(region, name)
            end
        elseif not v4 then
            if v5 then
                if region.NameRemoving then
                    local ok, result = pcall(function()
                        region.NameRemoving(region, name)
                    end)

                    if not ok then
                        warn("REGIONREMOVING", result)
                    end
                end

                NamesFastIndex[name] = nil

                for j = 1, #region.Names do
                    if region.Names[j] == name then
                        table.remove(region.Names, j)
                        break
                    end
                end

                if region.NameRemovedSignal then
                    region.NameRemovedSignal:Fire(region, name)
                end
            end
        end

        seen[name] = true
    end

    for i = #region.Names, 1, -1 do
        local name2 = region.Names[i]

        if not seen[name2] and not IsInRegion(region, name2) then
            if region.NameRemoving then
                local ok, result = pcall(function()
                    region.NameRemoving(region, name2)
                end)

                if not ok then
                    warn("REGIONREMOVING", result)
                end
            end

            NamesFastIndex[name2] = nil
            table.remove(region.Names, i)
        end
    end
end

return {
    MakePrism = MakePrism,
    MakePrismA = MakePrismA,
    MakeRegion = MakeRegion,
    Update = Update,
    RegionCastPoint = RegionCastPoint,
    CastPoint = CastPoint,
    IsInRegionPlayerName = IsInRegionPlayerName
}
