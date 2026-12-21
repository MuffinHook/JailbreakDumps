local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local AnyTrain = {}

AnyTrain.teamId = Settings.EnumTeam.Criminal

function AnyTrain.message(p1)
    return ("Rob the Train %d times."):format(p1:GetGoal())
end

AnyTrain.goal = 6
AnyTrain.rewardExp = 50

return AnyTrain
