local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RobberyConsts = require(ReplicatedStorage.Robbery.RobberyConsts)
local RobberyUtils = {}

function RobberyUtils.getStatus(robbery)
    return robbery:GetAttribute(RobberyConsts.STATUS_ATTR_NAME)
end

function RobberyUtils.setStatus(obj, value: number)
    assert(obj ~= nil, "obj must not be nil")
    assert(typeof(value) == "number", "value must be a number")
    obj:SetAttribute(RobberyConsts.STATUS_ATTR_NAME, value)
end

function RobberyUtils.getStatusChangedSignal(robbery)
    return robbery:GetAttributeChangedSignal(RobberyConsts.STATUS_ATTR_NAME)
end

function RobberyUtils.getDisableAutoOpen(robbery)
    return robbery:GetAttribute(RobberyConsts.DISABLE_AUTO_OPEN_ATTR_NAME) == true
end

function RobberyUtils.setDisableAutoOpen(robbery, disableAutoOpen)
    robbery:SetAttribute(RobberyConsts.DISABLE_AUTO_OPEN_ATTR_NAME, disableAutoOpen)

    return true
end

return RobberyUtils
