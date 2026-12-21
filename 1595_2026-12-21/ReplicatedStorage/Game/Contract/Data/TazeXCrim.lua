local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local TazeXCrim = {}

TazeXCrim.teamId = Settings.EnumTeam.Police

function TazeXCrim.message(p1)
    return ("Taze %d criminals."):format(p1:GetGoal())
end

TazeXCrim.goal = 6
TazeXCrim.rewardExp = 30

return TazeXCrim
