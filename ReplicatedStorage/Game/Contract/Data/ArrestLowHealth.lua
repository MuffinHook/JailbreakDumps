local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local ArrestLowHealth = {}

ArrestLowHealth.teamId = Settings.EnumTeam.Police
ArrestLowHealth.message = "Make an arrest on Low Health (<= 25)"
ArrestLowHealth.goal = 1
ArrestLowHealth.rewardExp = 40

return ArrestLowHealth
