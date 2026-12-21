local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local MuseumXTimes = {}

MuseumXTimes.teamId = Settings.EnumTeam.Criminal

function MuseumXTimes.message(p1)
    return ("Rob the Museum %d times"):format(p1:GetGoal())
end

MuseumXTimes.goal = 4
MuseumXTimes.rewardExp = 50

return MuseumXTimes
