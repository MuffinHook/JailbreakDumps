local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local RobOilRig = {}

RobOilRig.teamId = Settings.EnumTeam.Criminal

function RobOilRig.message(p1)
    return ("Rob the Oil Rig %d times!"):format(p1:GetGoal())
end

RobOilRig.goal = 3
RobOilRig.rewardExp = 60

return RobOilRig
