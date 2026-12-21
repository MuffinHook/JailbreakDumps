local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local RobSmallStoresNoDie = {}

RobSmallStoresNoDie.teamId = Settings.EnumTeam.Criminal
RobSmallStoresNoDie.message = "Rob two small stores (gas, donut, or grocery) without dying!"
RobSmallStoresNoDie.goal = 2
RobSmallStoresNoDie.rewardExp = 30

return RobSmallStoresNoDie
