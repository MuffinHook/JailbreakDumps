local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local Format = require(ReplicatedStorage.Module.Format)
local AccumArrestBounty = {}

AccumArrestBounty.teamId = Settings.EnumTeam.Police

function AccumArrestBounty.message(p1)
    return ("Arrest %s worth of criminal bounty."):format(Format.Currency(p1:GetGoal()))
end

function AccumArrestBounty.goal(random)
    return 5000 + random:NextInteger(0, 4) * 250
end

AccumArrestBounty.rewardExp = 60

return AccumArrestBounty
