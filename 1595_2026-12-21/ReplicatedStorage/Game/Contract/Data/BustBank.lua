local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local BustBank = {}

BustBank.teamId = Settings.EnumTeam.Police
BustBank.message = "Bust some criminals in a bank robbery!"
BustBank.goal = 1
BustBank.rewardExp = 50

return BustBank
