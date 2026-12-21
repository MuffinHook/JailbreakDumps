local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local DriveDist = {}

DriveDist.teamId = Settings.EnumTeam.Criminal

function DriveDist.message(p1)
    return ("Drive or fly %d miles."):format(p1:GetGoal())
end

DriveDist.goal = 25
DriveDist.rewardExp = 30

return DriveDist
