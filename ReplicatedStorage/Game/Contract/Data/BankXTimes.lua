local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local BankXTimes = {}

BankXTimes.teamId = Settings.EnumTeam.Criminal

function BankXTimes.message(p1)
    return ("Rob the Bank %d times."):format(p1:GetGoal())
end

function BankXTimes.goal(random)
    return random:NextInteger(3, 4)
end

BankXTimes.rewardExp = 60

return BankXTimes
