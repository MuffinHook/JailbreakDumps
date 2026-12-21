local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local TakeDownPrisonPolice = {}

TakeDownPrisonPolice.teamId = Settings.EnumTeam.Criminal

function TakeDownPrisonPolice.message(p1)
    return ("Take down %d police within the Prison."):format(p1:GetGoal())
end

TakeDownPrisonPolice.goal = 3
TakeDownPrisonPolice.rewardExp = 50

return TakeDownPrisonPolice
