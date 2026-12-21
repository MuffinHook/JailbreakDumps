game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
require(ReplicatedStorage.Std.Region.RegionUtils)
local GameUtil = require(ReplicatedStorage.Game.GameUtil)
local Settings = require(ReplicatedStorage.Resource.Settings)
local Players = game:GetService("Players")
local Teams = game:GetService("Teams")
local LocalPlayer = Players.LocalPlayer
local InventoryItemSystem
local PlayerConsts = require(script.Parent.PlayerConsts)
local PlayerUtils = {}

function PlayerUtils.init()
    InventoryItemSystem = require(ReplicatedStorage.Inventory.InventoryItemSystem)
end

function PlayerUtils.getLastVehicleSpawnedAt()
    local lastVehicleSpawnedAtValue = LocalPlayer:FindFirstChild(PlayerConsts.LAST_VEHICLE_SPAWNED_AT_VALUE_NAME)

    assert(lastVehicleSpawnedAtValue)

    return lastVehicleSpawnedAtValue.Value
end

function PlayerUtils.getHumanoid(player)
    local Character = player.Character

    if not Character then
        return
    end

    return Character:FindFirstChild("Humanoid")
end

function PlayerUtils.getRootPart(player)
    local Character = player.Character

    if not Character then
        return
    end

    return Character.PrimaryPart
end

function PlayerUtils.getTeam(instance)
    local TeamValue = instance:FindFirstChild("TeamValue")

    return TeamValue and TeamValue.Value
end

function PlayerUtils.getTeamId(p1)
    if p1.Team == Teams:FindFirstChild("Prisoner") then
        return Settings.EnumTeam.Prisoner
    end

    if p1.Team == Teams:FindFirstChild("Criminal") then
        return Settings.EnumTeam.Criminal
    end

    if p1.Team == Teams:FindFirstChild("Police") then
        return Settings.EnumTeam.Police
    end

    return nil
end

function PlayerUtils.hasKey()
    if GameUtil.Team == Settings.EnumTeam.Police then
        return true
    end

    return InventoryItemSystem.playerHasItem(LocalPlayer, "Key")
end

function PlayerUtils.getPlayerFromDescendant(descendant)
    if descendant then
        for _, player in ipairs(Players:GetPlayers()) do
            if player.Character and descendant:IsDescendantOf(player.Character) then
                return player
            end
        end
    end
end

function PlayerUtils.isInVehicle(player)
    local humanoid = CharacterUtils.getHumanoid(player.Character)

    return PlayerUtils.isHumanoidInVehicle(humanoid)
end

function PlayerUtils.isHumanoidInVehicle(humanoid)
    if not humanoid then
        return false
    end

    return humanoid.Parent:GetAttribute("InVehicle") == true
end

return PlayerUtils
