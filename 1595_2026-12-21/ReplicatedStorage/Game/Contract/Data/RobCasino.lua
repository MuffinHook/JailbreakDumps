local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local RobCasino = {}

RobCasino.teamId = Settings.EnumTeam.Criminal

function RobCasino.message(p1)
    return ("Rob the Crown Jewel %d times!"):format(p1:GetGoal())
end

RobCasino.goal = 3
RobCasino.rewardExp = 55

return RobCasino
