local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local ArrestGuilty = {}

ArrestGuilty.teamId = Settings.EnumTeam.Police
ArrestGuilty.message = "Arrest a guilty prisoner."
ArrestGuilty.goal = 1
ArrestGuilty.rewardExp = 40

return ArrestGuilty
