local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local XDestructible = {}

XDestructible.teamId = Settings.EnumTeam.Criminal

function XDestructible.message(p1)
    return ("Knock over %d items."):format(p1:GetGoal())
end

function XDestructible.goal(random)
    return 400 + random:NextInteger(0, 10)
end

XDestructible.rewardExp = 45

return XDestructible
