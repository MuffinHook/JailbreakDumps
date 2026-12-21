local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local JewelryXTimes = {}

JewelryXTimes.teamId = Settings.EnumTeam.Criminal

function JewelryXTimes.message(p1)
    return ("Rob the Jewelry Store %d times"):format(p1:GetGoal())
end

JewelryXTimes.goal = 5
JewelryXTimes.rewardExp = 50

return JewelryXTimes
