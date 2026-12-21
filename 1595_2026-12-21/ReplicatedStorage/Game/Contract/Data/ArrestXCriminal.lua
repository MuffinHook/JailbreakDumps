local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local ArrestXCriminal = {}

ArrestXCriminal.teamId = Settings.EnumTeam.Police

function ArrestXCriminal.message(p1)
    return ("Arrest %d criminals."):format(p1:GetGoal())
end

function ArrestXCriminal.goal(random)
    return random:NextInteger(12, 15)
end

ArrestXCriminal.rewardExp = 50

return ArrestXCriminal
