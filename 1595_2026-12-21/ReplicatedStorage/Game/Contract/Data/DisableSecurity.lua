local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local DisableSecurity = {}

DisableSecurity.teamId = Settings.EnumTeam.Criminal
DisableSecurity.message = "Disable the Crown Jewel security."
DisableSecurity.goal = 1
DisableSecurity.rewardExp = 35

return DisableSecurity
