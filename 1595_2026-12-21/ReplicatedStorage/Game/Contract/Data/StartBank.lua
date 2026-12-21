local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local StartBank = {}

StartBank.teamId = Settings.EnumTeam.Criminal

function StartBank.message(p1)
    return ("Start a bank robbery %d times!"):format(p1:GetGoal())
end

StartBank.goal = 2
StartBank.rewardExp = 35

return StartBank
