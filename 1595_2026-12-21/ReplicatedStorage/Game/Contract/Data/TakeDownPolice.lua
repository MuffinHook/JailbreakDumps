local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local TakeDownPolice = {}

TakeDownPolice.teamId = Settings.EnumTeam.Criminal

function TakeDownPolice.message(p1)
    return ("Take down %d police without dying."):format(p1:GetGoal())
end

TakeDownPolice.goal = 5
TakeDownPolice.rewardExp = 50

return TakeDownPolice
