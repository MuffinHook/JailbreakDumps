local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local RobTomb = {}

RobTomb.teamId = Settings.EnumTeam.Criminal

function RobTomb.message(p1)
    return ("Rob the Tomb %d times!"):format(p1:GetGoal())
end

RobTomb.goal = 4
RobTomb.rewardExp = 60

return RobTomb
