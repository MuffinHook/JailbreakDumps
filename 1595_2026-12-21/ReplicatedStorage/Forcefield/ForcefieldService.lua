local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ForcefieldConsts = require(ReplicatedStorage.Forcefield.ForcefieldConsts)
local RegionUtils = require(ReplicatedStorage.Std.Region.RegionUtils)
local Region = require(ReplicatedStorage.Std.Region)
local Binder = require(ReplicatedStorage.Std.Binder)
local Maid = require(ReplicatedStorage.Std.Maid)
local n1 = 0

local function GetUID()
    n1 += 1

    return n1
end

local ForcefieldService = {}

ForcefieldService.ListShields = {}

function ForcefieldService.init()
    ForcefieldService.disallowedRegion = Region.new(RegionUtils.NilCondition)
    Binder.new(ForcefieldConsts.FORCEFIELD_DISALLOWED_PART_TAG, function(part)
        local maid = Maid.new()
        local vector = Vector3.new(part.Size.X, 10000, part.Size.Z)
        local prism = RegionUtils.getPrism(part.CFrame, vector)
        local v1 = ForcefieldService.disallowedRegion:AddPrism(prism)

        maid:GiveTask(v1)

        return maid
    end):Start()

    return true
end

function ForcefieldService.add(position, radius, id)
    if ForcefieldService.disallowedRegion:CastPoint(position) then
        return nil
    end

    local shields = {
        Position = position,
        Radius = radius,
        Id = id
    }

    table.insert(ForcefieldService.ListShields, shields)

    return id, shields
end

function ForcefieldService.removeById(id)
    local ListShields = ForcefieldService.ListShields

    for i = #ListShields, 1, -1 do
        if ListShields[i].Id == id then
            table.remove(ListShields, i)

            return true
        end
    end

    return false
end

function ForcefieldService.getIsPositionAllowed(p1)
    return not ForcefieldService.disallowedRegion:CastPoint(p1)
end

return ForcefieldService
