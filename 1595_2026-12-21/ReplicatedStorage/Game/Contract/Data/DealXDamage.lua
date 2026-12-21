local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local Format = require(ReplicatedStorage.Module.Format)
local DealXDamage = {}

DealXDamage.teamId = Settings.EnumTeam.Criminal

function DealXDamage.message(p1)
    return ("Deal %s damage"):format(Format.Comma(p1:GetGoal()))
end

function DealXDamage.goal(random)
    return random:NextInteger(18, 22) * 100
end

DealXDamage.rewardExp = 40

return DealXDamage
