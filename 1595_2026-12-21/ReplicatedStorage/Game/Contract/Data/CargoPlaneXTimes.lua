local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local CargoPlaneXTimes = {}

CargoPlaneXTimes.teamId = Settings.EnumTeam.Criminal

function CargoPlaneXTimes.message(p1)
    return ("Rob the Cargo Plane %d times."):format(p1:GetGoal())
end

CargoPlaneXTimes.goal = 3
CargoPlaneXTimes.rewardExp = 55

return CargoPlaneXTimes
