local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
local RegionUtils = require(ReplicatedStorage.Std.Region.RegionUtils)
local GamepassSystem = require(ReplicatedStorage.Gamepass.GamepassSystem)
local GamepassUtils = require(ReplicatedStorage.Gamepass.GamepassUtils)
local GarageConsts = require(ReplicatedStorage.Game.Garage.GarageConsts)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local PrivateServerUtils = require(ReplicatedStorage.PrivateServer.PrivateServerUtils)
local GarageUtils = {}

function GarageUtils.isPlayerInPhysicalGarage(player)
    local v1 = false
    local Garage = CollectionService:GetTagged("Garage")
    local rootPart = CharacterUtils.getRootPart(player.Character)

    if not rootPart then
        return
    end

    local Position = rootPart.Position

    for _, value in ipairs(Garage) do
        local Region = value:FindFirstChild("Region")

        if Region then
            local prism = RegionUtils.getPrism(Region.CFrame, Region.Size)

            if RegionUtils.CastPoint(prism, Position) then
                v1 = true
            end
        end
    end

    return v1
end

function GarageUtils.inPhysicalGarage()
    return GarageUtils.isPlayerInPhysicalGarage(Players.LocalPlayer)
end

function GarageUtils.inVehicle()
    return VehicleUtils.GetLocalVehiclePacket() ~= nil
end

function GarageUtils.hasPremium()
    return GamepassSystem.DoesPlayerOwn(GamepassUtils.EnumGamepass.PremiumGarage)
        or PrivateServerUtils.getIsBattleServer()
end

function GarageUtils.isVehicleCustomizationLimited(vehicle)
    return vehicle.Hidden == true
        or vehicle.HiddenAll == true
        or vehicle.Level ~= nil
        or vehicle.Season ~= nil
        or not vehicle.Price
end

function GarageUtils.isVehicleLimited(vehicle)
    return vehicle.Hidden == true or vehicle.Retired == true or vehicle.Level ~= nil or vehicle.Season ~= nil
end

function GarageUtils.getIsSaveSlotValid(saveSlotNum: number, isVIP: boolean)
    assert(typeof(saveSlotNum) == "number", "saveSlotNum must be a number")
    assert(typeof(isVIP) == "boolean", "isVIP must be a boolean")

    if saveSlotNum ~= saveSlotNum then
        return false
    end

    if isVIP then
        return saveSlotNum > 0 and saveSlotNum <= GarageConsts.NUM_SAVE_SLOTS
    end

    return saveSlotNum > 0 and saveSlotNum <= GarageConsts.NUM_FREE_SAVE_SLOTS
end

return GarageUtils
