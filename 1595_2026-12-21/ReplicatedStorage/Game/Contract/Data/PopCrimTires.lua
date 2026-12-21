local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local PopCrimTires = {}

PopCrimTires.teamId = Settings.EnumTeam.Police

function PopCrimTires.message(p1)
    return ("Pop the tires of %d criminal vehicles!"):format(p1:GetGoal())
end

PopCrimTires.goal = 4
PopCrimTires.rewardExp = 40

return PopCrimTires
