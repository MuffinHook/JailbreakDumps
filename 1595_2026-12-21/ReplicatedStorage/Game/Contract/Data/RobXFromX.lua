local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Format = require(ReplicatedStorage.Module.Format)
local Settings = require(ReplicatedStorage.Resource.Settings)
local RobberyConsts = require(ReplicatedStorage.Robbery.RobberyConsts)
local RobXFromX = {}

RobXFromX.TARGET_ROBBERY_ATTRIBUTE = "RobberyId"
RobXFromX.teamId = Settings.EnumTeam.Criminal
RobXFromX.allowedRobberies = {
    RobberyConsts.ENUM_ROBBERY.JEWELRY,
    RobberyConsts.ENUM_ROBBERY.BANK,
    RobberyConsts.ENUM_ROBBERY.MUSEUM,
    RobberyConsts.ENUM_ROBBERY.STORE_DONUT
}

function RobXFromX.getSelectedRobbery(obj)
    return (obj:GetAttribute(RobXFromX.TARGET_ROBBERY_ATTRIBUTE))
end

function RobXFromX.message(p1)
    local selectedRobbery = RobXFromX.getSelectedRobbery(p1.obj)
    local v1 = RobberyConsts.PRETTY_NAME[selectedRobbery] or "Unknown"

    return ("Rob at least %s from the %s."):format(Format.Currency(p1:GetGoal()), v1)
end

function RobXFromX.goal(random, instance)
    local allowedRobbery = RobXFromX.allowedRobberies[random:NextInteger(1, #RobXFromX.allowedRobberies)]

    if instance then
        instance:SetAttribute(RobXFromX.TARGET_ROBBERY_ATTRIBUTE, allowedRobbery)
    end

    return 5000 + random:NextInteger(0, 4) * 250
end

RobXFromX.rewardExp = 60

return RobXFromX
