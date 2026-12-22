local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local Format = require(ReplicatedStorage.Module.Format)
local ArrestBounty = {}

ArrestBounty.teamId = Settings.EnumTeam.Police

function ArrestBounty.message(p1)
    return ("Arrest a criminal with a %s+ bounty."):format(Format.Currency(p1:GetGoal()))
end

function ArrestBounty.goal(random)
    return random:NextInteger(5, 6) * 500
end

ArrestBounty.rewardExp = 30

return ArrestBounty
