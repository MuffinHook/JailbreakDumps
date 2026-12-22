local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local EnterJewelry = {}

EnterJewelry.teamId = Settings.EnumTeam.Police
EnterJewelry.message = "Enter the Jewelry Store during a robbery."
EnterJewelry.goal = 1
EnterJewelry.rewardExp = 55

return EnterJewelry
