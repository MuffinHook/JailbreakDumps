local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local LandVehicleAirtime = {}

LandVehicleAirtime.teamId = Settings.EnumTeam.Criminal

function LandVehicleAirtime.message(p1)
    return ("Gather %d seconds of airtime from a land vehicle."):format(p1:GetGoal())
end

function LandVehicleAirtime.goal(random)
    return random:NextInteger(20, 35)
end

LandVehicleAirtime.rewardExp = 30

return LandVehicleAirtime
