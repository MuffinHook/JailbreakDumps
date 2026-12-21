local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local NoDieXMins = {}

NoDieXMins.teamId = Settings.EnumTeam.Police

function NoDieXMins.message(p1)
    return ("Survive %d minutes without dying."):format(p1:GetGoal())
end

NoDieXMins.goal = 7
NoDieXMins.rewardExp = 25

return NoDieXMins
