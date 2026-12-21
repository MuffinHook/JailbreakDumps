local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local InventoryItemBinder = require(ReplicatedStorage.Inventory.InventoryItemBinder)
local InventoryItemUtils = require(ReplicatedStorage.Inventory.InventoryItemUtils)
local Binder = require(ReplicatedStorage.Std.Binder)
local Interval = require(ReplicatedStorage.Std.Interval)
local Maid = require(ReplicatedStorage.Std.Maid)
local Region = require(ReplicatedStorage.Std.Region)
local RegionUtils = require(ReplicatedStorage.Std.Region.RegionUtils)
local LocalPlayer = Players.LocalPlayer
local ArrestZoneSystem = {}

ArrestZoneSystem.Regions = {}

local function addTag(tag: string)
    local region = Region.new(RegionUtils.ConditionPlayer)

    ArrestZoneSystem.Regions[tag] = region
    Binder.new(tag, function(p1)
        local maid = Maid.new()

        maid:GiveTask(region:AddPart(p1))

        return maid
    end):Start()
end

function ArrestZoneSystem.updateAll()
    local owners = {}
    local allOwners = {}

    for v1 in InventoryItemBinder:GetAllSet() do
        local Name = v1:GetName()
        local Owner = v1:GetOwner()
        local equipped = InventoryItemUtils.getEquipped(v1.obj)

        if typeof(Owner) == "Instance" and (equipped or Owner == LocalPlayer) then
            if Name == "Taser" then
                table.insert(owners, Owner)
            elseif Name == "Handcuffs" then
                table.insert(allOwners, Owner)
            end
        end
    end

    for key, region in ArrestZoneSystem.Regions do
        if key == "NoArrest" or key == "ContentionZone" then
            region:Update(allOwners)
        elseif key == "NoTase" then
            region:Update(owners)
        end
    end
end

function ArrestZoneSystem.isPlayerInZone(zone, p2)
    local region = ArrestZoneSystem.Regions[zone]

    if region and region:HasObj(p2) then
        return true
    end

    return false
end

function ArrestZoneSystem.init()
    local region = Region.new(RegionUtils.ConditionPlayer)

    ArrestZoneSystem.Regions.NoArrest = region
    Binder.new("NoArrest", function(p1)
        local maid = Maid.new()

        maid:GiveTask(region:AddPart(p1))

        return maid
    end):Start()

    local region2 = Region.new(RegionUtils.ConditionPlayer)

    ArrestZoneSystem.Regions.NoTase = region2
    Binder.new("NoTase", function(p1)
        local maid = Maid.new()

        maid:GiveTask(region2:AddPart(p1))

        return maid
    end):Start()

    local region3 = Region.new(RegionUtils.ConditionPlayer)

    ArrestZoneSystem.Regions.ContentionZone = region3
    Binder.new("ContentionZone", function(p1)
        local maid = Maid.new()

        maid:GiveTask(region3:AddPart(p1))

        return maid
    end):Start()
    Interval.every(0.5):Connect(function()
        ArrestZoneSystem.updateAll()
    end)
end

return ArrestZoneSystem
