local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local RoadSpikeHit = {}

RoadSpikeHit.teamId = Settings.EnumTeam.Police

function RoadSpikeHit.message(p1)
    return ("Use road spikes to pop %d tires."):format(p1:GetGoal())
end

RoadSpikeHit.goal = 3
RoadSpikeHit.rewardExp = 50

return RoadSpikeHit
