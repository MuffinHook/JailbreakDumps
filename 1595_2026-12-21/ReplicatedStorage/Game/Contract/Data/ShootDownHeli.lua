local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local ShootDownHeli = {}

ShootDownHeli.teamId = Settings.EnumTeam.Police

function ShootDownHeli.message(p1)
    return ("Shoot down %d criminal helicopters."):format(p1:GetGoal())
end

function ShootDownHeli.goal(random)
    return random:NextInteger(2, 4)
end

ShootDownHeli.rewardExp = 35

return ShootDownHeli
