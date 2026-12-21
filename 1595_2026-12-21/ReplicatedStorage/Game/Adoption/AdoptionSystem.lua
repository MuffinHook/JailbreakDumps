local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local AdoptionStandBinder
local AdoptionStandConsts = require(script.Parent.AdoptionStandConsts)
local AdoptionSystem = {}

function AdoptionSystem.init()
    AdoptionStandBinder = require(script.Parent.AdoptionStandBinder)
    AdoptionStandBinder:Start()
    waitForChild(LocalPlayer.PlayerGui, AdoptionStandConsts.DOGS_OWNED_VALUE_NAME):andThen(function(dogsOwnedValue)
        AdoptionSystem._dogsOwnedValue = dogsOwnedValue
    end):catch(warn)
end

function AdoptionSystem.getDogName(name)
    if not AdoptionSystem._dogsOwnedValue then
        return
    end

    local child = AdoptionSystem._dogsOwnedValue:FindFirstChild(name)

    if not child then
        return
    end

    return child:FindFirstChild(AdoptionStandConsts.DOG_NAME_VALUE_NAME).Value
end

function AdoptionSystem.doesOwn(name)
    if not AdoptionSystem._dogsOwnedValue then
        return
    end

    return AdoptionSystem._dogsOwnedValue:FindFirstChild(name) ~= nil
end

return AdoptionSystem
