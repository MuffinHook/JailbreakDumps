local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local BountyAchieveNoDie = {}

BountyAchieveNoDie.teamId = Settings.EnumTeam.Criminal
BountyAchieveNoDie.message = "Collect a bounty of $4,000 without dying."
BountyAchieveNoDie.goal = 4000
BountyAchieveNoDie.rewardExp = 25

return BountyAchieveNoDie
