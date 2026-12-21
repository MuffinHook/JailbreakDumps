local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local PowerPlantNoDie = {}

PowerPlantNoDie.teamId = Settings.EnumTeam.Criminal
PowerPlantNoDie.message = "Rob the Power Plant twice in one life."
PowerPlantNoDie.goal = 2
PowerPlantNoDie.rewardExp = 60

return PowerPlantNoDie
