local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local HeliVolcano = {}

HeliVolcano.teamId = Settings.EnumTeam.Criminal
HeliVolcano.message = "Drop 2 helicopters into the criminal base volcano."
HeliVolcano.goal = 2
HeliVolcano.rewardExp = 25

return HeliVolcano
