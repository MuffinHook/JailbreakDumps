local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AirDropConsts = require(ReplicatedStorage.AirDrop.AirDropConsts)
local Players = game:GetService("Players")
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local AirDropUtils = {}

function AirDropUtils.getPlayerIsInAmbulanceStretcher(instance)
    assert(instance, "No player passed")

    local inAmbulanceStretcherObj = instance:FindFirstChild(AirDropConsts.IN_AMBULANCE_STRETCHER_OBJ_NAME)

    if not inAmbulanceStretcherObj then
        return false
    end

    return inAmbulanceStretcherObj.Value
end

function AirDropUtils.setPlayerIsInAmbulanceStretcher(parent, value)
    assert(parent, "No player passed")
    assert(typeof(value) == "boolean", "Incorrect value type passed")

    local inAmbulanceStretcherObj = parent:FindFirstChild(AirDropConsts.IN_AMBULANCE_STRETCHER_OBJ_NAME)

    if not inAmbulanceStretcherObj then
        inAmbulanceStretcherObj = Instance.new("BoolValue")
        inAmbulanceStretcherObj.Name = AirDropConsts.IN_AMBULANCE_STRETCHER_OBJ_NAME
        inAmbulanceStretcherObj.Parent = parent
    end

    inAmbulanceStretcherObj.Value = value

    return true
end

function AirDropUtils.getGuardHealthDebuffMultiplier()
    if RunUtils.isVIPServer() then
        return 1
    end

    return (30 - math.min(#Players:GetPlayers(), 30)) / 60 + 0.5
end

return AirDropUtils
