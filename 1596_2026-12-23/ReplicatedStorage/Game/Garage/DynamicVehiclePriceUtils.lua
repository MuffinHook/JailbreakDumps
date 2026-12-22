local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VehicleData = require(ReplicatedStorage.Game.Garage.VehicleData)
local t1 = {}

for _, value in VehicleData do
    if value.DynamicPrice then
        t1[value.Make] = value.DynamicPrice
    end
end

local DynamicVehiclePriceUtils = {}

function DynamicVehiclePriceUtils.now()
    return (math.floor((workspace:GetServerTimeNow())))
end

function DynamicVehiclePriceUtils.getSale(p1: string)
    return t1[p1]
end

function DynamicVehiclePriceUtils.getDay(p2, p3: number)
    return (math.clamp(math.floor((p3 - p2.startAt) / 86400) + 1, 1, p2.days))
end

function DynamicVehiclePriceUtils.getPrice(p4, p5: number)
    local v1 = math.floor(math.max(p5 - p4.startAt, 0) * p4.dropPerDay / (86400 * p4.step)) * p4.step

    return (math.max(p4.startPrice - v1, p4.floorPrice))
end

function DynamicVehiclePriceUtils.getRewards(p6, p7: number)
    return p6.rewardsByDay[DynamicVehiclePriceUtils.getDay(p6, p7)]
end

return DynamicVehiclePriceUtils
