local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local PitXPlayers = {}

PitXPlayers.teamId = Settings.EnumTeam.Police

function PitXPlayers.message(p1)
    return ("Pit maneuver %d different criminals."):format(p1:GetGoal())
end

function PitXPlayers.goal(random)
    return random:NextInteger(5, 7)
end

PitXPlayers.rewardExp = 40

return PitXPlayers
